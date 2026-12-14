import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart' as rx;

import '../imaging/image_pipeline.dart';

/// Where a signature goes on a page, as fractions of the page: [x], [y] is
/// the signature's top-left corner and [w] its width. The height follows
/// the signature's own shape.
typedef SignSpot = ({double x, double y, double w});

/// The signature image ready to stamp: on white, with paper-coloured
/// pixels turned pure white, so only the ink darkens the page.
img.Image prepareSignature(Uint8List bytes) {
  var sig = img.decodeImage(bytes);
  if (sig == null) throw const FormatException('Not an image');
  sig = flattenOnWhite(img.bakeOrientation(sig)).convert(numChannels: 3);
  for (final p in sig) {
    final lum = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
    if (lum > 190) {
      p
        ..r = 255
        ..g = 255
        ..b = 255;
    }
  }
  return sig;
}

/// The signature as a PNG with see-through paper, for an on-screen
/// preview that looks like the stamped result.
Uint8List inkPreview(Uint8List bytes) {
  final sig = prepareSignature(bytes);
  final out = img.Image(width: sig.width, height: sig.height, numChannels: 4);
  for (final p in sig) {
    final lum = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
    out.setPixelRgba(p.x, p.y, p.r, p.g, p.b, (255 - lum).round().clamp(0, 255));
  }
  return img.encodePng(out);
}

/// Draws [sig] on [page] at each spot. Darken blend: the page keeps its
/// own colour wherever the signature is white, so form lines and text
/// under the signature stay visible, like ink on paper.
void stampSignature(img.Image page, img.Image sig, List<SignSpot> spots) {
  for (final s in spots) {
    final w = math.max(1, (s.w * page.width).round());
    final h = math.max(1, (w * sig.height / sig.width).round());
    final scaled = img.copyResize(sig, width: w, height: h, interpolation: img.Interpolation.average);
    final x0 = (s.x * page.width).round(), y0 = (s.y * page.height).round();
    for (final p in scaled) {
      final x = x0 + p.x, y = y0 + p.y;
      if (x < 0 || y < 0 || x >= page.width || y >= page.height) continue;
      final q = page.getPixel(x, y);
      q
        ..r = math.min(q.r, p.r)
        ..g = math.min(q.g, p.g)
        ..b = math.min(q.b, p.b);
    }
  }
}

/// Signs a PDF on the phone. Each signed page is redrawn as a picture at
/// [dpi] with the signature on it; every other page is kept exactly as it
/// was (its text stays selectable).
Future<Uint8List> signPdf(Uint8List pdf, Uint8List signature, Map<int, List<SignSpot>> spots,
    {double dpi = 200}) async {
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final doc = await rx.PdfDocument.openData(pdf, sourceName: 'sign-$stamp');
  final made = <rx.PdfDocument>[];
  try {
    final pages = doc.pages;
    final replaced = <int, rx.PdfPage>{};
    for (final entry in spots.entries) {
      if (entry.value.isEmpty || entry.key < 0 || entry.key >= pages.length) continue;
      final page = pages[entry.key];
      final w = (page.width * dpi / 72).round(), h = (page.height * dpi / 72).round();
      final image = await page.render(
          width: w, height: h, fullWidth: w.toDouble(), fullHeight: h.toDouble(), backgroundColor: 0xFFFFFFFF);
      if (image == null) throw StateError('Page ${entry.key + 1} could not be rendered');
      final pixels = Uint8List.fromList(image.pixels);
      final iw = image.width, ih = image.height;
      image.dispose();
      final list = entry.value;
      final jpg = await Isolate.run(() {
        final im = img.Image.fromBytes(
                width: iw, height: ih, bytes: pixels.buffer, numChannels: 4, order: img.ChannelOrder.bgra)
            .convert(numChannels: 3);
        stampSignature(im, prepareSignature(signature), list);
        return img.encodeJpg(im, quality: 90);
      });
      final one = await rx.PdfDocument.createFromJpegData(jpg,
          width: page.width, height: page.height, sourceName: 'sign-$stamp-${entry.key}');
      made.add(one);
      replaced[entry.key] = one.pages.first;
    }
    doc.pages = [for (var i = 0; i < pages.length; i++) replaced[i] ?? pages[i]];
    return await doc.encodePdf();
  } finally {
    for (final d in made) {
      await d.dispose();
    }
    await doc.dispose();
  }
}
