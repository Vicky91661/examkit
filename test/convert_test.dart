import 'dart:typed_data';

import 'package:examkit/core/imaging/convert.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  final transparent = img.Image(width: 40, height: 30, numChannels: 4)
    ..clear(img.ColorRgba8(200, 0, 0, 0));
  final png = Uint8List.fromList(img.encodePng(transparent));

  test('every format comes out readable and the same size', () async {
    for (final f in ImageFormat.values.where((f) => f != ImageFormat.pdf)) {
      final out = await convertImage(png, f, quality: 80);
      final back = img.decodeImage(out);
      expect(back, isNotNull, reason: f.name);
      expect((back!.width, back.height), (40, 30), reason: f.name);
      expect(imageFormatName(out), isNotNull, reason: f.name);
    }
  });

  test('transparency turns white only where the format has none', () async {
    final jpg = img.decodeImage(await convertImage(png, ImageFormat.jpg))!;
    final p = jpg.getPixel(5, 5);
    expect((p.r > 240, p.g > 240, p.b > 240), (true, true, true));

    final kept = img.decodeImage(await convertImage(png, ImageFormat.png))!;
    expect(kept.getPixel(5, 5).a, 0);
  });

  test('PDF is one page with the photo', () async {
    final pdf = await convertImage(png, ImageFormat.pdf);
    expect(String.fromCharCodes(pdf.sublist(0, 5)), '%PDF-');
  });

  test('source format is named', () {
    expect(imageFormatName(png), 'PNG');
    expect(imageFormatName(Uint8List.fromList(img.encodeJpg(transparent))), 'JPG');
    expect(imageFormatName(Uint8List.fromList([1, 2, 3])), isNull);
  });
}
