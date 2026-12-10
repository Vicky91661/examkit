import 'dart:math';
import 'dart:typed_data';

import 'package:examkit/core/imaging/image_pipeline.dart';
import 'package:examkit/core/imaging/image_spec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// A noisy colour "photo" so JPEG sizes behave like a real camera image.
Uint8List fakePhoto(int w, int h) {
  final rnd = Random(7);
  final image = img.Image(width: w, height: h);
  for (final p in image) {
    p
      ..r = (p.x * 255 ~/ w + rnd.nextInt(40)).clamp(0, 255)
      ..g = (p.y * 255 ~/ h + rnd.nextInt(40)).clamp(0, 255)
      ..b = rnd.nextInt(255);
  }
  return img.encodeJpg(image, quality: 95);
}

/// White paper with a dark scribble, like a signature photo.
Uint8List fakeSignature(int w, int h) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(235, 232, 225));
  for (var x = w ~/ 6; x < w * 5 ~/ 6; x++) {
    final y = (h / 2 + sin(x / 15) * h / 6).round();
    img.fillRect(image,
        x1: x, y1: y, x2: x + 3, y2: y + 3, color: img.ColorRgb8(20, 20, 60));
  }
  return img.encodeJpg(image, quality: 95);
}

void main() {
  test('IBPS-style photo hits exact pixels and the 20–50 KB window', () {
    const spec = ImageSpec(
        widthPx: 200, heightPx: 230, minKb: 20, maxKb: 50,
        process: ImageProcess.photo);
    final r = processImage(fakePhoto(1200, 1600), spec);
    expect(r.width, 200);
    expect(r.height, 230);
    expect(r.kb, inInclusiveRange(20, 50));
    expect(r.passed, isTrue, reason: r.checks.map((c) => c.detail).join(', '));
  });

  test('tiny clean signature below the minimum is padded up to it', () {
    const spec = ImageSpec(
        widthPx: 140, heightPx: 60, minKb: 10, maxKb: 20,
        process: ImageProcess.ink);
    final r = processImage(fakeSignature(1400, 600), spec);
    expect(r.kb, inInclusiveRange(10, 20));
    expect(r.passed, isTrue);
    // Padded file must still decode to the same picture.
    final decoded = img.decodeJpg(r.bytes)!;
    expect(decoded.width, 140);
  });

  test('centimetre spec converts at the DPI', () {
    const spec = ImageSpec(widthCm: 3.5, heightCm: 4.5, dpi: 200, minKb: 10, maxKb: 100);
    expect(spec.targetWidth, 276);
    expect(spec.targetHeight, 354);
  });

  test('date strip keeps total height', () {
    const spec = ImageSpec(
        widthPx: 500, heightPx: 600, minKb: 20, maxKb: 300,
        process: ImageProcess.photo, dateStrip: true);
    final r = processImage(fakePhoto(900, 1200), spec,
        stripName: 'Asha Kumari', stripDate: '10/12/2026');
    expect(r.height, 600);
    expect(r.passed, isTrue);
  });

  test('impossible max size throws SpecUnreachable', () {
    final image = img.decodeJpg(fakePhoto(2000, 2000))!;
    expect(() => fitToKb(image, 0.1, 0.5), throwsA(isA<SpecUnreachable>()));
  });

  test('crop to aspect keeps requested ratio', () {
    final image = img.Image(width: 1000, height: 1000);
    final c = cropToAspect(image, 200 / 230, biasTop: true);
    expect(c.width / c.height, closeTo(200 / 230, 0.01));
  });

  test('face crop keeps the face inside and the ratio exact', () {
    final image = img.Image(width: 1200, height: 1600);
    const face = (left: 0.6, top: 0.1, width: 0.25, height: 0.2);
    final c = cropAroundFace(image, 200 / 230, face);
    expect(c.width / c.height, closeTo(200 / 230, 0.01));
    expect(c.height, closeTo(0.2 * 1600 / 0.6, 2));
  });

  test('face near the edge is clamped inside the image', () {
    final image = img.Image(width: 800, height: 1000);
    const face = (left: 0.9, top: 0.0, width: 0.1, height: 0.5);
    final c = cropAroundFace(image, 0.78, face);
    expect(c.width, lessThanOrEqualTo(800));
    expect(c.height, lessThanOrEqualTo(1000));
  });
}
