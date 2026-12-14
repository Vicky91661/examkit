import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;

/// Strokes drawn on the signature pad, in pad coordinates.
typedef SignatureStrokes = List<List<Offset>>;

/// Draws [strokes] smoothly: a dot for a tap, curves through midpoints for a
/// line. Used both on screen and when exporting.
void paintSignature(Canvas canvas, SignatureStrokes strokes, Color ink, double width) {
  final paint = Paint()
    ..color = ink
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke
    ..isAntiAlias = true;
  for (final s in strokes) {
    if (s.isEmpty) continue;
    if (s.length == 1) {
      canvas.drawCircle(s.first, width / 2, Paint()..color = ink);
      continue;
    }
    final path = Path()..moveTo(s.first.dx, s.first.dy);
    for (var i = 1; i < s.length - 1; i++) {
      final mid = Offset((s[i].dx + s[i + 1].dx) / 2, (s[i].dy + s[i + 1].dy) / 2);
      path.quadraticBezierTo(s[i].dx, s[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(s.last.dx, s.last.dy);
    canvas.drawPath(path, paint);
  }
}

/// The signature as a file: drawn at [scale]× the pad size, trimmed to the
/// ink with a small margin. A transparent PNG, or a JPG on white.
Future<Uint8List> exportSignature(
  SignatureStrokes strokes,
  Size pad, {
  required Color ink,
  required double width,
  required bool transparent,
  double scale = 3,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  paintSignature(canvas, strokes, ink, width);
  final w = (pad.width * scale).round(), h = (pad.height * scale).round();
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  picture.dispose();
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  if (data == null) throw StateError('Could not draw the signature');
  final rgba = data.buffer.asUint8List();
  return Isolate.run(() => encodeSignature(rgba, w, h, transparent: transparent));
}

/// Trims RGBA pixels to the ink (alpha > 0) plus a margin of 4% of the
/// longer side, then encodes. Throws [StateError] when nothing was drawn.
Uint8List encodeSignature(Uint8List rgba, int w, int h, {required bool transparent}) {
  var image = img.Image.fromBytes(width: w, height: h, bytes: rgba.buffer, numChannels: 4);
  var minX = w, minY = h, maxX = -1, maxY = -1;
  for (final p in image) {
    if (p.a > 0) {
      if (p.x < minX) minX = p.x;
      if (p.x > maxX) maxX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.y > maxY) maxY = p.y;
    }
  }
  if (maxX < 0) throw StateError('Nothing drawn');
  final margin = ((maxX - minX > maxY - minY ? maxX - minX : maxY - minY) * 0.04).round() + 2;
  final x0 = (minX - margin).clamp(0, w - 1), y0 = (minY - margin).clamp(0, h - 1);
  final x1 = (maxX + margin).clamp(0, w - 1), y1 = (maxY + margin).clamp(0, h - 1);
  image = img.copyCrop(image, x: x0, y: y0, width: x1 - x0 + 1, height: y1 - y0 + 1);
  if (transparent) return img.encodePng(image);
  final white = img.Image(width: image.width, height: image.height)..clear(img.ColorRgb8(255, 255, 255));
  img.compositeImage(white, image);
  return img.encodeJpg(white, quality: 95);
}
