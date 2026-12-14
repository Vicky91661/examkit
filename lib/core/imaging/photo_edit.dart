import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../pdf/photo_sheet.dart' show PhotoSize;
import 'face_check.dart' show FaceBox;
import 'image_pipeline.dart';

/// Tone and colour settings, each from -1 to 1 (0 = unchanged).
class PhotoAdjust {
  const PhotoAdjust({
    this.exposure = 0,
    this.brilliance = 0,
    this.brightness = 0,
    this.contrast = 0,
    this.highlights = 0,
    this.shadows = 0,
    this.saturation = 0,
    this.warmth = 0,
  });

  final double exposure, brilliance, brightness, contrast, highlights, shadows, saturation, warmth;

  static const none = PhotoAdjust();

  bool get isNeutral =>
      exposure == 0 && brilliance == 0 && brightness == 0 && contrast == 0 &&
      highlights == 0 && shadows == 0 && saturation == 0 && warmth == 0;

  PhotoAdjust copyWith({
    double? exposure,
    double? brilliance,
    double? brightness,
    double? contrast,
    double? highlights,
    double? shadows,
    double? saturation,
    double? warmth,
  }) =>
      PhotoAdjust(
        exposure: exposure ?? this.exposure,
        brilliance: brilliance ?? this.brilliance,
        brightness: brightness ?? this.brightness,
        contrast: contrast ?? this.contrast,
        highlights: highlights ?? this.highlights,
        shadows: shadows ?? this.shadows,
        saturation: saturation ?? this.saturation,
        warmth: warmth ?? this.warmth,
      );
}

/// A lookup-free per-pixel tone function, applied in place. Exposure works
/// in stops (±1), brilliance lifts shadows and tames highlights together,
/// shadows/highlights act only on the dark/bright half.
void applyAdjust(img.Image im, PhotoAdjust a) {
  if (a.isNeutral) return;
  final gain = math.pow(2, a.exposure).toDouble();
  final contrast = a.contrast >= 0 ? 1 + a.contrast : 1 + a.contrast * 0.6;
  final shadows = a.shadows * 0.45 + a.brilliance * 0.35;
  final highlights = a.highlights * 0.45 - a.brilliance * 0.25;
  final saturation = 1 + a.saturation + a.brilliance * 0.1;
  final warm = a.warmth * 0.08;
  final bright = a.brightness * 0.25;
  double clamp(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);
  for (final p in im) {
    var r = p.rNormalized * gain + bright;
    var g = p.gNormalized * gain + bright;
    var b = p.bNormalized * gain + bright;
    r = (r - 0.5) * contrast + 0.5;
    g = (g - 0.5) * contrast + 0.5;
    b = (b - 0.5) * contrast + 0.5;
    final l = clamp(0.299 * r + 0.587 * g + 0.114 * b);
    var d = 0.0;
    if (l < 0.5) {
      final w = 1 - l * 2;
      d += shadows * w * w;
    } else {
      final w = (l - 0.5) * 2;
      d += highlights * w * w;
    }
    r += d;
    g += d;
    b += d;
    final l2 = 0.299 * r + 0.587 * g + 0.114 * b;
    r = l2 + (r - l2) * saturation + warm;
    g = l2 + (g - l2) * saturation;
    b = l2 + (b - l2) * saturation - warm;
    p
      ..rNormalized = clamp(r)
      ..gNormalized = clamp(g)
      ..bNormalized = clamp(b);
  }
}

/// One subject found by segmentation: confidences (0–1) for the box
/// [x], [y], [w]×[h] in photo pixels.
typedef SubjectMask = ({int x, int y, int w, int h, List<double> conf});

/// The person's alpha (0–1, [w]×[h]): the subject under the face centre
/// (so a sofa, plant or second person next to them is left out), else the
/// largest subject, else the whole foreground. Null if there is nothing.
Float32List? pickPerson(int w, int h, List<SubjectMask> subjects, List<double>? foreground, {FaceBox? face}) {
  SubjectMask? best;
  if (face != null) {
    final fx = ((face.left + face.width / 2) * w).round(), fy = ((face.top + face.height / 2) * h).round();
    var bestConf = 0.3;
    for (final s in subjects) {
      if (fx < s.x || fy < s.y || fx >= s.x + s.w || fy >= s.y + s.h) continue;
      final c = s.conf[(fy - s.y) * s.w + (fx - s.x)];
      if (c > bestConf) (best, bestConf) = (s, c);
    }
  }
  if (best == null) {
    var bestArea = 0.0;
    for (final s in subjects) {
      var area = 0.0;
      for (final c in s.conf) {
        area += c;
      }
      if (area > bestArea) (best, bestArea) = (s, area);
    }
  }
  final out = Float32List(w * h);
  if (best != null) {
    final s = best;
    for (var y = 0; y < s.h; y++) {
      final py = s.y + y;
      if (py < 0 || py >= h) continue;
      for (var x = 0; x < s.w; x++) {
        final px = s.x + x;
        if (px >= 0 && px < w) out[py * w + px] = s.conf[y * s.w + x];
      }
    }
    return out;
  }
  if (foreground == null || foreground.length != w * h) return null;
  for (var i = 0; i < out.length; i++) {
    out[i] = foreground[i];
  }
  return out;
}

/// Cleans the person's alpha and fits it to the photo: stray patches not
/// joined to the person are dropped, a guided filter (with the photo's
/// brightness [gray], 0–255, as guide) moves the edge onto the real edge of
/// hair and shoulders, and a soft step keeps the edge tight, not ghostly.
Uint8List refineMask(Float32List alpha, Uint8List gray, int w, int h) {
  final a = _keepLargest(alpha, w, h);
  final guide = Float32List(w * h);
  for (var i = 0; i < guide.length; i++) {
    guide[i] = gray[i] / 255;
  }
  final r = math.max(3, (math.max(w, h) / 160).round());
  final q = guidedFilter(guide, a, w, h, r, 1e-3);
  final out = Uint8List(w * h);
  for (var i = 0; i < out.length; i++) {
    final t = ((q[i] - 0.3) / 0.4).clamp(0.0, 1.0);
    out[i] = (t * t * (3 - 2 * t) * 255).round();
  }
  return out;
}

/// Alpha with everything outside its largest connected region (alpha above
/// 0.15) set to zero.
Float32List _keepLargest(Float32List alpha, int w, int h) {
  final label = Int32List(w * h);
  final queue = Int32List(w * h);
  var next = 0, bestLabel = 0, bestSize = 0;
  for (var start = 0; start < label.length; start++) {
    if (label[start] != 0 || alpha[start] <= 0.15) continue;
    next++;
    var head = 0, tail = 0;
    queue[tail++] = start;
    label[start] = next;
    while (head < tail) {
      final i = queue[head++];
      final x = i % w;
      void visit(int n) {
        if (label[n] == 0 && alpha[n] > 0.15) {
          label[n] = next;
          queue[tail++] = n;
        }
      }

      if (x > 0) visit(i - 1);
      if (x < w - 1) visit(i + 1);
      if (i >= w) visit(i - w);
      if (i + w < w * h) visit(i + w);
    }
    if (tail > bestSize) (bestSize, bestLabel) = (tail, next);
  }
  final out = Float32List(w * h);
  for (var i = 0; i < out.length; i++) {
    if (label[i] == bestLabel) out[i] = alpha[i];
  }
  return out;
}

/// He, Sun & Tang's guided filter with a single-channel guide [g]:
/// smooths [p] while keeping the edges that [g] has.
Float32List guidedFilter(Float32List g, Float32List p, int w, int h, int r, double eps) {
  final n = w * h;
  final gp = Float32List(n), gg = Float32List(n);
  for (var i = 0; i < n; i++) {
    gp[i] = g[i] * p[i];
    gg[i] = g[i] * g[i];
  }
  final mg = boxMean(g, w, h, r), mp = boxMean(p, w, h, r);
  final mgp = boxMean(gp, w, h, r), mgg = boxMean(gg, w, h, r);
  final ca = gp, cb = gg; // reused as the a and b coefficients
  for (var i = 0; i < n; i++) {
    final va = mgg[i] - mg[i] * mg[i];
    final a = (mgp[i] - mg[i] * mp[i]) / (va + eps);
    ca[i] = a;
    cb[i] = mp[i] - a * mg[i];
  }
  final ma = boxMean(ca, w, h, r), mb = boxMean(cb, w, h, r);
  final out = Float32List(n);
  for (var i = 0; i < n; i++) {
    out[i] = ma[i] * g[i] + mb[i];
  }
  return out;
}

/// Mean over the (2r+1)² square around each pixel, clipped at the edges.
Float32List boxMean(Float32List src, int w, int h, int r) {
  final tmp = Float32List(w * h), out = Float32List(w * h);
  for (var y = 0; y < h; y++) {
    final row = y * w;
    var s = 0.0;
    for (var x = 0; x <= math.min(r, w - 1); x++) {
      s += src[row + x];
    }
    for (var x = 0; x < w; x++) {
      final lo = x - r, hi = x + r;
      tmp[row + x] = s / (math.min(hi, w - 1) - math.max(lo, 0) + 1);
      if (hi + 1 < w) s += src[row + hi + 1];
      if (lo >= 0) s -= src[row + lo];
    }
  }
  for (var x = 0; x < w; x++) {
    var s = 0.0;
    for (var y = 0; y <= math.min(r, h - 1); y++) {
      s += tmp[y * w + x];
    }
    for (var y = 0; y < h; y++) {
      final lo = y - r, hi = y + r;
      out[y * w + x] = s / (math.min(hi, h - 1) - math.max(lo, 0) + 1);
      if (hi + 1 < h) s += tmp[(hi + 1) * w + x];
      if (lo >= 0) s -= tmp[lo * w + x];
    }
  }
  return out;
}

/// A mask of [w]×[h] scaled to [nw]×[nh] with bilinear filtering, so an
/// edge stays smooth when a small mask is enlarged.
Uint8List scaleMask(Uint8List mask, int w, int h, int nw, int nh) {
  if (w == nw && h == nh) return mask;
  final out = Uint8List(nw * nh);
  for (var y = 0; y < nh; y++) {
    final fy = ((y + 0.5) * h / nh - 0.5).clamp(0.0, h - 1.0);
    final y0 = fy.floor(), y1 = math.min(y0 + 1, h - 1);
    final ty = fy - y0;
    for (var x = 0; x < nw; x++) {
      final fx = ((x + 0.5) * w / nw - 0.5).clamp(0.0, w - 1.0);
      final x0 = fx.floor(), x1 = math.min(x0 + 1, w - 1);
      final tx = fx - x0;
      final top = mask[y0 * w + x0] * (1 - tx) + mask[y0 * w + x1] * tx;
      final bottom = mask[y1 * w + x0] * (1 - tx) + mask[y1 * w + x1] * tx;
      out[y * nw + x] = (top * (1 - ty) + bottom * ty).round();
    }
  }
  return out;
}

/// Puts the person (alpha [mask], same size as [im]) on a plain [rgb] colour.
void replaceBackground(img.Image im, Uint8List mask, int rgb) {
  final br = (rgb >> 16) & 0xFF, bg = (rgb >> 8) & 0xFF, bb = rgb & 0xFF;
  for (final p in im) {
    final a = mask[p.y * im.width + p.x] / 255;
    if (a >= 1) continue;
    p
      ..r = p.r * a + br * (1 - a)
      ..g = p.g * a + bg * (1 - a)
      ..b = p.b * a + bb * (1 - a);
  }
}

/// Quarter turns clockwise, mirror, then a small straightening angle. The
/// straightened picture is cut to the largest same-shaped rectangle inside
/// it, so no empty corners appear.
img.Image orient(img.Image src, {int quarterTurns = 0, bool flip = false, double straighten = 0}) {
  var im = src;
  final q = quarterTurns % 4;
  if (q != 0) im = img.copyRotate(im, angle: q * 90);
  if (flip) im = img.flipHorizontal(im.clone());
  if (straighten.abs() < 0.05) return im;
  final w = im.width.toDouble(), h = im.height.toDouble();
  final t = straighten.abs() * math.pi / 180;
  final c = math.cos(t), s = math.sin(t);
  final f = math.min(w / (w * c + h * s), h / (w * s + h * c));
  final rotated = img.copyRotate(im, angle: straighten, interpolation: img.Interpolation.linear);
  final cw = (w * f).floor(), ch = (h * f).floor();
  return img.copyCrop(rotated,
      x: (rotated.width - cw) ~/ 2, y: (rotated.height - ch) ~/ 2, width: cw, height: ch);
}

/// A crop as fractions (0–1) of the oriented picture.
class CropRect {
  const CropRect(this.x, this.y, this.w, this.h);
  final double x, y, w, h;

  /// Moved and scaled so it stays inside the picture.
  CropRect clamped() {
    var cw = w, ch = h;
    if (cw > 1) { ch /= cw; cw = 1; }
    if (ch > 1) { cw /= ch; ch = 1; }
    return CropRect(x.clamp(0.0, 1 - cw), y.clamp(0.0, 1 - ch), cw, ch);
  }

  @override
  bool operator ==(Object other) =>
      other is CropRect && other.x == x && other.y == y && other.w == w && other.h == h;
  @override
  int get hashCode => Object.hash(x, y, w, h);
}

/// The biggest crop of shape [aspect] (width/height) for a [pw]×[ph]
/// picture: around the face like a passport photo when [face] is known
/// (face ≈ 60% of the height, a little room above the hair), else centred
/// and a little high.
CropRect initialCrop(int pw, int ph, double aspect, {FaceBox? face}) {
  final w = pw.toDouble(), h = ph.toDouble();
  if (face != null) {
    var ch = face.height * h / 0.6;
    var cw = ch * aspect;
    if (ch > h) { ch = h; cw = ch * aspect; }
    if (cw > w) { cw = w; ch = cw / aspect; }
    final cx = (face.left + face.width / 2) * w;
    final x = (cx - cw / 2).clamp(0.0, w - cw);
    final y = (face.top * h - ch * 0.22).clamp(0.0, h - ch);
    return CropRect(x / w, y / h, cw / w, ch / h);
  }
  var cw = w, ch = w / aspect;
  if (ch > h) { ch = h; cw = h * aspect; }
  return CropRect((w - cw) / 2 / w, (h - ch) * 0.3 / h, cw / w, ch / h);
}

enum PhotoBorder { none, black, grey }

/// Everything chosen in the photo maker.
class PhotoEdit {
  const PhotoEdit({
    required this.size,
    required this.crop,
    this.quarterTurns = 0,
    this.flip = false,
    this.straighten = 0,
    this.adjust = PhotoAdjust.none,
    this.background,
    this.border = PhotoBorder.none,
    this.name,
    this.date,
  });

  final PhotoSize size;
  final CropRect crop;
  final int quarterTurns;
  final bool flip;
  final double straighten;
  final PhotoAdjust adjust;

  /// Plain background colour (0xRRGGBB), or null to keep the original.
  final int? background;
  final PhotoBorder border;

  /// Name and date printed in a strip under the photo, when either is set.
  final String? name, date;

  bool get hasStrip => (name?.isNotEmpty ?? false) || (date?.isNotEmpty ?? false);
}

/// The look of the picture before cropping: adjusted, background replaced,
/// turned. Used for the on-screen preview (on a small copy) and the export.
img.Image editedBase(img.Image source, Uint8List? mask, PhotoEdit e) {
  final im = source.clone();
  applyAdjust(im, e.adjust);
  if (e.background != null && mask != null) replaceBackground(im, mask, e.background!);
  return orient(im, quarterTurns: e.quarterTurns, flip: e.flip, straighten: e.straighten);
}

/// Pixel size of the finished photo at 300 dpi (photo plus name strip).
(int, int) photoPixels(PhotoSize size) =>
    ((size.widthMm / 25.4 * 300).round(), (size.heightMm / 25.4 * 300).round());

/// The finished photo at 300 dpi: cropped, sized, bordered, with the
/// optional name/date strip and a signature panel underneath.
img.Image renderPhoto(img.Image source, Uint8List? mask, PhotoEdit e, {img.Image? signature}) {
  final base = editedBase(source, mask, e);
  final (w, h) = photoPixels(e.size);
  final stripH = e.hasStrip ? (h * 0.16).round() : 0;
  final c = e.crop.clamped();
  var photo = img.copyCrop(base,
      x: (c.x * base.width).round(),
      y: (c.y * base.height).round(),
      width: math.max(1, (c.w * base.width).round()),
      height: math.max(1, (c.h * base.height).round()));
  photo = img.copyResize(photo, width: w, height: h - stripH, interpolation: img.Interpolation.cubic);
  if (e.hasStrip) photo = addNameDateStrip(photo, h, e.name ?? '', e.date ?? '');
  if (e.border != PhotoBorder.none) {
    final color = e.border == PhotoBorder.black ? img.ColorRgb8(0, 0, 0) : img.ColorRgb8(150, 150, 150);
    final t = math.max(2, (w / 140).round());
    for (var i = 0; i < t; i++) {
      img.drawRect(photo, x1: i, y1: i, x2: photo.width - 1 - i, y2: photo.height - 1 - i, color: color);
    }
  }
  if (signature != null) photo = withSignature(photo, signature);
  return photo;
}

/// The photo with a white panel underneath holding [signature], scaled to
/// fit with a margin. The panel is 40% of the photo's width tall.
img.Image withSignature(img.Image photo, img.Image signature) {
  final panelH = (photo.width * 0.4).round();
  final out = img.Image(width: photo.width, height: photo.height + panelH)
    ..clear(img.ColorRgb8(255, 255, 255));
  img.compositeImage(out, photo);
  final sig = flattenOnWhite(signature);
  final margin = (photo.width * 0.06).round();
  final maxW = photo.width - 2 * margin, maxH = panelH - 2 * margin;
  final scale = math.min(maxW / sig.width, maxH / sig.height);
  final sw = math.max(1, (sig.width * scale).round()), sh = math.max(1, (sig.height * scale).round());
  final fitted = img.copyResize(sig, width: sw, height: sh, interpolation: img.Interpolation.average);
  img.compositeImage(out, fitted, dstX: (photo.width - sw) ~/ 2, dstY: photo.height + (panelH - sh) ~/ 2);
  return out;
}
