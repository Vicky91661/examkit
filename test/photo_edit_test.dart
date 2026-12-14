import 'dart:typed_data';

import 'package:examkit/core/imaging/photo_edit.dart';
import 'package:examkit/core/pdf/photo_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

img.Image _grey(int w, int h, int v) => img.Image(width: w, height: h)..clear(img.ColorRgb8(v, v, v));

void main() {
  test('neutral adjust changes nothing; exposure and shadows go the right way', () {
    final im = _grey(4, 4, 100);
    applyAdjust(im, PhotoAdjust.none);
    expect(im.getPixel(0, 0).r, 100);

    final brighter = _grey(4, 4, 100);
    applyAdjust(brighter, const PhotoAdjust(exposure: 1));
    expect(brighter.getPixel(0, 0).r, closeTo(200, 2));

    final lifted = _grey(4, 4, 40);
    applyAdjust(lifted, const PhotoAdjust(shadows: 1));
    expect(lifted.getPixel(0, 0).r, greaterThan(40));

    final bright = _grey(4, 4, 230);
    applyAdjust(bright, const PhotoAdjust(shadows: 1));
    expect(bright.getPixel(0, 0).r, 230); // shadows leave highlights alone
  });

  test('saturation -1 makes grey', () {
    final im = img.Image(width: 2, height: 2)..clear(img.ColorRgb8(200, 40, 40));
    applyAdjust(im, const PhotoAdjust(saturation: -1));
    final p = im.getPixel(0, 0);
    expect((p.r - p.g).abs() <= 1 && (p.g - p.b).abs() <= 1, isTrue);
  });

  test('the subject under the face is the person, not the sofa beside them', () {
    // 10×10 photo: a sofa (big) on the left, the person on the right.
    final sofa = (x: 0, y: 0, w: 6, h: 10, conf: List<double>.filled(60, 0.9));
    final person = (x: 6, y: 2, w: 4, h: 8, conf: List<double>.filled(32, 0.95));
    const face = (left: 0.65, top: 0.25, width: 0.3, height: 0.2);
    final a = pickPerson(10, 10, [sofa, person], null, face: face)!;
    expect(a[5 * 10 + 8], closeTo(0.95, 1e-6));
    expect(a[5 * 10 + 2], 0);
    // No face: the biggest subject.
    expect(pickPerson(10, 10, [sofa, person], null)![5 * 10 + 2], closeTo(0.9, 1e-6));
    expect(pickPerson(10, 10, [], null), isNull);
  });

  test('refined mask drops stray patches and follows the real edge', () {
    const w = 60, h = 40;
    // The photo: dark person on the left half (x < 30), light background.
    final gray = Uint8List(w * h);
    for (var i = 0; i < gray.length; i++) {
      gray[i] = i % w < 30 ? 40 : 220;
    }
    // A rough mask whose edge is off by 4 px, plus a stray patch.
    final alpha = Float32List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (x < 34) alpha[y * w + x] = 1;
        if (x >= 50 && x < 55 && y >= 5 && y < 10) alpha[y * w + x] = 1;
      }
    }
    final m = refineMask(alpha, gray, w, h);
    expect(m[20 * w + 10], greaterThan(240)); // person
    expect(m[7 * w + 52], 0); // stray patch gone
    expect(m[20 * w + 32], lessThan(m[20 * w + 27])); // edge moved toward x = 30
  });

  test('background replaced only outside the person', () {
    final im = _grey(2, 1, 50);
    replaceBackground(im, Uint8List.fromList([255, 0]), 0xFFFFFF);
    expect(im.getPixel(0, 0).r, 50);
    expect(im.getPixel(1, 0).r, 255);
  });

  test('quarter turns and straightening keep a full picture', () {
    final im = _grey(400, 300, 120);
    expect(orient(im, quarterTurns: 1).width, 300);
    final s = orient(im, straighten: 8);
    expect(s.width / s.height, closeTo(400 / 300, 0.02));
    expect(s.width, lessThan(400));
    // no empty (black) corners after straightening
    expect(s.getPixel(0, 0).r, closeTo(120, 3));
  });

  test('initial crop has the photo shape and stays inside', () {
    final aspect = 35 / 45;
    for (final face in [null, (left: 0.4, top: 0.2, width: 0.2, height: 0.25)]) {
      final c = initialCrop(1600, 1200, aspect, face: face);
      expect((c.w * 1600) / (c.h * 1200), closeTo(aspect, 0.01));
      expect(c.x >= 0 && c.y >= 0 && c.x + c.w <= 1.0001 && c.y + c.h <= 1.0001, isTrue);
    }
  });

  test('finished photo is the exact 300 dpi size; signature adds a panel', () {
    final src = _grey(1200, 1600, 128);
    final edit = PhotoEdit(size: PhotoSize.passport, crop: initialCrop(1200, 1600, 413 / 531));
    final out = renderPhoto(src, null, edit);
    expect((out.width, out.height), (413, 531));

    final bordered = renderPhoto(src, null,
        PhotoEdit(size: PhotoSize.stampSmall, crop: initialCrop(1200, 1600, 236 / 295), border: PhotoBorder.black));
    expect((bordered.width, bordered.height), photoPixels(PhotoSize.stampSmall));
    expect(bordered.getPixel(0, 0).r, 0);

    final sig = _grey(300, 100, 0);
    final withSig = renderPhoto(src, null, edit, signature: sig);
    expect(withSig.width, 413);
    expect(withSig.height, 531 + (413 * 0.4).round());
  });

  test('a small mask scales up smoothly, keeping inside and outside', () {
    // 4×1: person on the left half.
    final m = scaleMask(Uint8List.fromList([255, 255, 0, 0]), 4, 1, 16, 2);
    expect(m[0], 255);
    expect(m[15], 0);
    expect(m[7], inExclusiveRange(0, 255)); // soft edge, not a hard step
    expect(m.length, 32);
  });
}
