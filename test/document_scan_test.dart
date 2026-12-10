import 'dart:math' as math;

import 'package:examkit/core/imaging/document_scan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// A white page (with some "text") tilted on a dark table.
img.Image photoOfPage({List<(double, double)>? corners, int w = 800, int h = 600}) {
  final c = corners ?? [(0.25, 0.15), (0.78, 0.2), (0.72, 0.88), (0.2, 0.82)];
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(60, 50, 45));
  img.fillPolygon(image,
      vertices: [for (final (x, y) in c) img.Point(x * w, y * h)], color: img.ColorRgb8(235, 232, 225));
  for (var i = 0; i < 6; i++) {
    img.drawLine(image, x1: (0.35 * w).round(), y1: (0.35 * h + i * 30).round(),
        x2: (0.6 * w).round(), y2: (0.36 * h + i * 30).round(), color: img.ColorRgb8(30, 30, 30), thickness: 3);
  }
  return image;
}

double dist((double, double) a, (double, double) b) => math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));

void main() {
  test('finds the corners of a tilted page', () {
    final want = [(0.25, 0.15), (0.78, 0.2), (0.72, 0.88), (0.2, 0.82)];
    final got = detectCorners(photoOfPage(corners: want));
    expect(got, isNotNull);
    for (var i = 0; i < 4; i++) {
      expect(dist(got![i], want[i]), lessThan(0.03), reason: 'corner $i: ${got[i]} vs ${want[i]}');
    }
  });

  test('finds nothing on a plain or noisy picture', () {
    final plain = img.Image(width: 400, height: 300);
    img.fill(plain, color: img.ColorRgb8(200, 200, 200));
    expect(detectCorners(plain), isNull);
    final rnd = math.Random(1);
    final noise = img.Image(width: 300, height: 300);
    for (final p in noise) {
      final v = rnd.nextInt(256);
      p..r = v..g = v..b = v;
    }
    expect(detectCorners(noise), isNull);
  });

  test('perspective crop straightens to the page size', () {
    final src = photoOfPage();
    final out = perspectiveCrop(src, [(0.25, 0.15), (0.78, 0.2), (0.72, 0.88), (0.2, 0.82)]);
    expect(out.width, inInclusiveRange(410, 440));
    expect(out.height, inInclusiveRange(390, 420));
    // Corners of the result are paper, not table.
    for (final (x, y) in [(5, 5), (out.width - 6, 5), (5, out.height - 6), (out.width - 6, out.height - 6)]) {
      expect(out.getPixel(x, y).r, greaterThan(180), reason: '($x,$y)');
    }
  });

  test('orderCorners sorts any order into TL, TR, BR, BL', () {
    final q = [(0.9, 0.9), (0.1, 0.1), (0.1, 0.9), (0.9, 0.1)];
    expect(orderCorners(q), [(0.1, 0.1), (0.9, 0.1), (0.9, 0.9), (0.1, 0.9)]);
  });

  test('rotating an edit keeps the crop on the same paper', () {
    const e = PageEdit(corners: [(0.1, 0.2), (0.9, 0.2), (0.9, 0.7), (0.1, 0.7)]);
    final r = e.rotated();
    expect(r.quarterTurns, 1);
    // (x, y) -> (1 - y, x) for a clockwise quarter turn.
    final want = [(0.3, 0.1), (0.8, 0.1), (0.8, 0.9), (0.3, 0.9)];
    for (var i = 0; i < 4; i++) {
      expect(dist(r.corners![i], want[i]), lessThan(1e-9));
    }
    expect(e.rotated().rotated().rotated().rotated().quarterTurns, 0);
    expect(PageEdit.none.isNone, isTrue);
    expect(e.copyWith(clearCorners: true).corners, isNull);
  });

  test('rotation swaps width and height', () {
    final out = renderEdit(img.Image(width: 40, height: 20), const PageEdit(quarterTurns: 1));
    expect((out.width, out.height), (20, 40));
  });

  test('filters whiten a shadowed page and keep the ink dark', () {
    // Paper with a shadow gradient and a dark line.
    final page = img.Image(width: 300, height: 200);
    for (final p in page) {
      final v = 230 - (p.x / 300 * 110); // 230 on the left, 120 in the shadow
      p..r = v..g = v..b = v - 5;
    }
    img.drawLine(page, x1: 20, y1: 100, x2: 280, y2: 100, color: img.ColorRgb8(20, 20, 20), thickness: 4);
    for (final f in [PageFilter.enhanced, PageFilter.grayscale, PageFilter.blackWhite]) {
      final out = applyFilter(page, f);
      expect(out.getPixel(250, 40).r, greaterThan(200), reason: '$f: shadowed paper should be white');
      expect(out.getPixel(250, 100).r, lessThan(90), reason: '$f: ink should stay dark');
    }
    final bw = applyFilter(page, PageFilter.blackWhite);
    expect({for (final p in bw) p.r.toInt()}, {0, 255});
    expect(identical(applyFilter(page, PageFilter.original), page), isTrue);
  });
}
