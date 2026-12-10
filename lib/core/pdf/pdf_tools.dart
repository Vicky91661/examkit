import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' as rx;

/// Page size choice for images → PDF.
enum PageSize {
  a4(PdfPageFormat.a4),
  letter(PdfPageFormat.letter),
  fit(null);

  const PageSize(this.format);
  final PdfPageFormat? format;
}

/// One page rendered to JPEG, with its original size in PDF points.
typedef PageJpeg = ({Uint8List jpg, int width, int height, double ptWidth, double ptHeight});

/// Compression presets: render resolution and JPEG quality.
enum CompressLevel {
  light(150, 80),
  medium(120, 65),
  strong(96, 50),
  extreme(72, 38);

  const CompressLevel(this.dpi, this.quality);
  final double dpi;
  final int quality;
}

class CompressResult {
  const CompressResult(this.bytes, this.level, this.reachedTarget);
  final Uint8List bytes;
  final CompressLevel level;
  final bool reachedTarget;
}

/// Offline PDF operations. Creation uses the `pdf` package; editing existing
/// PDFs (merge, remove, reorder, rotate) uses PDFium through `pdfrx`.
class PdfTools {
  /// One image per page. Images should already be shrunk with
  /// `prepareForPdf` so a 20-page scan stays small.
  static Future<Uint8List> imagesToPdf(
    List<({Uint8List bytes, int width, int height})> images, {
    PageSize size = PageSize.a4,
    double marginMm = 8,
  }) async {
    final doc = pw.Document();
    for (final im in images) {
      final format = size.format ??
          PdfPageFormat(im.width.toDouble(), im.height.toDouble());
      final landscape = size.format != null && im.width > im.height;
      doc.addPage(pw.Page(
        pageFormat: landscape ? format.landscape : format,
        margin: size.format == null
            ? pw.EdgeInsets.zero
            : pw.EdgeInsets.all(marginMm * PdfPageFormat.mm),
        build: (_) => pw.Center(
          child: pw.Image(pw.MemoryImage(im.bytes), fit: pw.BoxFit.contain),
        ),
      ));
    }
    return doc.save();
  }

  /// Front and back of an ID card on one A4 page at true size
  /// (ID-1 card: 85.6 × 54 mm), like a photocopy shop.
  static Future<Uint8List> idCardCopy(Uint8List front, Uint8List back) async {
    const w = 85.6 * PdfPageFormat.mm;
    const h = 54 * PdfPageFormat.mm;
    pw.Widget card(Uint8List b) => pw.Container(
          width: w,
          height: h,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
          ),
          child: pw.Image(pw.MemoryImage(b), fit: pw.BoxFit.cover),
        );
    final doc = pw.Document()
      ..addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20 * PdfPageFormat.mm),
        build: (_) => pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.start,
          children: [card(front), pw.SizedBox(height: 15 * PdfPageFormat.mm), card(back)],
        ),
      ));
    return doc.save();
  }

  static Future<int> pageCount(Uint8List pdf) async {
    final doc = await rx.PdfDocument.openData(pdf, sourceName: 'count-${pdf.hashCode}');
    try {
      return doc.pages.length;
    } finally {
      await doc.dispose();
    }
  }

  /// Joins PDFs in the given order.
  static Future<Uint8List> merge(List<Uint8List> pdfs) async {
    final sources = <rx.PdfDocument>[];
    final stamp = DateTime.now().microsecondsSinceEpoch;
    try {
      for (var i = 0; i < pdfs.length; i++) {
        sources.add(await rx.PdfDocument.openData(pdfs[i], sourceName: 'merge-$stamp-$i'));
      }
      final out = await rx.PdfDocument.createNew(sourceName: 'merged-$stamp');
      try {
        out.pages = [for (final d in sources) ...d.pages];
        return await out.encodePdf();
      } finally {
        await out.dispose();
      }
    } finally {
      for (final d in sources) {
        await d.dispose();
      }
    }
  }

  /// Rebuilds a PDF from [pages]: each entry is an original page index
  /// (0-based) and quarter turns clockwise to add. Pages left out are removed;
  /// the list order is the new page order.
  static Future<Uint8List> rearrange(
      Uint8List pdf, List<({int index, int quarterTurns})> pages) async {
    final doc = await rx.PdfDocument.openData(pdf,
        sourceName: 'edit-${DateTime.now().microsecondsSinceEpoch}');
    try {
      final src = doc.pages;
      doc.pages = [
        for (final e in pages)
          e.quarterTurns % 4 == 0
              ? src[e.index]
              : src[e.index].rotatedBy(rx.PdfPageRotation.values[e.quarterTurns % 4]),
      ];
      return await doc.encodePdf();
    } finally {
      await doc.dispose();
    }
  }

  /// Renders every page to JPEG at [dpi]. Pixels come from PDFium (BGRA) and
  /// are encoded on a background isolate.
  static Future<List<PageJpeg>> rasterize(Uint8List pdf,
      {double dpi = 150, int quality = 85, void Function(int done, int total)? onProgress}) async {
    final doc = await rx.PdfDocument.openData(pdf,
        sourceName: 'raster-${DateTime.now().microsecondsSinceEpoch}');
    try {
      final out = <PageJpeg>[];
      final pages = doc.pages;
      for (var i = 0; i < pages.length; i++) {
        final page = pages[i];
        final w = (page.width * dpi / 72).round();
        final h = (page.height * dpi / 72).round();
        final image = await page.render(
            width: w, height: h, fullWidth: w.toDouble(), fullHeight: h.toDouble(),
            backgroundColor: 0xFFFFFFFF);
        if (image == null) throw StateError('Page ${i + 1} could not be rendered');
        final pixels = Uint8List.fromList(image.pixels);
        final iw = image.width, ih = image.height;
        image.dispose();
        final jpg = await Isolate.run(() {
          final im = img.Image.fromBytes(
              width: iw, height: ih, bytes: pixels.buffer, numChannels: 4, order: img.ChannelOrder.bgra);
          return img.encodeJpg(im.convert(numChannels: 3), quality: quality);
        });
        out.add((jpg: jpg, width: iw, height: ih, ptWidth: page.width, ptHeight: page.height));
        onProgress?.call(i + 1, pages.length);
      }
      return out;
    } finally {
      await doc.dispose();
    }
  }

  /// Rebuilds the PDF from page images at [level]. Text stops being
  /// selectable, which is fine for scans, certificates and marksheets.
  static Future<Uint8List> compress(Uint8List pdf, CompressLevel level,
      {void Function(int done, int total)? onProgress}) async {
    final pages = await rasterize(pdf, dpi: level.dpi, quality: level.quality, onProgress: onProgress);
    final doc = pw.Document(compress: true);
    for (final pg in pages) {
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat(pg.ptWidth, pg.ptHeight),
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(pw.MemoryImage(pg.jpg), fit: pw.BoxFit.fill),
      ));
    }
    return doc.save();
  }

  /// Tries stronger levels until the file is at most [maxBytes]. Returns the
  /// smallest attempt if no level reaches it.
  static Future<CompressResult> compressToSize(Uint8List pdf, int maxBytes,
      {void Function(CompressLevel trying)? onStatus}) async {
    CompressResult? best;
    for (final level in CompressLevel.values) {
      onStatus?.call(level);
      final out = await compress(pdf, level);
      if (best == null || out.length < best.bytes.length) {
        best = CompressResult(out, level, out.length <= maxBytes);
      }
      if (out.length <= maxBytes) return best;
    }
    return best!;
  }
}
