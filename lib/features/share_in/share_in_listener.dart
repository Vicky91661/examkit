import '../../core/storage/file_kind.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/services.dart';

import '../../core/imaging/readable_image.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../shared/widgets.dart';
import '../vault/data/vault_doc.dart';
import '../vault/data/vault_repository.dart';

enum SharedKind { pdf, image, other }

/// What a shared file is, from its type or else its name.
SharedKind sharedKind(String name, String? mime) {
  final m = (mime ?? '').toLowerCase(), n = name.toLowerCase();
  if (m == 'application/pdf' || n.endsWith('.pdf')) return SharedKind.pdf;
  if (m.startsWith('image/') || RegExp(r'\.(jpe?g|png|webp|heic|heif|gif|bmp)$').hasMatch(n)) return SharedKind.image;
  return SharedKind.other;
}

/// Receives photos and PDFs shared into the app (WhatsApp, Gallery, Files,
/// "Open with") and asks what to do with them. Android only for now; iOS
/// needs a Share Extension target.
class ShareInListener extends ConsumerStatefulWidget {
  const ShareInListener({super.key, required this.child});
  final Widget child;

  static final _launchedWithFiles = Completer<bool>();

  /// Whether this run of the app was started by a file shared in or opened
  /// with it. The start-up sign-in prompt stays away then, so the file's tool
  /// isn't hidden under it.
  static Future<bool> get launchedWithFiles async => Platform.isAndroid &&
      await _launchedWithFiles.future.timeout(const Duration(seconds: 5), onTimeout: () => false);

  @override
  ConsumerState<ShareInListener> createState() => _ShareInListenerState();
}

class _ShareInListenerState extends ConsumerState<ShareInListener> {
  /// Files shared in or opened with the app. Android copies each one into
  /// the cache first (see MainActivity), so here they are plain files.
  static const _channel = MethodChannel('examkit/share');

  @override
  void initState() {
    super.initState();
    if (!Platform.isAndroid) {
      _launch(false);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'shared') await _handle(call.arguments as List?);
    });
    _channel.invokeMethod<List>('ready').then((files) {
      _launch(files != null && files.isNotEmpty);
      return _handle(files);
    }, onError: (_) => _launch(false));
  }

  void _launch(bool withFiles) {
    if (!ShareInListener._launchedWithFiles.isCompleted) ShareInListener._launchedWithFiles.complete(withFiles);
  }

  @override
  void dispose() {
    if (Platform.isAndroid) _channel.setMethodCallHandler(null);
    super.dispose();
  }

  Future<void> _handle(List? raw) async {
    if (raw == null || raw.isEmpty || !mounted) return;
    final pdfs = <InputFile>[];
    final images = <Uint8List>[];
    var failed = 0;
    for (final item in raw.whereType<Map>()) {
      final path = item['path'] as String?;
      if (path == null) {
        failed++;
        continue;
      }
      try {
        final file = File(path);
        final bytes = await file.readAsBytes();
        final content = fileKindOf(bytes);
        final name = nameForContent((item['name'] as String?) ?? p.basename(path), content);
        // The content decides; the name and type the other app gave are a fallback.
        final kind = content == FileKind.pdf
            ? SharedKind.pdf
            : content.isImage
                ? SharedKind.image
                : sharedKind(name, item['mime'] as String?);
        if (kind == SharedKind.pdf) {
          pdfs.add((name: name, bytes: bytes));
        } else if (kind == SharedKind.image) {
          images.add((await asReadableImage(bytes)).bytes);
        }
      } catch (e, st) {
        debugPrint('Shared file unreadable: $e\n$st');
        failed++;
      }
    }
    if (!mounted) return;
    if (pdfs.isEmpty && images.isEmpty) {
      showSnack(context, failed > 0 ? context.l10n.sharedFileUnreadable : context.l10n.onlyPhotosAndPdfs);
      return;
    }
    await _askAction(pdfs, images);
  }

  Future<void> _askAction(List<InputFile> pdfs, List<Uint8List> images) async {
    final l = context.l10n;
    final actions = <(IconData, String, VoidCallback)>[
      if (images.isNotEmpty) ...[
        (Icons.picture_as_pdf_outlined, l.makePdfOfPhotos(images.length),
            () => context.go('/tools/images-to-pdf', extra: images)),
        if (images.length == 1) ...[
          (Icons.photo_size_select_large, l.toolResize, () => context.go('/tools/resize', extra: images.first)),
          (Icons.folder_outlined, l.saveToVault, () => _saveToVault(images.first)),
        ],
      ],
      if (pdfs.length == 1) ...[
        (Icons.compress, l.toolCompress, () => context.go('/tools/compress', extra: pdfs.first)),
        (Icons.draw_outlined, l.toolSignPdf, () => context.go('/tools/sign-pdf', extra: pdfs.first)),
        (Icons.auto_awesome_motion_outlined, l.removeOrReorderPages,
            () => context.go('/tools/organise', extra: pdfs.first)),
        (Icons.image_outlined, l.savePagesAsImages, () => context.go('/tools/pdf-to-images', extra: pdfs.first)),
        (Icons.merge_type, l.mergeWithOthers, () => context.go('/tools/merge', extra: pdfs)),
        (Icons.folder_outlined, l.saveToVault, () => _saveToVault(pdfs.first.bytes, pdf: true)),
      ],
      if (pdfs.length > 1)
        (Icons.merge_type, l.mergeNPdfs(pdfs.length), () => context.go('/tools/merge', extra: pdfs)),
    ];
    final chosen = await showModalBottomSheet<VoidCallback>(
      useRootNavigator: true,
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(l.whatToDo)),
          for (final a in actions)
            ListTile(leading: Icon(a.$1), title: Text(a.$2), onTap: () => Navigator.pop(ctx, a.$3)),
        ]),
      ),
    );
    if (chosen == null || !mounted) return;
    // Full-screen pages above the tabs (welcome, goals, the portal browser)
    // would cover the tool, and go_router can't pop back through them, so
    // close them first. The tools open with `go`, inside the Tools tab, so
    // the tab bar shows Tools and Back leads to the tools list.
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    chosen();
  }

  Future<void> _saveToVault(Uint8List bytes, {bool pdf = false}) async {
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
