import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Face position as fractions (0–1) of the upright image.
typedef FaceBox = ({double left, double top, double width, double height});

enum PhotoProblem { noFace, manyFaces, tooSmall, turned, tilted, eyesClosed, tooDark, tooBright, background }

class PhotoReport {
  const PhotoReport({this.face, this.problems = const []});
  final FaceBox? face;

  /// Problems to fix; empty means the photo looks fine.
  final List<PhotoProblem> problems;
  bool get ok => problems.isEmpty;
}

/// Runs ML Kit face detection on-device and checks the things that most often
/// get exam photos rejected. The image is written to a temporary file only
/// for the moment ML Kit reads it, then deleted.
Future<PhotoReport> checkPhoto(Uint8List source) async {
  final prepared = await Isolate.run(() => _prepare(source));
  final tmp = File(p.join((await getTemporaryDirectory()).path,
      'facecheck_${DateTime.now().microsecondsSinceEpoch}.jpg'));
  await tmp.writeAsBytes(prepared.jpg, flush: true);
  final detector = FaceDetector(
    options: FaceDetectorOptions(enableClassification: true, performanceMode: FaceDetectorMode.accurate),
  );
  try {
    final faces = await detector.processImage(InputImage.fromFilePath(tmp.path));
    final w = prepared.width.toDouble(), h = prepared.height.toDouble();
    if (faces.isEmpty) {
      return const PhotoReport(problems: [PhotoProblem.noFace]);
    }
    final problems = <PhotoProblem>[];
    if (faces.length > 1) problems.add(PhotoProblem.manyFaces);
    faces.sort((a, b) => (b.boundingBox.width * b.boundingBox.height)
        .compareTo(a.boundingBox.width * a.boundingBox.height));
    final f = faces.first;
    final r = f.boundingBox;
    final box = (
      left: (r.left / w).clamp(0.0, 1.0),
      top: (r.top / h).clamp(0.0, 1.0),
      width: (r.width / w).clamp(0.0, 1.0),
      height: (r.height / h).clamp(0.0, 1.0),
    );
    if (box.height < 0.2) problems.add(PhotoProblem.tooSmall);
    if ((f.headEulerAngleY ?? 0).abs() > 12) problems.add(PhotoProblem.turned);
    if ((f.headEulerAngleZ ?? 0).abs() > 10) problems.add(PhotoProblem.tilted);
    final eyes = [f.leftEyeOpenProbability, f.rightEyeOpenProbability].whereType<double>();
    if (eyes.isNotEmpty && eyes.any((e) => e < 0.35)) problems.add(PhotoProblem.eyesClosed);
    final light = await Isolate.run(() => _lightCheck(prepared.jpg, box));
    problems.addAll(light);
    return PhotoReport(face: box, problems: problems);
  } finally {
    await detector.close();
    if (tmp.existsSync()) await tmp.delete();
  }
}

/// Upright, at most 1280 px, re-encoded without EXIF so ML Kit coordinates
/// match the pipeline's orientation.
({Uint8List jpg, int width, int height}) _prepare(Uint8List source) {
  var image = img.decodeImage(source);
  if (image == null) throw const FormatException('Not an image');
  image = img.bakeOrientation(image);
  if (image.width > 1280 || image.height > 1280) {
    image = image.width >= image.height
        ? img.copyResize(image, width: 1280)
        : img.copyResize(image, height: 1280);
  }
  image.exif = img.ExifData();
  return (jpg: img.encodeJpg(image, quality: 90), width: image.width, height: image.height);
}

List<PhotoProblem> _lightCheck(Uint8List jpg, FaceBox face) {
  final image = img.decodeJpg(jpg)!;
  double mean(int x0, int y0, int x1, int y1) {
    var sum = 0.0, n = 0;
    for (var y = y0; y < y1; y += 2) {
      for (var x = x0; x < x1; x += 2) {
        sum += image.getPixel(x, y).luminance;
        n++;
      }
    }
    return n == 0 ? 255 : sum / n;
  }

  final w = image.width, h = image.height;
  final faceLum = mean((face.left * w).round(), (face.top * h).round(),
      ((face.left + face.width) * w).round(), ((face.top + face.height) * h).round());
  final bgLum = (mean(0, 0, (w * 0.15).round(), (h * 0.15).round()) +
          mean((w * 0.85).round(), 0, w, (h * 0.15).round())) /
      2;
  return [
    if (faceLum < 70) PhotoProblem.tooDark,
    if (faceLum > 235) PhotoProblem.tooBright,
    if (bgLum < 150) PhotoProblem.background,
  ];
}
