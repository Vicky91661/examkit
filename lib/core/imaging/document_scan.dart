import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'image_pipeline.dart';

/// Normalised point (0–1 of width and height).
typedef NPoint = (double, double);

enum PageFilter { original, enhanced, grayscale, blackWhite }

/// How a scanned page is turned: quarter turns clockwise, then a
/// perspective crop to [corners] (TL, TR, BR, BL on the turned image), then
/// a [filter]. The original photo is never changed.
class PageEdit {
  const PageEdit({this.quarterTurns = 0, this.corners, this.filter = PageFilter.original});

  final int quarterTurns;
  final List<NPoint>? corners;
  final PageFilter filter;

  static const none = PageEdit();

  bool get isNone => quarterTurns % 4 == 0 && corners == null && filter == PageFilter.original;

  PageEdit copyWith({int? quarterTurns, List<NPoint>? corners, bool clearCorners = false, PageFilter? filter}) =>
      PageEdit(
        quarterTurns: quarterTurns ?? this.quarterTurns,
        corners: clearCorners ? null : (corners ?? this.corners),
        filter: filter ?? this.filter,
      );

  /// Turned a quarter clockwise, keeping the crop on the same paper.
  PageEdit rotated() => PageEdit(
        quarterTurns: (quarterTurns + 1) % 4,
        corners: corners == null ? null : orderCorners([for (final (x, y) in corners!) (1 - y, x)]),
        filter: filter,
      );
}

typedef PdfPage = ({Uint8List bytes, int width, int height});

/// Applies [edit] to a photo and returns a JPEG ready for a PDF page.
Future<PdfPage> applyPageEdit(Uint8List source, PageEdit edit, {int maxSide = 2000, int quality = 85}) =>
    Isolate.run(() {
      final out = renderEdit(_decode(source, maxSide), edit);
      return (bytes: img.encodeJpg(out, quality: quality), width: out.width, height: out.height);
    });

/// The photo turned by [quarterTurns] and shrunk to [maxSide], for the crop
/// screen, with automatically found document corners (null if none found).
Future<({Uint8List bytes, int width, int height, List<NPoint>? corners})> cropPreview(
        Uint8List source, int quarterTurns, {int maxSide = 1400}) =>
    Isolate.run(() {
      final image = _turn(_decode(source, maxSide), quarterTurns);
      return (
        bytes: img.encodeJpg(image, quality: 85),
        width: image.width,
        height: image.height,
        corners: detectCorners(image),
      );
    });

/// Document corners on a photo before any edit, or null.
Future<List<NPoint>?> findCorners(Uint8List source) =>
    Isolate.run(() => detectCorners(_decode(source, 600)));

img.Image _decode(Uint8List source, int maxSide) {
  var image = img.decodeImage(source);
  if (image == null) throw const FormatException('This file is not a supported image.');
  image = flattenOnWhite(img.bakeOrientation(image));
  final longest = math.max(image.width, image.height);
  if (longest > maxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: maxSide, interpolation: img.Interpolation.average)
        : img.copyResize(image, height: maxSide, interpolation: img.Interpolation.average);
  }
  return image;
}

img.Image _turn(img.Image image, int quarterTurns) {
  final q = quarterTurns % 4;
  return q == 0 ? image : img.copyRotate(image, angle: 90 * q);
}

/// Synchronous edit, for isolates and tests.
img.Image renderEdit(img.Image source, PageEdit edit) {
  var image = _turn(source, edit.quarterTurns);
  final c = edit.corners;
  if (c != null) image = perspectiveCrop(image, c);
  return applyFilter(image, edit.filter);
}

/// Straightens the quadrilateral [c] (TL, TR, BR, BL, normalised) into a
/// rectangle.
img.Image perspectiveCrop(img.Image src, List<NPoint> c) {
  final w = src.width - 1, h = src.height - 1;
  final p = [for (final (x, y) in c) (x.clamp(0.0, 1.0) * w, y.clamp(0.0, 1.0) * h)];
  double dist((double, double) a, (double, double) b) => math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));
  final outW = math.max(dist(p[0], p[1]), dist(p[3], p[2])).round().clamp(16, 6000);
  final outH = math.max(dist(p[0], p[3]), dist(p[1], p[2])).round().clamp(16, 6000);
  img.Point pt((double, double) v) => img.Point(v.$1, v.$2);
  return img.copyRectify(src,
      topLeft: pt(p[0]),
      topRight: pt(p[1]),
      bottomRight: pt(p[2]),
      bottomLeft: pt(p[3]),
      interpolation: img.Interpolation.linear,
      toImage: img.Image(width: outW, height: outH, numChannels: src.numChannels));
}

/// Sorts four points into TL, TR, BR, BL.
List<NPoint> orderCorners(List<NPoint> pts) {
  NPoint best(double Function(NPoint) score) => pts.reduce((a, b) => score(a) >= score(b) ? a : b);
  return [
    best((p) => -(p.$1 + p.$2)), // top-left: smallest x + y
    best((p) => p.$1 - p.$2), // top-right: largest x − y
    best((p) => p.$1 + p.$2), // bottom-right: largest x + y
    best((p) => p.$2 - p.$1), // bottom-left: largest y − x
  ];
}

// ---------------------------------------------------------------- detection

/// Finds a document that stands out from its background (usually paper
/// brighter than a table) and returns its corners, or null when nothing
/// convincing is found. Works on a small copy, so it is fast.
List<NPoint>? detectCorners(img.Image source) {
  const side = 256;
  final small = source.width >= source.height
      ? img.copyResize(source, width: side, interpolation: img.Interpolation.average)
      : img.copyResize(source, height: side, interpolation: img.Interpolation.average);
  final w = small.width, h = small.height, n = w * h;
  final lum = Uint8List(n);
  for (final px in small) {
    lum[px.y * w + px.x] = img.getLuminanceRgb(px.r, px.g, px.b).round().clamp(0, 255);
  }
  final t = _otsu(lum);

  // Try the bright side first (paper on a table), then the dark side (a dark
  // card on a white sheet).
  for (final bright in [true, false]) {
    final mask = Uint8List(n);
    for (var i = 0; i < n; i++) {
      mask[i] = (bright ? lum[i] > t : lum[i] <= t) ? 1 : 0;
    }
    final region = _largestRegion(mask, w, h);
    if (region == null) continue;
    final area = region.length / n;
    if (area < 0.12 || area > 0.97) continue;
    // The region must not be the background: it should not hug all four
    // image borders.
    var touches = 0;
    var minX = w, maxX = 0, minY = h, maxY = 0;
    for (final i in region) {
      final x = i % w, y = i ~/ w;
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }
    if (minX <= 1) touches++;
    if (minY <= 1) touches++;
    if (maxX >= w - 2) touches++;
    if (maxY >= h - 2) touches++;
    if (touches >= 4) continue;

    var tl = region.first, tr = tl, br = tl, bl = tl;
    double s(int i, double a, double b) => a * (i % w) + b * (i ~/ w);
    for (final i in region) {
      if (s(i, 1, 1) < s(tl, 1, 1)) tl = i;
      if (s(i, 1, 1) > s(br, 1, 1)) br = i;
      if (s(i, 1, -1) > s(tr, 1, -1)) tr = i;
      if (s(i, -1, 1) > s(bl, -1, 1)) bl = i;
    }
    final quad = [for (final i in [tl, tr, br, bl]) ((i % w + 0.5) / w, (i ~/ w + 0.5) / h)];
    // A real page fills most of its own corner-quad; a blob does not.
    if (region.length / n < 0.75 * _quadArea(quad)) continue;
    return quad;
  }
  return null;
}

int _otsu(Uint8List lum) {
  final hist = List<int>.filled(256, 0);
  for (final v in lum) {
    hist[v]++;
  }
  final total = lum.length;
  var sum = 0.0;
  for (var i = 0; i < 256; i++) {
    sum += i * hist[i];
  }
  var sumB = 0.0, wB = 0, best = 0.0, threshold = 127;
  for (var i = 0; i < 256; i++) {
    wB += hist[i];
    if (wB == 0) continue;
    final wF = total - wB;
    if (wF == 0) break;
    sumB += i * hist[i];
    final mB = sumB / wB, mF = (sum - sumB) / wF;
    final between = wB * wF * (mB - mF) * (mB - mF);
    if (between > best) {
      best = between;
      threshold = i;
    }
  }
  return threshold;
}

/// Pixel indexes of the largest 4-connected region of 1s.
List<int>? _largestRegion(Uint8List mask, int w, int h) {
  final seen = Uint8List(mask.length);
  List<int>? best;
  final stack = <int>[];
  for (var start = 0; start < mask.length; start++) {
    if (mask[start] == 0 || seen[start] == 1) continue;
    final region = <int>[];
    stack.add(start);
    seen[start] = 1;
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      region.add(i);
      final x = i % w, y = i ~/ w;
      for (final j in [if (x > 0) i - 1, if (x < w - 1) i + 1, if (y > 0) i - w, if (y < h - 1) i + w]) {
        if (mask[j] == 1 && seen[j] == 0) {
          seen[j] = 1;
          stack.add(j);
        }
      }
    }
    if (best == null || region.length > best.length) best = region;
  }
  return best;
}

double _quadArea(List<NPoint> q) {
  var a = 0.0;
  for (var i = 0; i < 4; i++) {
    final (x1, y1) = q[i];
    final (x2, y2) = q[(i + 1) % 4];
    a += x1 * y2 - x2 * y1;
  }
  return a.abs() / 2;
}

// ------------------------------------------------------------------ filters

img.Image applyFilter(img.Image src, PageFilter f) => switch (f) {
      PageFilter.original => src,
      PageFilter.enhanced => _enhance(src, color: true),
      PageFilter.grayscale => _enhance(src, color: false),
      PageFilter.blackWhite => _blackWhite(src),
    };

/// Lighting estimate: a heavily blurred copy of the page, so dividing by it
/// removes shadows and turns paper white.
img.Image _background(img.Image src) {
  final tiny = img.copyResize(src, width: math.max(8, src.width ~/ 24), interpolation: img.Interpolation.average);
  // Ink is darker than paper; a max filter keeps the paper level.
  final maxed = tiny.clone();
  for (final p in maxed) {
    var r = 0.0, g = 0.0, b = 0.0;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final q = tiny.getPixelClamped(p.x + dx, p.y + dy);
        r = math.max(r, q.r.toDouble());
        g = math.max(g, q.g.toDouble());
        b = math.max(b, q.b.toDouble());
      }
    }
    p
      ..r = r
      ..g = g
      ..b = b;
  }
  img.gaussianBlur(maxed, radius: 2);
  return img.copyResize(maxed, width: src.width, height: src.height, interpolation: img.Interpolation.linear);
}

img.Image _enhance(img.Image src, {required bool color}) {
  final bg = _background(src);
  final out = img.Image(width: src.width, height: src.height);
  for (final p in src) {
    final b = bg.getPixel(p.x, p.y);
    double ch(num v, num base) => (v / math.max(base, 40) * 255);
    var r = ch(p.r, b.r), g = ch(p.g, b.g), bl = ch(p.b, b.b);
    if (!color) {
      final y = 0.299 * r + 0.587 * g + 0.114 * bl;
      r = g = bl = y;
    }
    // Gentle S-curve: darker ink, whiter paper.
    double curve(double v) => (255 * math.pow((v / 255).clamp(0.0, 1.0), 1.6)).toDouble();
    out.setPixelRgb(p.x, p.y, curve(r), curve(g), curve(bl));
  }
  return out;
}

img.Image _blackWhite(img.Image src) {
  final gray = _enhance(src, color: false);
  final lum = Uint8List(gray.width * gray.height);
  for (final p in gray) {
    lum[p.y * gray.width + p.x] = p.r.toInt().clamp(0, 255);
  }
  // After shadow removal paper is near white, so a fixed cut-off above the
  // Otsu split keeps faint pencil and stamps.
  final t = math.min(_otsu(lum) + 20, 225);
  final out = img.Image(width: gray.width, height: gray.height);
  for (final p in gray) {
    final v = lum[p.y * gray.width + p.x] > t ? 255 : 0;
    out.setPixelRgb(p.x, p.y, v, v, v);
  }
  return out;
}
