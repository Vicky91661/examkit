import 'package:examkit/shared/google_logo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('svgPath reads relative, absolute and smooth curves', () {
    // The yellow part of the G: uses c, s, l, C and z.
    final p = svgPath(
        'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z');
    final b = p.getBounds();
    expect(b.left, closeTo(0, 0.01));
    expect(b.right, closeTo(10.53, 0.01));
    expect(b.top, closeTo(13.22, 0.01));
    expect(b.bottom, closeTo(34.78, 0.01));
  });

  test('svgPath H and V lines', () {
    final b = svgPath('M1 2H10V8h-4v2z').getBounds();
    expect([b.left, b.top, b.right, b.bottom], [1, 2, 10, 10]);
  });
}
