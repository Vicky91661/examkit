import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../core/imaging/image_pipeline.dart';
import '../core/storage/app_files.dart';
import '../l10n/l10n.dart';
import '../l10n/labels.dart';

/// A file handed to a tool screen (picked, or shared in from another app).
typedef InputFile = ({String name, Uint8List bytes});

Future<InputFile?> pickPdf() async {
  final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['pdf']);
  if (f == null) return null;
  return (name: f.name, bytes: await f.xFile.readAsBytes());
}

/// Asks camera or gallery, returns the picked image bytes and extension.
Future<({Uint8List bytes, String ext})?> pickImage(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: Text(ctx.l10n.takePhoto),
          onTap: () => Navigator.pop(ctx, ImageSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: Text(ctx.l10n.chooseFromGallery),
          onTap: () => Navigator.pop(ctx, ImageSource.gallery),
        ),
      ]),
    ),
  );
  if (source == null) return null;
  final file = await ImagePicker().pickImage(source: source);
  if (file == null) return null;
  final ext = p.extension(file.name).toLowerCase();
  return (bytes: await file.readAsBytes(), ext: ext.isEmpty ? '.jpg' : ext);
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
  });

  final File file;
  final String title;
  final String? subtitle;
  final List<SpecCheck> checks;
  final Uint8List? preview;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final ok = checks.every((c) => c.ok);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.antiAlias,
              child: preview != null
                  ? Image.memory(preview!, fit: BoxFit.contain)
                  : Icon(file.path.endsWith('.pdf')
                      ? Icons.picture_as_pdf_outlined
                      : Icons.image_outlined),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  subtitle ??
                      '${p.basename(file.path)} · ${AppFiles.sizeLabel(file.lengthSync())}',
                  style: theme.textTheme.bodySmall,
                ),
                if (checks.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  for (final c in checks)
                    Row(children: [
                      Icon(c.ok ? Icons.check_circle : Icons.error,
                          size: 16,
                          color: c.ok ? Colors.green.shade700 : theme.colorScheme.error),
                      const SizedBox(width: 4),
                      Expanded(
                          child: Text('${l.checkLabel(c.kind)}: ${l.checkDetail(c)}',
                              style: theme.textTheme.bodySmall)),
                    ]),
                ],
              ]),
            ),
          ]),
          if (note != null) ...[
            const SizedBox(height: 8),
            Text(note!, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (checks.isNotEmpty && !ok)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(l.doesNotMeetSpec,
                    style: TextStyle(color: theme.colorScheme.error)),
              ),
            TextButton.icon(
              onPressed: () async {
                final saved = await AppFiles.saveToDevice(file);
                if (context.mounted && saved) showSnack(context, l.saved);
              },
              icon: const Icon(Icons.download_outlined),
              label: Text(l.save),
            ),
            FilledButton.tonalIcon(
              onPressed: () => AppFiles.share([file]),
              icon: const Icon(Icons.share_outlined),
              label: Text(l.share),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Full-width primary button that shows a spinner while [busy].
class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.label, required this.onPressed, this.busy = false, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.icon(
        onPressed: busy ? null : onPressed,
        icon: busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(icon ?? Icons.check),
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
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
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
