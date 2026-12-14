import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// A rectangle in image pixels.
typedef PixelBox = ({double left, double top, double right, double bottom});

/// One word read by OCR, with its box. Words come grouped by line.
typedef OcrWord = ({String text, PixelBox box});

/// Boxes that hide all but the last 4 digits of every Aadhaar number
/// (12 digits) and Virtual ID (16 digits) in the OCR [lines], the way
/// UIDAI's own masked Aadhaar shows "XXXX XXXX 1234".
///
/// A number may be read as "1234 5678 9012", "12345678 9012" or one
/// 12-digit word; neighbouring digit-only words in a line are joined and
/// covered character by character. Other numbers (phone 10, PIN code 6,
/// dates, enrolment numbers with slashes) are left alone.
List<PixelBox> aadhaarMaskBoxes(List<List<OcrWord>> lines) {
  final out = <PixelBox>[];
  for (final line in lines) {
    var run = <OcrWord>[];
    void flush() {
      final digits = run.fold(0, (n, w) => n + w.text.length);
      if (digits == 12 || digits == 16) out.addAll(_cover(run, digits - 4));
      run = [];
    }

    for (final w in line) {
      final t = w.text.replaceAll(RegExp(r'\s'), '');
      if (RegExp(r'^\d{1,16}$').hasMatch(t)) {
        run.add((text: t, box: w.box));
      } else {
        flush();
      }
    }
    flush();
  }
  return out;
}

/// Covers the first [hide] digits of a run of digit words, splitting a
/// word's box in proportion to its characters.
List<PixelBox> _cover(List<OcrWord> run, int hide) {
  final out = <PixelBox>[];
  var start = 0;
  for (final w in run) {
    final n = w.text.length;
    final take = (hide - start).clamp(0, n);
    start += n;
    if (take == 0) break;
    final b = w.box;
    final padY = (b.bottom - b.top) * 0.12;
    final padX = (b.bottom - b.top) * 0.08;
    final right = take == n ? b.right + padX : b.left + (b.right - b.left) * take / n;
    out.add((left: b.left - padX, top: b.top - padY, right: right, bottom: b.bottom + padY));
  }
  return out;
}

/// Fills each box solid black on [im] (clipped to the picture).
void applyMasks(img.Image im, List<PixelBox> boxes) {
  final black = img.ColorRgb8(0, 0, 0);
  for (final b in boxes) {
    final x1 = math.max(0, b.left.floor()), y1 = math.max(0, b.top.floor());
    final x2 = math.min(im.width - 1, b.right.ceil()), y2 = math.min(im.height - 1, b.bottom.ceil());
    if (x2 < x1 || y2 < y1) continue;
    img.fillRect(im, x1: x1, y1: y1, x2: x2, y2: y2, color: black);
  }
}
