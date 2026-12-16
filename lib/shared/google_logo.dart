import 'package:flutter/material.dart';

/// Google's four-colour "G", for "Continue with Google". On a dark button
/// it sits on a white circle, as Google's sign-in branding asks.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.17),
    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
    child: const CustomPaint(painter: _GPainter()),
  );
}

class _GPainter extends CustomPainter {
  const _GPainter();

  // Google's "G" on a 48×48 grid.
  static const _parts = [
    (
      0xFFEA4335,
      'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z',
    ),
    (
      0xFF4285F4,
      'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z',
    ),
    (
      0xFFFBBC05,
      'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z',
    ),
    (
      0xFF34A853,
      'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z',
    ),
  ];

  static final _paths = [for (final (color, d) in _parts) (Color(color), svgPath(d))];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    for (final (color, path) in _paths) {
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_GPainter oldDelegate) => false;
}

/// Parses SVG path data with the commands M, L, H, V, C, S and Z (either
/// case), enough for simple icons.
@visibleForTesting
Path svgPath(String d) {
  final tokens = RegExp(r'[MLHVCSZmlhvcsz]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?').allMatches(d).map((m) => m[0]!).toList();
  final path = Path();
  var i = 0, x = 0.0, y = 0.0, cx = 0.0, cy = 0.0, startX = 0.0, startY = 0.0;
  var cmd = '';
  double next() => double.parse(tokens[i++]);
  bool hasNumber() => i < tokens.length && !RegExp(r'^[A-Za-z]$').hasMatch(tokens[i]);
  while (i < tokens.length) {
    if (!hasNumber()) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + next();
        y = oy + next();
        path.moveTo(x, y);
        (startX, startY, cx, cy) = (x, y, x, y);
        cmd = rel ? 'l' : 'L'; // Further pairs are line-tos.
      case 'L':
        x = ox + next();
        y = oy + next();
        path.lineTo(x, y);
        (cx, cy) = (x, y);
      case 'H':
        x = ox + next();
        path.lineTo(x, y);
        (cx, cy) = (x, y);
      case 'V':
        y = oy + next();
        path.lineTo(x, y);
        (cx, cy) = (x, y);
      case 'C':
        final x1 = ox + next(), y1 = oy + next(), x2 = ox + next(), y2 = oy + next();
        x = ox + next();
        y = oy + next();
        path.cubicTo(x1, y1, x2, y2, x, y);
        (cx, cy) = (x2, y2);
      case 'S':
        // First control point mirrors the previous curve's second one.
        final x1 = 2 * x - cx, y1 = 2 * y - cy;
        final x2 = ox + next(), y2 = oy + next();
        x = ox + next();
        y = oy + next();
        path.cubicTo(x1, y1, x2, y2, x, y);
        (cx, cy) = (x2, y2);
      case 'Z':
        path.close();
        (x, y, cx, cy) = (startX, startY, startX, startY);
      default:
        throw FormatException('Unsupported path command $cmd');
    }
  }
  return path;
}
