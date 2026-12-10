import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'face_check.dart' show FaceBox;
import 'image_spec.dart';

enum CheckKind { format, dimensions, fileSize }

/// One rule checked against a generated file. [value] and [required] are
/// language-neutral (numbers and units); the UI adds the words.
class SpecCheck {
  const SpecCheck(this.kind, this.ok, this.value, this.required);
  final CheckKind kind;
  final bool ok;
  final String value;
  final String required;

  /// English summary, for logs and tests.
  String get detail => '${kind.name}: $value (needs $required)';
}

class ProcessResult {
  const ProcessResult({
    required this.bytes,
    required this.width,
    required this.height,
    required this.quality,
    required this.padded,
    required this.checks,
  });

  final Uint8List bytes;
  final int width;
  final int height;

  /// JPEG quality that was finally used (1–100).
  final int quality;

  /// True when the file was below the minimum size even at quality 100 and
  /// was brought up to the minimum with a JPEG comment segment.
  final bool padded;
  final List<SpecCheck> checks;

  double get kb => bytes.lengthInBytes / 1024;
  bool get passed => checks.every((c) => c.ok);
}

class SpecUnreachable implements Exception {
  const SpecUnreachable(this.maxKb);
  final int maxKb;
  @override
  String toString() => 'Even at the lowest quality the image is above $maxKb KB.';
}

/// Runs [processImage] on a background isolate so the UI never freezes.
Future<ProcessResult> processImageInBackground(
  Uint8List source,
  ImageSpec spec, {
  String? stripName,
  String? stripDate,
  FaceBox? face,
}) {
  return Isolate.run(
    () => processImage(source, spec, stripName: stripName, stripDate: stripDate, face: face),
  );
}

/// Full pipeline: decode → orient → crop → clean → resize → (date strip) →
/// fit to the KB window → validate. With [face], photos are cropped around
/// the face instead of a fixed top-biased centre crop.
ProcessResult processImage(
  Uint8List source,
  ImageSpec spec, {
  String? stripName,
  String? stripDate,
  FaceBox? face,
}) {
  var image = img.decodeImage(source);
  if (image == null) {
    throw const FormatException('This file is not a supported image.');
  }
  image = flattenOnWhite(img.bakeOrientation(image));

  final tw = spec.targetWidth;
  final th = spec.targetHeight;
  final stripH = spec.dateStrip ? (th * 0.16).round() : 0;
  final photoH = th - stripH;

  if (spec.cropToAspect && face != null && spec.process == ImageProcess.photo) {
    image = cropAroundFace(image, tw / photoH, face);
  } else if (spec.cropToAspect) {
    image = cropToAspect(
      image,
      tw / photoH,
      biasTop: spec.process == ImageProcess.photo,
    );
  }
  if (spec.process == ImageProcess.ink) {
    image = cleanInk(image);
  }
  image = img.copyResize(
    image,
    width: tw,
    height: photoH,
    interpolation: image.width > tw
        ? img.Interpolation.average
        : img.Interpolation.cubic,
  );

  if (spec.dateStrip) {
    image = addNameDateStrip(image, th, stripName ?? '', stripDate ?? '');
  }

  final fit = fitToKb(image, spec.minKb, spec.maxKb);
  return ProcessResult(
    bytes: fit.bytes,
    width: image.width,
    height: image.height,
    quality: fit.quality,
    padded: fit.padded,
    checks: validate(fit.bytes, image.width, image.height, spec),
  );
}

/// Removes transparency (PNG screenshots, etc.) by drawing on white.
img.Image flattenOnWhite(img.Image src) {
  if (src.numChannels < 4) return src;
  final canvas = img.Image(width: src.width, height: src.height);
  img.fill(canvas, color: img.ColorRgb8(255, 255, 255));
  return img.compositeImage(canvas, src);
}

/// Crops [src] to [aspect] (width / height). With [biasTop] the vertical cut
/// keeps more of the top, where a face usually is.
img.Image cropToAspect(img.Image src, double aspect, {bool biasTop = false}) {
  final current = src.width / src.height;
  if ((current - aspect).abs() < 0.01) return src;
  if (current > aspect) {
    final w = (src.height * aspect).round();
    return img.copyCrop(src,
        x: (src.width - w) ~/ 2, y: 0, width: w, height: src.height);
  }
  final h = (src.width / aspect).round();
  final slack = src.height - h;
  final y = biasTop ? (slack * 0.3).round() : slack ~/ 2;
  return img.copyCrop(src, x: 0, y: y, width: src.width, height: h);
}

/// Passport-style crop: the face takes about 60% of the height, with some
/// room above for hair, centred left-right. Clamped inside the image.
img.Image cropAroundFace(img.Image src, double aspect, FaceBox face) {
  final w = src.width.toDouble(), h = src.height.toDouble();
  var ch = face.height * h / 0.6;
  var cw = ch * aspect;
  if (ch > h) { ch = h; cw = ch * aspect; }
  if (cw > w) { cw = w; ch = cw / aspect; }
  final cx = (face.left + face.width / 2) * w;
  final faceTop = face.top * h;
  final x = (cx - cw / 2).clamp(0.0, w - cw);
  final y = (faceTop - ch * 0.22).clamp(0.0, h - ch);
  return img.copyCrop(src, x: x.round(), y: y.round(), width: cw.round(), height: ch.round());
}

/// Signature / thumb clean-up: greyscale, pure white paper, darker ink.
img.Image cleanInk(img.Image src) {
  final out = img.grayscale(src.clone());
  var sum = 0.0;
  for (final p in out) {
    sum += p.r;
  }
  final mean = sum / (out.width * out.height);
  final threshold = mean * 0.78;
  for (final p in out) {
    final l = p.r.toDouble();
    final v = l >= threshold ? 255 : (l / threshold * 110).round();
    p
      ..r = v
      ..g = v
      ..b = v;
  }
  return out;
}

img.Image addNameDateStrip(
    img.Image photo, int totalHeight, String name, String date) {
  final canvas = img.Image(width: photo.width, height: totalHeight);
  img.fill(canvas, color: img.ColorRgb8(255, 255, 255));
  img.compositeImage(canvas, photo);
  final font = photo.width >= 300 ? img.arial24 : img.arial14;
  final lineH = font.lineHeight;
  final stripTop = photo.height;
  final black = img.ColorRgb8(0, 0, 0);
  img.drawString(canvas, name.toUpperCase(),
      font: font, x: 4, y: stripTop + 2, color: black);
  img.drawString(canvas, date,
      font: font, x: 4, y: stripTop + 2 + lineH, color: black);
  return canvas;
}

class FitResult {
  const FitResult(this.bytes, this.quality, this.padded);
  final Uint8List bytes;
  final int quality;
  final bool padded;
}

/// Finds the highest JPEG quality whose file is at most [maxKb] (binary
/// search, 6–7 encodes). If that file is still under [minKb], it is padded
/// with a JPEG comment segment, which every decoder ignores.
FitResult fitToKb(img.Image image, double minKb, double maxKb) {
  final maxBytes = (maxKb * 1024).floor();
  final minBytes = (minKb * 1024).ceil();
  var lo = 1, hi = 100;
  Uint8List? best;
  var bestQ = 0;
  while (lo <= hi) {
    final q = (lo + hi) ~/ 2;
    final bytes = img.encodeJpg(image, quality: q);
    if (bytes.lengthInBytes > maxBytes) {
      hi = q - 1;
    } else {
      best = bytes;
      bestQ = q;
      lo = q + 1;
    }
  }
  if (best == null) {
    throw SpecUnreachable(maxKb.round());
  }
  if (best.lengthInBytes >= minBytes) return FitResult(best, bestQ, false);

  final target = minBytes + 512 <= maxBytes ? minBytes + 512 : minBytes;
  return FitResult(padJpeg(best, target), bestQ, true);
}

/// Inserts COM (comment) segments right after the JPEG SOI marker until the
/// file is at least [targetBytes] long.
Uint8List padJpeg(Uint8List jpeg, int targetBytes) {
  var need = targetBytes - jpeg.lengthInBytes;
  if (need <= 0) return jpeg;
  final out = BytesBuilder(copy: false)..add(jpeg.sublist(0, 2));
  while (need > 0) {
    final data = (need - 4).clamp(1, 65533);
    final len = data + 2;
    out
      ..add([0xFF, 0xFE, len >> 8, len & 0xFF])
      ..add(Uint8List(data)..fillRange(0, data, 0x20));
    need -= data + 4;
  }
  out.add(jpeg.sublist(2));
  return out.toBytes();
}

List<SpecCheck> validate(Uint8List bytes, int w, int h, ImageSpec spec) {
  final kb = bytes.lengthInBytes / 1024;
  final isJpeg =
      bytes.length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8;
  return [
    SpecCheck(CheckKind.format, isJpeg, isJpeg ? 'JPG' : '?', 'JPG'),
    SpecCheck(
      CheckKind.dimensions,
      w == spec.targetWidth && h == spec.targetHeight,
      '$w×$h px',
      '${spec.targetWidth}×${spec.targetHeight} px',
    ),
    SpecCheck(
      CheckKind.fileSize,
      kb >= spec.minKb && kb <= spec.maxKb,
      '${kb.toStringAsFixed(1)} KB',
      '${spec.minKb.round()}–${spec.maxKb.round()} KB',
    ),
  ];
}

/// Shrinks a camera photo for PDF pages (max side [maxSide] px, JPEG).
Future<({Uint8List bytes, int width, int height})> prepareForPdf(
    Uint8List source,
    {int maxSide = 2000,
    int quality = 85}) {
  return Isolate.run(() {
    var image = img.decodeImage(source);
    if (image == null) {
      throw const FormatException('This file is not a supported image.');
    }
    image = flattenOnWhite(img.bakeOrientation(image));
    final longest = image.width > image.height ? image.width : image.height;
    if (longest > maxSide) {
      image = image.width >= image.height
          ? img.copyResize(image, width: maxSide)
          : img.copyResize(image, height: maxSide);
    }
    return (
      bytes: img.encodeJpg(image, quality: quality),
      width: image.width,
      height: image.height,
    );
  });
}
