import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/imaging/readable_image.dart';
import '../../core/storage/app_files.dart';
import '../../core/storage/file_kind.dart';
import '../../l10n/l10n.dart';
import '../../shared/design.dart';
import '../../shared/widgets.dart';
import '../share_in/file_actions.dart';
import '../vault/data/vault_repository.dart';

/// Full-screen preview of an image or PDF, with the tools that can take it
/// (compress, sign, edit pages, resize…) one tap away.
class FileViewerScreen extends ConsumerWidget {
  const FileViewerScreen({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = File(path);
    final exists = file.existsSync();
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
      body: !exists
          ? Center(child: Text(context.l10n.somethingWrong))
          : pdf
              ? PdfViewer.file(path)
              : InteractiveViewer(
                  maxScale: 6,
                  child: Center(child: Image.file(file)),
                ),
      bottomNavigationBar: !exists
          ? null
          : BottomBar(
              child: FilledButton.icon(
                icon: const Icon(Icons.auto_fix_high_outlined),
                label: Text(context.l10n.fileUseActions),
                onPressed: () => _actions(context, ref, file),
              ),
            ),
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref, File file) async {
    try {
      final bytes = await file.readAsBytes();
      final kind = fileKindOf(bytes);
      final name = p.basename(file.path);
      final offerVault = !VaultRepository.isTempFile(file.path);
      if (!context.mounted) return;
      if (kind == FileKind.pdf) {
        await showFileActions(context, ref, pdfs: [(name: name, bytes: bytes)], offerView: false, offerVault: offerVault);
      } else if (kind.isImage) {
        final image = (await asReadableImage(bytes)).bytes;
        if (!context.mounted) return;
        await showFileActions(context, ref, images: [image], imageName: name, offerView: false, offerVault: offerVault);
      } else {
        showSnack(context, context.l10n.onlyPhotosAndPdfs);
      }
    } catch (e) {
      debugPrint('Viewer file unreadable: $e');
      if (context.mounted) showSnack(context, context.l10n.somethingWrong);
    }
  }
}
