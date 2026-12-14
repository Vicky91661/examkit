import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../shared/widgets.dart';
import '../vault/data/vault_doc.dart';
import '../vault/data/vault_repository.dart';

/// Receives photos and PDFs shared into the app (WhatsApp, Gallery, Files,
/// "Open with") and asks what to do with them. Android only for now; iOS
/// needs a Share Extension target.
class ShareInListener extends ConsumerStatefulWidget {
  const ShareInListener({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<ShareInListener> createState() => _ShareInListenerState();
}

class _ShareInListenerState extends ConsumerState<ShareInListener> {
  StreamSubscription<List<SharedMediaFile>>? _sub;

  @override
  void initState() {
    super.initState();
    if (!Platform.isAndroid) return;
    final intent = ReceiveSharingIntent.instance;
    _sub = intent.getMediaStream().listen(_handle, onError: (_) {});
    intent.getInitialMedia().then(_handle);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  bool _isPdf(SharedMediaFile f) =>
      f.mimeType == 'application/pdf' || f.path.toLowerCase().endsWith('.pdf');

  Future<void> _handle(List<SharedMediaFile> files) async {
    if (files.isEmpty || !mounted) return;
    unawaited(ReceiveSharingIntent.instance.reset());
    final pdfs = <InputFile>[];
    final images = <Uint8List>[];
    for (final f in files) {
      final file = File(f.path);
      if (!file.existsSync()) continue;
      if (_isPdf(f)) {
        pdfs.add((name: p.basename(f.path), bytes: await file.readAsBytes()));
      } else if (f.type == SharedMediaType.image) {
        images.add(await file.readAsBytes());
      }
    }
    if (!mounted) return;
    if (pdfs.isEmpty && images.isEmpty) {
      showSnack(context, context.l10n.onlyPhotosAndPdfs);
      return;
    }
    await _askAction(pdfs, images);
  }

  Future<void> _askAction(List<InputFile> pdfs, List<Uint8List> images) async {
    final l = context.l10n;
    final actions = <(IconData, String, VoidCallback)>[
      if (images.isNotEmpty) ...[
        (Icons.picture_as_pdf_outlined, l.makePdfOfPhotos(images.length),
            () => context.push('/tools/images-to-pdf', extra: images)),
        if (images.length == 1) ...[
          (Icons.photo_size_select_large, l.toolResize, () => context.push('/tools/resize', extra: images.first)),
          (Icons.folder_outlined, l.saveToVault, () => _saveToVault(images.first)),
        ],
      ],
      if (pdfs.length == 1) ...[
        (Icons.compress, l.toolCompress, () => context.push('/tools/compress', extra: pdfs.first)),
        (Icons.draw_outlined, l.toolSignPdf, () => context.push('/tools/sign-pdf', extra: pdfs.first)),
        (Icons.auto_awesome_motion_outlined, l.removeOrReorderPages,
            () => context.push('/tools/organise', extra: pdfs.first)),
        (Icons.image_outlined, l.savePagesAsImages, () => context.push('/tools/pdf-to-images', extra: pdfs.first)),
        (Icons.merge_type, l.mergeWithOthers, () => context.push('/tools/merge', extra: pdfs)),
        (Icons.folder_outlined, l.saveToVault, () => _saveToVault(pdfs.first.bytes, pdf: true)),
      ],
      if (pdfs.length > 1)
        (Icons.merge_type, l.mergeNPdfs(pdfs.length), () => context.push('/tools/merge', extra: pdfs)),
    ];
    final chosen = await showModalBottomSheet<VoidCallback>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(l.whatToDo)),
          for (final a in actions)
            ListTile(leading: Icon(a.$1), title: Text(a.$2), onTap: () => Navigator.pop(ctx, a.$3)),
        ]),
      ),
    );
    chosen?.call();
  }

  Future<void> _saveToVault(Uint8List bytes, {bool pdf = false}) async {
    // Exam upload sources must be images, so a PDF can only be a certificate.
    final types = DocType.values.where((t) => !pdf || !t.imageOnly);
    final type = await showModalBottomSheet<DocType>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: ListView(shrinkWrap: true, children: [
            ListTile(title: Text(pdf ? ctx.l10n.saveThisFileAs : ctx.l10n.saveThisPhotoAs)),
            for (final t in types)
              ListTile(title: Text(ctx.l10n.docLabel(t)), onTap: () => Navigator.pop(ctx, t)),
          ]),
        ),
      ),
    );
    if (type == null) return;
    await ref.read(vaultProvider.notifier).add(type, bytes, pdf ? '.pdf' : '.jpg');
    if (mounted) showSnack(context, context.l10n.savedToVault(context.l10n.docLabel(type)));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
