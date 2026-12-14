import 'dart:typed_data';

import 'package:examkit/core/imaging/signature.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// 200×100 transparent canvas with an ink block at x 50–69, y 40–49.
Uint8List _canvas() {
  final im = img.Image(width: 200, height: 100, numChannels: 4)..clear(img.ColorRgba8(0, 0, 0, 0));
  img.fillRect(im, x1: 50, y1: 40, x2: 69, y2: 49, color: img.ColorRgba8(0, 0, 0, 255));
  return im.getBytes(order: img.ChannelOrder.rgba);
}

void main() {
  test('trimmed to the ink with a small margin', () {
    final png = img.decodePng(encodeSignature(_canvas(), 200, 100, transparent: true))!;
    // ink is 20×10; margin = round(20 * 0.04) + 2 = 3 on each side
    expect((png.width, png.height), (26, 16));
    expect(png.getPixel(0, 0).a, 0); // still see-through
  });

  test('JPG version is on white', () {
    final jpg = img.decodeJpg(encodeSignature(_canvas(), 200, 100, transparent: false))!;
    final corner = jpg.getPixel(0, 0);
    expect(corner.r > 240 && corner.g > 240 && corner.b > 240, isTrue);
    final ink = jpg.getPixel(jpg.width ~/ 2, jpg.height ~/ 2);
    expect(ink.r < 40, isTrue);
  });

  test('an empty pad is refused', () {
    final empty = img.Image(width: 10, height: 10, numChannels: 4)..clear(img.ColorRgba8(0, 0, 0, 0));
    expect(() => encodeSignature(empty.getBytes(order: img.ChannelOrder.rgba), 10, 10, transparent: true),
        throwsStateError);
  });

  testWidgets('drawn strokes export as a trimmed image', (tester) async {
    final strokes = <List<Offset>>[
      [const Offset(20, 20), const Offset(60, 40), const Offset(100, 30)],
      [const Offset(120, 50)],
    ];
    final bytes = await tester.runAsync(() => exportSignature(strokes, const Size(300, 120),
        ink: const Color(0xFF000000), width: 3, transparent: true));
    final out = img.decodePng(bytes!)!;
    expect(out.width, lessThan(900));
    expect(out.width, greaterThan(250)); // ~100 px of ink at 3×
  });
}
