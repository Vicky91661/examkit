import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' as rx;

import '../../../core/imaging/aadhaar_mask.dart';
import '../../../core/imaging/image_pipeline.dart';
import '../../ocr/data/ocr_reader.dart';

/// One page of the Aadhaar being masked: a JPEG, its pixel size, its size
/// in PDF points (for a PDF), and the boxes found to hide.
class MaskPage {
  MaskPage({required this.jpg, required this.width, required this.height, this.ptWidth, this.ptHeight});
  final Uint8List jpg;
  final int width, height;
  final double? ptWidth, ptHeight;
  List<PixelBox> boxes = [];
}

/// A PDF that needs a password the student didn't give.
class MaskLockedPdf implements Exception {}

/// The pages of a photo or PDF, ready to mask, with the Aadhaar and VID
/// numbers already found. At most [maxPages] PDF pages are read (an
/// e-Aadhaar has one or two).
Future<List<MaskPage>> loadForMasking(Uint8List bytes,
    {required bool isPdf, Future<String?> Function()? askPassword, int maxPages = 4}) async {
  final pages = isPdf ? await _renderPdf(bytes, askPassword, maxPages) : [await _loadImage(bytes)];
  for (final pg in pages) {
    try {
      pg.boxes = aadhaarMaskBoxes(await OcrReader.readWords(pg.jpg));
    } catch (_) {
      pg.boxes = [];
    }
  }
  return pages;
}

Future<MaskPage> _loadImage(Uint8List bytes) async {
  final r = await Isolate.run(() {
    var im = img.decodeImage(bytes);
    if (im == null) throw const FormatException('Not an image');
    im = flattenOnWhite(img.bakeOrientation(im)).convert(numChannels: 3);
    if (im.width > 2400 || im.height > 2400) {
      im = im.width >= im.height ? img.copyResize(im, width: 2400) : img.copyResize(im, height: 2400);
    }
    return (jpg: img.encodeJpg(im, quality: 92), w: im.width, h: im.height);
  });
  return MaskPage(jpg: r.jpg, width: r.w, height: r.h);
}

Future<List<MaskPage>> _renderPdf(Uint8List bytes, Future<String?> Function()? askPassword, int maxPages) async {
  var asked = false;
  final rx.PdfDocument doc;
  try {
    doc = await rx.PdfDocument.openData(
      bytes,
      sourceName: 'mask-${DateTime.now().microsecondsSinceEpoch}',
      passwordProvider: askPassword == null
          ? null
          : () async {
              asked = true;
              return askPassword();
            },
    );
  } catch (e) {
    if (asked || e.toString().toLowerCase().contains('password')) throw MaskLockedPdf();
    rethrow;
  }
  try {
    const dpi = 220.0;
    final out = <MaskPage>[];
    for (final page in doc.pages.take(maxPages)) {
      final w = (page.width * dpi / 72).round(), h = (page.height * dpi / 72).round();
      final image = await page.render(
          width: w, height: h, fullWidth: w.toDouble(), fullHeight: h.toDouble(), backgroundColor: 0xFFFFFFFF);
      if (image == null) continue;
      final pixels = Uint8List.fromList(image.pixels);
      final iw = image.width, ih = image.height;
      image.dispose();
      final jpg = await _bgraToJpg(pixels, iw, ih);
      out.add(MaskPage(jpg: jpg, width: iw, height: ih, ptWidth: page.width, ptHeight: page.height));
    }
    return out;
  } finally {
    await doc.dispose();
  }
}

/// JPEG of a rendered page, encoded off the UI thread. Kept out of
/// [_renderPdf]: a closure there would carry its whole context (the
/// password callback, and through it the screen), which can't be sent to
/// another isolate.
Future<Uint8List> _bgraToJpg(Uint8List pixels, int w, int h) => Isolate.run(() => img.encodeJpg(
    img.Image.fromBytes(width: w, height: h, bytes: pixels.buffer, numChannels: 4, order: img.ChannelOrder.bgra)
        .convert(numChannels: 3),
    quality: 92));

/// The masked copy: a JPEG for a photo, a PDF (pages as pictures, without
/// a password) for a PDF.
Future<Uint8List> buildMasked(List<MaskPage> pages, {required bool asPdf}) async {
  final masked = <Uint8List>[];
  for (final pg in pages) {
    final jpg = pg.jpg, boxes = pg.boxes;
    masked.add(await Isolate.run(() {
      final im = img.decodeJpg(jpg)!;
      applyMasks(im, boxes);
      return img.encodeJpg(im, quality: 90);
    }));
  }
  if (!asPdf) return masked.first;
  final doc = pw.Document(compress: true);
  for (var i = 0; i < pages.length; i++) {
    final pg = pages[i];
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat(pg.ptWidth ?? pg.width * 72 / 220, pg.ptHeight ?? pg.height * 72 / 220),
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Image(pw.MemoryImage(masked[i]), fit: pw.BoxFit.fill),
    ));
  }
  return doc.save();
}
