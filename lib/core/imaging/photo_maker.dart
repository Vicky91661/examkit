import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:google_mlkit_subject_segmentation/google_mlkit_subject_segmentation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'face_check.dart' show FaceBox;
import 'image_pipeline.dart';
import 'photo_edit.dart';

/// A photo loaded for editing: upright, at most [workSide] px (plenty for a
/// 300 dpi passport photo), plus a small copy for the live preview.
class LoadedPhoto {
  const LoadedPhoto({
    required this.jpg,
    required this.width,
    required this.height,
    required this.small,
    required this.smallWidth,
    required this.smallHeight,
  });
  final Uint8List jpg;
  final int width, height;

  /// RGB pixels of the preview copy (3 bytes per pixel).
  final Uint8List small;
  final int smallWidth, smallHeight;
}

const workSide = 1800;
const previewSide = 720;

/// Decodes, applies EXIF rotation, flattens transparency and shrinks.
Future<LoadedPhoto> loadPhoto(Uint8List bytes) => Isolate.run(() {
      var im = img.decodeImage(bytes);
      if (im == null) throw const FormatException('This file is not a supported image.');
      im = flattenOnWhite(img.bakeOrientation(im)).convert(numChannels: 3);
      im = _fit(im, workSide);
      final small = _fit(im, previewSide);
      return LoadedPhoto(
        jpg: img.encodeJpg(im, quality: 95),
        width: im.width,
        height: im.height,
        small: small.getBytes(order: img.ChannelOrder.rgb),
        smallWidth: small.width,
        smallHeight: small.height,
      );
    });

img.Image _fit(img.Image im, int side) {
  final longest = math.max(im.width, im.height);
  if (longest <= side) return im;
  return im.width >= im.height
      ? img.copyResize(im, width: side, interpolation: img.Interpolation.average)
      : img.copyResize(im, height: side, interpolation: img.Interpolation.average);
}

/// The person in the photo as an alpha mask (255 = person) at the photo's
/// full and preview sizes. ML Kit subject segmentation finds each subject
/// at full resolution on the phone; the one under the [face] is kept and
/// its edge refined. Null if no person was found.
///
/// The model comes through Google Play services, downloaded once on first
/// use, so this throws [SegmenterUnavailable] when that hasn't happened
/// (offline) or the device doesn't support it.
Future<({Uint8List full, Uint8List small})?> personMask(LoadedPhoto photo, {FaceBox? face}) async {
  final tmp = File(p.join((await getTemporaryDirectory()).path, 'seg_${DateTime.now().microsecondsSinceEpoch}.jpg'));
  await tmp.writeAsBytes(photo.jpg, flush: true);
  final segmenter = SubjectSegmenter(
    options: SubjectSegmenterOptions(
      enableForegroundBitmap: false,
      enableForegroundConfidenceMask: true,
      enableMultipleSubjects: SubjectResultOptions(enableConfidenceMask: true, enableSubjectBitmap: false),
    ),
  );
  try {
    final SubjectSegmentationResult res;
    try {
      res = await segmenter.processImage(InputImage.fromFilePath(tmp.path));
    } catch (e) {
      throw SegmenterUnavailable(e);
    }
    final subjects = <SubjectMask>[
      for (final s in res.subjects)
        if (s.confidenceMask != null && s.confidenceMask!.length == s.width * s.height)
          (x: s.startX, y: s.startY, w: s.width, h: s.height, conf: s.confidenceMask!),
    ];
    final fg = res.foregroundConfidenceMask;
    final (jpg, w, h, sw, sh) = (photo.jpg, photo.width, photo.height, photo.smallWidth, photo.smallHeight);
    return Isolate.run(() {
      final alpha = pickPerson(w, h, subjects, fg, face: face);
      if (alpha == null) return null;
      final im = img.decodeJpg(jpg)!;
      final gray = Uint8List(w * h);
      for (final px in im) {
        gray[px.y * w + px.x] = (0.299 * px.r + 0.587 * px.g + 0.114 * px.b).round().clamp(0, 255);
      }
      final full = refineMask(alpha, gray, w, h);
      // Nearly nothing marked as person: treat as not found.
      var on = 0;
      for (final a in full) {
        if (a > 127) on++;
      }
      if (on < full.length * 0.03) return null;
      return (full: full, small: resizeMask(full, w, h, sw, sh));
    });
  } finally {
    await segmenter.close();
    if (tmp.existsSync()) await tmp.delete();
  }
}

/// The background tool's model isn't on this phone yet (it downloads once
/// through Google Play services) or can't run here.
class SegmenterUnavailable implements Exception {
  const SegmenterUnavailable(this.cause);
  final Object cause;
  @override
  String toString() => 'SegmenterUnavailable: $cause';
}

/// The preview: the small copy edited (not cropped), as a JPEG.
Future<({Uint8List jpg, int width, int height})> renderPreview(
    LoadedPhoto photo, Uint8List? smallMask, PhotoEdit edit) {
  final (rgb, w, h) = (photo.small, photo.smallWidth, photo.smallHeight);
  return Isolate.run(() {
    final src = img.Image.fromBytes(width: w, height: h, bytes: rgb.buffer, numChannels: 3);
    final out = editedBase(src, smallMask, edit);
    return (jpg: img.encodeJpg(out, quality: 85), width: out.width, height: out.height);
  });
}

/// The finished photo as a JPEG (quality 95).
Future<Uint8List> renderFinal(LoadedPhoto photo, Uint8List? mask, PhotoEdit edit, {Uint8List? signature}) {
  final jpg = photo.jpg;
  return Isolate.run(() {
    final src = img.decodeJpg(jpg)!;
    final sig = signature == null ? null : img.decodeImage(signature);
    return img.encodeJpg(renderPhoto(src, mask, edit, signature: sig), quality: 95);
  });
}
