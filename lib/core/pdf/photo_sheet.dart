import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../imaging/face_check.dart' show FaceBox;
import '../imaging/image_pipeline.dart';

/// Printed photo sizes, in millimetres.
enum PhotoSize {
  passport(35, 45),
  stamp(25, 35),
  square2in(51, 51);

  const PhotoSize(this.widthMm, this.heightMm);
  final double widthMm;
  final double heightMm;
}

/// Paper the sheet is printed on, in millimetres (portrait). Home printers
/// need a margin on A4; photo-lab 4×6 prints are borderless.
enum SheetPaper {
  a4(210, 297, 6),
  photo4x6(102, 152, 3);

  const SheetPaper(this.widthMm, this.heightMm, this.marginMm);
  final double widthMm;
  final double heightMm;
  final double marginMm;
}

const _gapMm = 3.0;

/// How many photos fit, and whether the paper is turned to landscape for it.
({int cols, int rows, bool landscape}) sheetGrid(SheetPaper paper, PhotoSize size) {
  ({int cols, int rows}) fit(double w, double h) => (
        cols: ((w - 2 * paper.marginMm + _gapMm) / (size.widthMm + _gapMm)).floor(),
        rows: ((h - 2 * paper.marginMm + _gapMm) / (size.heightMm + _gapMm)).floor(),
      );
  final p = fit(paper.widthMm, paper.heightMm);
  final l = fit(paper.heightMm, paper.widthMm);
  return l.cols * l.rows > p.cols * p.rows
      ? (cols: l.cols, rows: l.rows, landscape: true)
      : (cols: p.cols, rows: p.rows, landscape: false);
}

/// Crops the photo to [size] around the face (if known) at 300 dpi, with an
/// optional name and date strip, as a JPEG.
Future<Uint8List> preparePrintPhoto(
  Uint8List source,
  PhotoSize size, {
  FaceBox? face,
  String? name,
  String? date,
}) {
  return Isolate.run(() {
    var image = img.decodeImage(source);
    if (image == null) throw const FormatException('Not an image');
    image = flattenOnWhite(img.bakeOrientation(image));
    final w = (size.widthMm / 25.4 * 300).round();
    final h = (size.heightMm / 25.4 * 300).round();
    final withStrip = (name?.isNotEmpty ?? false) || (date?.isNotEmpty ?? false);
    final stripH = withStrip ? (h * 0.16).round() : 0;
    final photoH = h - stripH;
    image = face != null ? cropAroundFace(image, w / photoH, face) : cropToAspect(image, w / photoH, biasTop: true);
    image = img.copyResize(image, width: w, height: photoH, interpolation: img.Interpolation.cubic);
    if (withStrip) image = addNameDateStrip(image, h, name ?? '', date ?? '');
    return img.encodeJpg(image, quality: 92);
  });
}

/// One page of identical photos with thin cut lines, at true printed size.
Future<Uint8List> photoSheetPdf(Uint8List photoJpg, PhotoSize size, SheetPaper paper) async {
  final grid = sheetGrid(paper, size);
  final mm = PdfPageFormat.mm;
  var format = PdfPageFormat(paper.widthMm * mm, paper.heightMm * mm, marginAll: paper.marginMm * mm);
  if (grid.landscape) format = format.landscape;
  final image = pw.MemoryImage(photoJpg);
  pw.Widget photo() => pw.Container(
        width: size.widthMm * mm,
        height: size.heightMm * mm,
        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400, width: 0.3)),
        child: pw.Image(image, fit: pw.BoxFit.fill),
      );
  final doc = pw.Document()
    ..addPage(pw.Page(
      pageFormat: format,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          for (var r = 0; r < grid.rows; r++) ...[
            if (r > 0) pw.SizedBox(height: _gapMm * mm),
            pw.Row(children: [
              for (var c = 0; c < grid.cols; c++) ...[
                if (c > 0) pw.SizedBox(width: _gapMm * mm),
                photo(),
              ],
            ]),
          ],
        ],
      ),
    ));
  return doc.save();
}
