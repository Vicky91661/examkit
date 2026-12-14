import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;

/// Photos the `image` package can't read (HEIC/HEIF from phones set to "high
/// efficiency", AVIF) are decoded by the phone's own decoder and turned into
/// a JPEG, so every tool can work on them. Readable photos come back as they
/// are. If the phone can't decode it either, the original bytes come back and
/// the tool reports "not an image" as before.
Future<({Uint8List bytes, bool converted})> asReadableImage(Uint8List bytes) async {
  if (img.findDecoderForData(bytes) != null) return (bytes: bytes, converted: false);
  try {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final w = image.width, h = image.height;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    codec.dispose();
    if (data == null) return (bytes: bytes, converted: false);
    final rgba = data.buffer.asUint8List();
    final jpg = await Isolate.run(() => _rgbaToJpg(rgba, w, h));
    return (bytes: jpg, converted: true);
  } catch (_) {
    return (bytes: bytes, converted: false);
  }
}

Uint8List _rgbaToJpg(Uint8List rgba, int w, int h) => img.encodeJpg(
      img.Image.fromBytes(width: w, height: h, bytes: rgba.buffer, numChannels: 4).convert(numChannels: 3),
      quality: 95,
    );
