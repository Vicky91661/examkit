import 'dart:io';

import 'package:android_file_picker/android_file_picker.dart' show AndroidSAFOptions, FilePickerAndroidOptions;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../core/imaging/image_pipeline.dart';
import '../core/imaging/readable_image.dart';
import '../core/storage/app_files.dart';
import '../core/storage/file_kind.dart';
import '../l10n/l10n.dart';
import '../l10n/labels.dart';
import '../app/theme.dart';
import 'design.dart';

/// A file handed to a tool screen (picked, or shared in from another app).
typedef InputFile = ({String name, Uint8List bytes});

Future<InputFile?> pickPdf(BuildContext context) async =>
    (await pickFiles(context, const ['pdf'])).firstOrNull;

/// Extensions for photo-only pickers.
const imageExtensions = ['jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'];

/// Files picked with the system picker, read into memory. A file from
/// Google Drive or another cloud downloads first; a "Getting the file"
/// dialog with how much has arrived shows while it does. Only PDFs and/or
/// images are kept, per [extensions]; null keeps any file. Empty when
/// cancelled; on failure a message is shown and the list is empty.
Future<List<InputFile>> pickFiles(BuildContext context, List<String>? extensions, {bool multiple = false}) async {
  final nav = Navigator.of(context, rootNavigator: true);
  final l = context.l10n;
  var showing = false, chosen = false;
  final progress = ValueNotifier<CopyProgress>(_unknownProgress);
  void open() {
    if (showing || !context.mounted) return;
    showing = true;
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: ValueListenableBuilder<CopyProgress>(
            valueListenable: progress,
            builder: (ctx, v, _) {
              final share = v.share;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.fileDownloading),
                  const SizedBox(height: 16),
                  // Moving until bytes arrive (Google Drive downloads the
                  // whole file first), then how much has been read.
                  LinearProgressIndicator(value: share),
                  if (v.total > 0 || share != null) ...[
                    const SizedBox(height: 8),
                    Row(children: [
                      Text(v.total > 0 ? AppFiles.sizeLabel(v.total) : '',
                          style: Theme.of(ctx).textTheme.bodySmall),
                      const Spacer(),
                      if (share != null)
                        Text('${(share * 100).floor()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void close() {
    if (showing) {
      showing = false;
      nav.pop();
    }
  }

  try {
    // Any file can be chosen: Google Drive labels many PDFs and photos as a
    // generic binary type, which a type filter would grey out. What each
    // file is gets decided from its content below. On Android the picker
    // hands back the document's address uncopied and it is copied below,
    // so the download's progress can be shown.
    const androidOptions = FilePickerAndroidOptions(
        safOptions: AndroidSAFOptions(copyToCache: false, persistGrant: false));
    void onLoading(FilePickerStatus status) {
      if (status == FilePickerStatus.picking) {
        chosen = true;
        open();
      }
    }

    final files = multiple
        ? await FilePicker.pickFiles(
            androidOptions: Platform.isAndroid ? androidOptions : const AndroidOptions(),
            onFileLoading: onLoading)
        : [
            ?await FilePicker.pickFile(
                androidOptions: Platform.isAndroid ? androidOptions : const AndroidOptions(),
                onFileLoading: onLoading),
          ];
    final wantPdf = extensions == null || extensions.contains('pdf');
    final wantImage = extensions == null || extensions.any((e) => e != 'pdf');
    final out = <InputFile>[];
    var wrongKind = 0;
    for (final f in files) {
      final Uint8List bytes;
      if (f.path == null && f.uri.scheme == 'content') {
        open();
        progress.value = _unknownProgress;
        final copy = File(await _copyContent(f.uri.toString(), progress));
        try {
          bytes = await copy.readAsBytes();
        } finally {
          copy.parent.delete(recursive: true).ignore();
        }
      } else {
        bytes = await f.xFile.readAsBytes();
      }
      if (bytes.isEmpty) continue;
      final kind = fileKindOf(bytes);
      if (extensions == null) {
        out.add((name: kind == FileKind.unknown ? f.name : nameForContent(f.name, kind), bytes: bytes));
      } else if ((kind == FileKind.pdf && wantPdf) || (kind.isImage && wantImage)) {
        out.add((name: nameForContent(f.name, kind), bytes: bytes));
      } else {
        debugPrint('pickFiles: ${f.name} is $kind, wanted $extensions');
        wrongKind++;
      }
    }
    close();
    if (out.isEmpty && context.mounted) {
      if (wrongKind > 0) {
        showSnack(context, wantImage ? (wantPdf ? l.onlyPhotosAndPdfs : l.notAnImage) : l.notAPdf);
      } else if (chosen || files.isNotEmpty) {
        showSnack(context, l.sharedFileUnreadable);
      }
    }
    return out;
  } catch (e, st) {
    debugPrint('pickFiles failed: $e\n$st');
    close();
    if (context.mounted) showSnack(context, l.sharedFileUnreadable);
    return const [];
  } finally {
    // After the dialog's closing animation, which still listens to it.
    Future.delayed(const Duration(seconds: 1), progress.dispose);
  }
}

/// How much of a picked file has been read: [done] is -1 before the first
/// byte, [total] -1 when the source doesn't give the size.
typedef CopyProgress = ({int done, int total});

const CopyProgress _unknownProgress = (done: -1, total: -1);

extension on CopyProgress {
  /// 0–1 once bytes are arriving and the size is known, else null.
  double? get share => done >= 0 && total > 0 ? (done / total).clamp(0.0, 1.0) : null;
}

const _content = MethodChannel('examkit/content');
final _copyProgress = <int, ValueNotifier<CopyProgress>>{};
var _copyId = 0;
var _contentListening = false;

/// Copies a picked `content://` document (Google Drive, another cloud)
/// into the cache on Android, reporting how far it has got in [progress].
/// Returns the copy's path.
Future<String> _copyContent(String uri, ValueNotifier<CopyProgress> progress) async {
  if (!_contentListening) {
    _contentListening = true;
    _content.setMethodCallHandler((call) async {
      if (call.method != 'progress') return;
      final a = call.arguments as Map<Object?, Object?>;
      final done = (a['done']! as num).toInt(), total = (a['total']! as num).toInt();
      _copyProgress[a['id']]?.value = (done: done, total: total);
    });
  }
  final id = ++_copyId;
  _copyProgress[id] = progress;
  try {
    return (await _content.invokeMethod<String>('copy', {'uri': uri, 'id': id}))!;
  } finally {
    _copyProgress.remove(id);
  }
}

enum _ImageFrom { camera, gallery, file }

/// Asks camera, gallery or a file (Google Drive or the phone's storage),
/// returns the picked image bytes and extension.
Future<({Uint8List bytes, String ext})?> pickImage(BuildContext context) async {
  final source = await showModalBottomSheet<_ImageFrom>(
    useRootNavigator: true,
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(ctx.l10n.takePhoto),
          onTap: () => Navigator.pop(ctx, _ImageFrom.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: Text(ctx.l10n.chooseFromGallery),
          onTap: () => Navigator.pop(ctx, _ImageFrom.gallery),
        ),
        ListTile(
          leading: const Icon(Icons.folder_open_outlined),
          title: Text(ctx.l10n.imageChooseFile),
          onTap: () => Navigator.pop(ctx, _ImageFrom.file),
        ),
      ]),
    ),
  );
  final String name;
  final Uint8List raw;
  switch (source) {
    case null:
      return null;
    case _ImageFrom.file:
      if (!context.mounted) return null;
      final f = (await pickFiles(context, imageExtensions)).firstOrNull;
      if (f == null) return null;
      (name, raw) = (f.name, f.bytes);
    case _ImageFrom.camera || _ImageFrom.gallery:
      final file = await ImagePicker()
          .pickImage(source: source == _ImageFrom.camera ? ImageSource.camera : ImageSource.gallery);
      if (file == null) return null;
      (name, raw) = (file.name, await file.readAsBytes());
  }
  final picked = await asReadableImage(raw);
  final ext = p.extension(name).toLowerCase();
  return (bytes: picked.bytes, ext: picked.converted || ext.isEmpty ? '.jpg' : ext);
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// A generated file with preview, rule checks and Share / Save buttons.
class OutputCard extends StatelessWidget {
  const OutputCard({
    super.key,
    required this.file,
    required this.title,
    this.subtitle,
    this.checks = const [],
    this.preview,
    this.note,
    this.warn = false,
  });

  final File file;
  final String title;
  final String? subtitle;
  final List<SpecCheck> checks;
  final Uint8List? preview;
  final String? note;

  /// The file was made but missed what was asked (e.g. a size target):
  /// amber edge, no "Ready" pill, and the [note] says why.
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final ok = checks.every((c) => c.ok);
    final edge = !ok ? theme.colorScheme.error : (warn ? AppColors.amber : AppColors.success);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: edge.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              clipBehavior: Clip.antiAlias,
              child: preview != null
                  ? Image.memory(preview!, fit: BoxFit.contain)
                  : Icon(
                      file.path.endsWith('.pdf') ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                  const SizedBox(width: 6),
                  if (ok && warn)
                    const Icon(Icons.info_outline, size: 20, color: AppColors.amber)
                  else
                    _StatusPill(
                    ok ? l.statReady : l.doesNotMeetSpec,
                    color: ok ? AppColors.success : theme.colorScheme.error,
                  ),
                ]),
                const SizedBox(height: 2),
                Text(
                  subtitle ?? '${p.basename(file.path)} · ${AppFiles.sizeLabel(file.lengthSync())}',
                  style: monoText(context),
                ),
                if (checks.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  for (final c in checks)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Icon(c.ok ? Icons.check_circle : Icons.error,
                            size: 16, color: c.ok ? AppColors.success : theme.colorScheme.error),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('${l.checkLabel(c.kind)}: ${l.checkDetail(c)}', style: theme.textTheme.bodySmall),
                        ),
                      ]),
                    ),
                ],
              ]),
            ),
          ]),
          if (note != null) ...[
            const SizedBox(height: 10),
            if (warn)
              NoteBox(icon: Icons.info_outline, text: note!)
            else
              Text(note!, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 12),
          Row(children: [
            OutlinedButton.icon(
              onPressed: () async {
                final saved = await AppFiles.saveToDevice(file);
                if (context.mounted && saved) showSnack(context, l.saved);
              },
              icon: const Icon(Icons.download_outlined, size: 18),
              label: Text(l.save),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => AppFiles.share([file]),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: Text(l.share),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// A small coloured pill (kept here so widgets.dart has no design.dart import).
class _StatusPill extends StatelessWidget {
  const _StatusPill(this.label, {required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
        child: Text(label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
      );
}

/// Full-width primary button that shows a spinner while [busy].
class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.label, required this.onPressed, this.busy = false, this.icon, this.leading});
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;

  /// Shown instead of [icon], e.g. a brand logo.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.icon(
        onPressed: busy ? null : onPressed,
        icon: busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : leading ?? Icon(icon ?? Icons.check),
        label: Text(label),
      ),
    );
  }
}

class EmptyHint extends StatelessWidget {
  const EmptyHint({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          IconBadge(icon, size: 72, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        ]),
      );
}

/// A dialog asking for one line (or more) of text. Returns null when
/// cancelled. The text controller lives with the dialog, so it is still
/// there while the dialog animates closed.
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String okLabel,
  String initial = '',
  String? help,
  String? label,
  String? hint,
  bool obscure = false,
  bool multiline = false,
  TextInputType? keyboard,
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _TextPrompt(
        title: title,
        okLabel: okLabel,
        initial: initial,
        help: help,
        label: label,
        hint: hint,
        obscure: obscure,
        multiline: multiline,
        keyboard: keyboard,
      ),
    );

class _TextPrompt extends StatefulWidget {
  const _TextPrompt({
    required this.title,
    required this.okLabel,
    required this.initial,
    this.help,
    this.label,
    this.hint,
    this.obscure = false,
    this.multiline = false,
    this.keyboard,
  });
  final String title;
  final String okLabel;
  final String initial;
  final String? help;
  final String? label;
  final String? hint;
  final bool obscure;
  final bool multiline;
  final TextInputType? keyboard;

  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  late final _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (widget.help != null) ...[
            Text(widget.help!, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _ctrl,
            autofocus: true,
            obscureText: widget.obscure,
            keyboardType: widget.keyboard,
            maxLines: widget.multiline ? null : 1,
            decoration: InputDecoration(labelText: widget.label, hintText: widget.hint, border: const OutlineInputBorder()),
            onSubmitted: widget.multiline ? null : (v) => Navigator.pop(context, v),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, _ctrl.text), child: Text(widget.okLabel)),
        ],
      );
}

/// A heading that starts a group of cards, with an optional action on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction, this.padding, this.trailing});
  final String title;
  final String? action;

  /// Shown on the right when there is no [action]: a note or a badge.
  final Widget? trailing;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(color: AppColors.amber, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
        // Flexible, so a long note can never squeeze the title away; its
        // share of the row is filled, so the note sits at the right edge.
        if (action == null && trailing != null)
          Flexible(child: Align(alignment: AlignmentDirectional.centerEnd, child: trailing!)),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            child: Text(action!),
          ),
      ]),
    );
  }
}

/// The app's logo in a small rounded badge.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image.asset('assets/brand/logo.png', width: size, height: size, filterQuality: FilterQuality.medium),
      );
}

/// Logo and name, for the title of the home screen's header.
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        const BrandLogo(),
        const SizedBox(width: 10),
        Text('ExamKit', style: Theme.of(context).appBarTheme.titleTextStyle),
      ]);
}

/// A rounded, tinted square holding an icon: the leading mark of a card.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.color, this.background, this.size = 44});
  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final fg = color ?? (dark ? theme.colorScheme.primary : AppColors.navy);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? fg.withValues(alpha: dark ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: fg, size: size * 0.52),
    );
  }
}

/// For screens whose content starts with a band in the app bar's colour:
/// paints that colour behind the top edge so no hairline shows where the
/// list meets the app bar on screens with fractional pixel ratios.
class SeamlessTop extends StatelessWidget {
  const SeamlessTop({super.key, required this.child, this.enabled = true});
  final Widget child;

  /// Off while the app bar keeps its curved bottom (nothing continues below).
  final bool enabled;

  @override
  Widget build(BuildContext context) => !enabled ? child : Stack(children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 3,
          child: ColoredBox(color: Theme.of(context).appBarTheme.backgroundColor ?? Colors.transparent),
        ),
        Positioned.fill(child: child),
      ]);
}
