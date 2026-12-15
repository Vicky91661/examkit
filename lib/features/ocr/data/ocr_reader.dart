import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart' as rx;

import '../../../core/imaging/aadhaar_mask.dart';
import 'ocr_parse.dart';

/// A PDF that needs a password the student didn't give.
class OcrLockedPdf implements Exception {}

/// On-device text recognition. Nothing is uploaded: ML Kit's model ships
/// with the app (Latin, plus Devanagari on Android).
class OcrReader {
  OcrReader._();

  /// Rows of text in an image file.
  static Future<List<String>> readImage(String path) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.devanagiri);
    try {
      final result = await recognizer.processImage(InputImage.fromFilePath(path));
      return rowsFromLines([
        for (final b in result.blocks)
          for (final l in b.lines)
            OcrLine(l.text, l.boundingBox.left, l.boundingBox.top, l.boundingBox.right, l.boundingBox.bottom),
      ]);
    } finally {
      await recognizer.close();
    }
  }

  static Future<List<String>> readImageBytes(Uint8List bytes) async {
    final f = await _temp('ocr_${DateTime.now().microsecondsSinceEpoch}.jpg');
    await f.writeAsBytes(bytes, flush: true);
    try {
      return await readImage(f.path);
    } finally {
      if (f.existsSync()) await f.delete();
    }
  }

  /// Rows from a PDF's first two pages: the text layer when the PDF has
  /// one (DigiLocker documents do), otherwise OCR of the rendered page.
  /// [askPassword] is called for a locked PDF (e-Aadhaar); returning null
  /// gives up with [OcrLockedPdf].
  static Future<List<String>> readPdf(Uint8List bytes, {Future<String?> Function()? askPassword}) async {
    var asked = false;
    final rx.PdfDocument doc;
    try {
      doc = await rx.PdfDocument.openData(
        bytes,
        sourceName: 'ocr-${DateTime.now().microsecondsSinceEpoch}',
        passwordProvider: askPassword == null
            ? null
            : () async {
                asked = true;
                return askPassword();
              },
      );
    } catch (e) {
      if (asked || e.toString().toLowerCase().contains('password')) throw OcrLockedPdf();
      rethrow;
    }
    try {
      final rows = <String>[];
      for (final page in doc.pages.take(2)) {
        final text = (await page.loadText())?.fullText ?? '';
        final lines = text.split(RegExp(r'\r?\n')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
        if (RegExp(r'[A-Za-zऀ-ॿ]').allMatches(text).length >= 60) {
          rows.addAll(lines);
          continue;
        }
        const dpi = 220.0;
        final w = (page.width * dpi / 72).round(), h = (page.height * dpi / 72).round();
        final image = await page.render(
            width: w, height: h, fullWidth: w.toDouble(), fullHeight: h.toDouble(), backgroundColor: 0xFFFFFFFF);
        if (image == null) continue;
        final pixels = Uint8List.fromList(image.pixels);
        final iw = image.width, ih = image.height;
        image.dispose();
        rows.addAll(await readImageBytes(await _bgraToJpg(pixels, iw, ih)));
      }
      return rows;
    } finally {
      await doc.dispose();
    }
  }

  /// JPEG of a rendered page, encoded off the UI thread. Kept out of
  /// [readPdf]: a closure there would carry readPdf's whole context
  /// (the password callback, and through it the screen), which can't be
  /// sent to another isolate, so every scanned PDF failed.
  static Future<Uint8List> _bgraToJpg(Uint8List pixels, int w, int h) => Isolate.run(() => img.encodeJpg(
      img.Image.fromBytes(width: w, height: h, bytes: pixels.buffer, numChannels: 4, order: img.ChannelOrder.bgra)
          .convert(numChannels: 3),
      quality: 90));

  /// Words with their boxes (image pixels), grouped by line, from JPEG or
  /// PNG [bytes]. Used to find numbers to hide.
  static Future<List<List<OcrWord>>> readWords(Uint8List bytes) async {
    final f = await _temp('words_${DateTime.now().microsecondsSinceEpoch}.jpg');
    await f.writeAsBytes(bytes, flush: true);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(InputImage.fromFilePath(f.path));
      return [
        for (final b in result.blocks)
          for (final l in b.lines)
            [
              for (final e in l.elements)
                (
                  text: e.text,
                  box: (
                    left: e.boundingBox.left,
                    top: e.boundingBox.top,
                    right: e.boundingBox.right,
                    bottom: e.boundingBox.bottom,
                  ),
                ),
            ],
      ];
    } finally {
      await recognizer.close();
      if (f.existsSync()) await f.delete();
    }
  }

  static Future<File> _temp(String name) async {
    final dir = Directory(p.join((await getTemporaryDirectory()).path, 'ocr'));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return File(p.join(dir.path, name));
  }
}
