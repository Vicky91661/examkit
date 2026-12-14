import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../pdf/pdf_tools.dart';
import 'image_pipeline.dart';

/// Formats the converter writes.
enum ImageFormat {
  jpg('jpg', lossy: true),
  png('png'),
  webp('webp', lossy: true),
  pdf('pdf'),
  bmp('bmp'),
  tiff('tiff');

  const ImageFormat(this.ext, {this.lossy = false});
  final String ext;

  /// Whether a quality setting applies.
  final bool lossy;

  /// Formats with no transparency get a white background.
  bool get keepsTransparency => this == png || this == webp || this == tiff;

  String get label => name.toUpperCase();
}

/// The format of [bytes] as a short name (JPG, PNG, WEBP, …), or null.
String? imageFormatName(Uint8List bytes) {
  final f = img.findFormatForData(bytes);
  return switch (f) {
    img.ImageFormat.jpg => 'JPG',
    img.ImageFormat.png => 'PNG',
    img.ImageFormat.webp => 'WEBP',
    img.ImageFormat.gif => 'GIF',
    img.ImageFormat.bmp => 'BMP',
    img.ImageFormat.tiff => 'TIFF',
    img.ImageFormat.invalid => null,
    _ => f.name.toUpperCase(),
  };
}

/// Converts a photo to [to]. EXIF rotation is applied; transparency turns
/// white for formats without it. [quality] (1–100) is used by JPG and WebP;
/// WebP at 100 is written lossless.
Future<Uint8List> convertImage(Uint8List source, ImageFormat to, {int quality = 90}) async {
  if (to == ImageFormat.pdf) {
    return PdfTools.imagesToPdf([await prepareForPdf(source, maxSide: 3000, quality: quality)]);
  }
  return Isolate.run(() => _convert(source, to, quality));
}

Uint8List _convert(Uint8List source, ImageFormat to, int quality) {
  var image = img.decodeImage(source);
  if (image == null) throw const FormatException('This file is not a supported image.');
  image = img.bakeOrientation(image);
  if (!to.keepsTransparency) image = flattenOnWhite(image);
  return switch (to) {
    ImageFormat.jpg => img.encodeJpg(image, quality: quality),
    ImageFormat.png => img.encodePng(image, level: 6),
    ImageFormat.webp => img.encodeWebP(image, lossless: quality >= 100, quality: quality, singleFrame: true),
    ImageFormat.bmp => img.encodeBmp(image),
    ImageFormat.tiff => img.encodeTiff(image, singleFrame: true),
    ImageFormat.pdf => throw StateError('PDF is built separately'),
  };
}
