import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/storage/app_files.dart';

/// The files of the newest kit made for [examId] (`exports/<examId>_<time>/`),
/// or none.
Future<List<File>> latestKitFiles(String examId) async {
  final exports = await AppFiles.dir('exports');
  final folders = exports
      .listSync()
      .whereType<Directory>()
      .where((d) => p.basename(d.path).startsWith('${examId}_'))
      .toList()
    ..sort((a, b) => p.basename(b.path).compareTo(p.basename(a.path)));
  return folders.isEmpty ? const [] : folders.first.listSync().whereType<File>().toList();
}
