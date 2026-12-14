import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../shared/widgets.dart';
import '../vault/data/vault_doc.dart';
import '../vault/data/vault_repository.dart';

/// Asks what to do with some photos or PDFs (compress, sign, resize, save to
/// the Vault and so on) and does it. Used for files shared into the app and
/// from the file viewer; [offerView] is false when already viewing, and
/// [offerVault] false for a file that is already in the Vault.
Future<void> showFileActions(
  BuildContext context,
  WidgetRef ref, {
  List<InputFile> pdfs = const [],
  List<Uint8List> images = const [],
  String imageName = 'photo.jpg',
  bool offerView = true,
  bool offerVault = true,
}) async {
  final l = context.l10n;
  // Captured now: opening a tool may close the page [context] belongs to.
  final router = GoRouter.of(context);
  // (icon, label, opens a page, action)
  final actions = <(IconData, String, bool, VoidCallback)>[
    if (offerView && images.length == 1 && pdfs.isEmpty)
      (Icons.visibility_outlined, l.viewPhoto, true, () => _view(router, imageName, images.first)),
    if (offerView && pdfs.length == 1 && images.isEmpty)
      (Icons.visibility_outlined, l.viewPdf, true, () => _view(router, pdfs.first.name, pdfs.first.bytes)),
    if (images.isNotEmpty) ...[
      (Icons.picture_as_pdf_outlined, l.makePdfOfPhotos(images.length), true,
          () => router.go('/tools/images-to-pdf', extra: images)),
      if (images.length == 1) ...[
        (Icons.photo_size_select_large, l.toolResize, true, () => router.go('/tools/resize', extra: images.first)),
        if (offerVault)
          (Icons.folder_outlined, l.saveToVault, false, () => _saveToVault(context, ref, images.first)),
      ],
    ],
    if (pdfs.length == 1) ...[
      (Icons.compress, l.toolCompress, true, () => router.go('/tools/compress', extra: pdfs.first)),
      (Icons.draw_outlined, l.toolSignPdf, true, () => router.go('/tools/sign-pdf', extra: pdfs.first)),
      (Icons.auto_awesome_motion_outlined, l.removeOrReorderPages, true,
          () => router.go('/tools/organise', extra: pdfs.first)),
      (Icons.image_outlined, l.savePagesAsImages, true, () => router.go('/tools/pdf-to-images', extra: pdfs.first)),
      (Icons.merge_type, l.mergeWithOthers, true, () => router.go('/tools/merge', extra: pdfs)),
      if (offerVault)
        (Icons.folder_outlined, l.saveToVault, false, () => _saveToVault(context, ref, pdfs.first.bytes, pdf: true)),
    ],
    if (pdfs.length > 1)
      (Icons.merge_type, l.mergeNPdfs(pdfs.length), true, () => router.go('/tools/merge', extra: pdfs)),
  ];
  final chosen = await showModalBottomSheet<(bool, VoidCallback)>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(l.whatToDo)),
          for (final a in actions)
            ListTile(leading: Icon(a.$1), title: Text(a.$2), onTap: () => Navigator.pop(ctx, (a.$3, a.$4))),
        ]),
      ),
    ),
  );
  if (chosen == null || !context.mounted) return;
  final (opensPage, run) = chosen;
  if (opensPage) {
    // Full-screen pages above the tabs (welcome, goals, the viewer) would
    // cover the tool, and go_router can't pop back through them, so close
    // them first. The tools open with `go`, inside the Tools tab, so the tab
    // bar shows Tools and Back leads to the tools list.
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
  }
  run();
}

/// Opens the file full screen. It gets its own copy, as the next file
/// shared in clears the folder Android copied this one into.
Future<void> _view(GoRouter router, String name, Uint8List bytes) async {
  final dir = Directory(p.join((await getTemporaryDirectory()).path, 'shared_view'));
  try {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  } catch (_) {}
  dir.createSync(recursive: true);
  final file = File(p.join(dir.path, p.basename(name)));
  await file.writeAsBytes(bytes, flush: true);
  unawaited(router.push('/view', extra: file.path));
}

Future<void> _saveToVault(BuildContext context, WidgetRef ref, Uint8List bytes, {bool pdf = false}) async {
  // Exam upload sources must be images, so a PDF can only be a certificate.
  final types = DocType.values.where((t) => !pdf || !t.imageOnly);
  final type = await showModalBottomSheet<DocType>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
        child: ListView(shrinkWrap: true, children: [
          ListTile(title: Text(pdf ? ctx.l10n.saveThisFileAs : ctx.l10n.saveThisPhotoAs)),
          for (final t in types) ListTile(title: Text(ctx.l10n.docLabel(t)), onTap: () => Navigator.pop(ctx, t)),
        ]),
      ),
    ),
  );
  if (type == null) return;
  await ref.read(vaultProvider.notifier).add(type, bytes, pdf ? '.pdf' : '.jpg');
  if (context.mounted) showSnack(context, context.l10n.savedToVault(context.l10n.docLabel(type)));
}
