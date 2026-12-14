import 'dart:typed_data';

import 'package:examkit/core/imaging/aadhaar_mask.dart';
import 'package:examkit/core/pdf/pdf_sign.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Words laid out left to right, 10 px per character with 10 px gaps.
List<OcrWord> _line(List<String> words, {double y = 100}) {
  var x = 0.0;
  return [
    for (final w in words)
      () {
        final box = (left: x, top: y, right: x + w.length * 10, bottom: y + 20);
        x += w.length * 10 + 10;
        return (text: w, box: box);
      }(),
  ];
}

void main() {
  group('Aadhaar masking', () {
    test('hides the first 8 digits of "1234 5678 9012", keeps the last 4', () {
      final boxes = aadhaarMaskBoxes([_line(['1234', '5678', '9012'])]);
      expect(boxes, hasLength(2));
      expect(boxes.first.left, lessThanOrEqualTo(0));
      // Second box covers "5678" (x 50..90), nothing reaches "9012" (x 100+).
      expect(boxes.last.right, lessThan(100));
      expect(boxes.last.right, greaterThanOrEqualTo(90));
    });

    test('a 12-digit word is covered for its first 8 characters', () {
      final boxes = aadhaarMaskBoxes([_line(['123456789012'])]);
      expect(boxes, hasLength(1));
      expect(boxes.single.right, closeTo(80, 0.01)); // 8 of 12 characters of a 120 px word
    });

    test('a 16-digit VID keeps only its last 4 digits', () {
      final boxes = aadhaarMaskBoxes([_line(['VID', ':', '9123', '4567', '8912', '3456'])]);
      expect(boxes, hasLength(3));
    });

    test('phone numbers, PIN codes, dates and enrolment numbers are left alone', () {
      final boxes = aadhaarMaskBoxes([
        _line(['Mobile:', '9876543210']),
        _line(['PIN', 'Code:', '800001']),
        _line(['DOB:', '01/01/2000']),
        _line(['Enrolment', 'No.:', '1234/12345/12345']),
      ]);
      expect(boxes, isEmpty);
    });

    test('masks are filled black on the picture, clipped to it', () {
      final im = img.Image(width: 20, height: 10)..clear(img.ColorRgb8(255, 255, 255));
      applyMasks(im, [(left: -5, top: 2, right: 8, bottom: 30)]);
      expect(im.getPixel(0, 5).r, 0);
      expect(im.getPixel(8, 9).r, 0);
      expect(im.getPixel(12, 5).r, 255);
      expect(im.getPixel(0, 0).r, 255);
    });
  });

  group('Signing', () {
    test('the signature darkens the page only where there is ink', () {
      final page = img.Image(width: 100, height: 100)..clear(img.ColorRgb8(200, 200, 200));
      // A grey form line under the signature must stay visible.
      for (var x = 0; x < 100; x++) {
        page.setPixelRgb(x, 55, 90, 90, 90);
      }
      // Signature: white paper with a black dot in the middle.
      final sig = img.Image(width: 20, height: 10)..clear(img.ColorRgb8(250, 250, 250));
      sig.setPixelRgb(10, 5, 0, 0, 0);
      final prepared = prepareSignature(Uint8List.fromList(img.encodePng(sig)));
      stampSignature(page, prepared, [(x: 0.4, y: 0.5, w: 0.2)]);
      expect(page.getPixel(50, 55).r, lessThan(90)); // ink over the line
      expect(page.getPixel(42, 55).r, 90); // line kept beside the ink
      expect(page.getPixel(42, 52).r, 200); // paper did not whiten or grey the page
      expect(page.getPixel(5, 5).r, 200);
    });

    test('a transparent PNG signature works the same', () {
      final sig = img.Image(width: 10, height: 10, numChannels: 4)..clear(img.ColorRgba8(0, 0, 0, 0));
      sig.setPixelRgba(5, 5, 10, 20, 120, 255);
      final prepared = prepareSignature(Uint8List.fromList(img.encodePng(sig)));
      expect(prepared.getPixel(0, 0).r, 255);
      expect(prepared.getPixel(5, 5).b, 120);
    });
  });
}
