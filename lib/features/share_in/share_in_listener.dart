import '../../core/storage/file_kind.dart';
import 'dart:async';

import 'file_actions.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/services.dart';

import '../../core/imaging/readable_image.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';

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
    String? imageName;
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
          imageName ??= name;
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
    await showFileActions(context, ref, pdfs: pdfs, images: images, imageName: imageName ?? 'photo.jpg');
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
