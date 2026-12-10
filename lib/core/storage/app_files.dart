import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// App-private folders. Everything stays on the device (see design doc:
/// offline-first, nothing uploaded unless the student shares it).
class AppFiles {
  static Future<Directory> dir(String name) async {
    final root = await getApplicationDocumentsDirectory();
    final d = Directory(p.join(root.path, name));
    if (!d.existsSync()) await d.create(recursive: true);
    return d;
  }

  /// Writes a generated file into `exports/[folder]/[fileName]`.
  static Future<File> saveExport(
      String folder, String fileName, Uint8List bytes) async {
    final d = await dir(p.join('exports', folder));
    final f = File(p.join(d.path, fileName));
    await f.writeAsBytes(bytes, flush: true);
    return f;
  }

  /// How long generated files stay in My Files.
  static const keepDays = Duration(days: 30);

  /// Generated kits and PDFs are plain files (they must be shareable), so
  /// they are deleted [keepDays] after creation unless saved elsewhere.
  static Future<void> cleanOldExports({Duration maxAge = keepDays}) async {
    final d = await dir('exports');
    final cutoff = DateTime.now().subtract(maxAge);
    await for (final e in d.list(recursive: true)) {
      if (e is File && e.statSync().modified.isBefore(cutoff)) {
        await e.delete();
      }
    }
  }

  static Future<void> deleteExports() async {
    final d = await dir('exports');
    await d.delete(recursive: true);
  }

  static Future<void> share(List<File> files, {String? text}) async {
    await SharePlus.instance.share(ShareParams(
      files: files.map((f) => XFile(f.path)).toList(),
      text: text,
    ));
  }

  /// Opens the system "Save as" dialog so the student can keep a copy in
  /// Downloads, Drive, etc. Returns false if they cancelled.
  static Future<bool> saveToDevice(File file) async {
    final uri = await FilePicker.saveFile(
      fileName: p.basename(file.path),
      bytes: await file.readAsBytes(),
      mimeType: file.path.endsWith('.pdf') ? 'application/pdf' : 'image/jpeg',
    );
    return uri != null;
  }

  static String sizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(2)} MB';
  }

  /// Safe file-name stem: letters, digits and underscores only.
  static String safeName(String s) =>
      s.trim().replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');
}
