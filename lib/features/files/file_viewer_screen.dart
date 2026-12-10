import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/storage/app_files.dart';
import '../../l10n/l10n.dart';

/// Full-screen preview of a generated image or PDF.
class FileViewerScreen extends StatelessWidget {
  const FileViewerScreen({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    final pdf = path.toLowerCase().endsWith('.pdf');
    return Scaffold(
      appBar: AppBar(
        title: Text(p.basename(path), maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: context.l10n.share,
            icon: const Icon(Icons.share_outlined),
            onPressed: () => AppFiles.share([file]),
          ),
        ],
      ),
      body: !file.existsSync()
          ? Center(child: Text(context.l10n.somethingWrong))
          : pdf
              ? PdfViewer.file(path)
              : InteractiveViewer(
                  maxScale: 6,
                  child: Center(child: Image.file(file)),
                ),
    );
  }
}
