import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/imaging/document_scan.dart';
import '../../../core/imaging/readable_image.dart';
import '../../../core/pdf/pdf_tools.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/page_editor.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../../app/theme.dart';

class _Side {
  _Side(this.original, this.edit, this.out);
  final Uint8List original;
  final PageEdit edit;
  final Uint8List out;
}

enum _Source { scan, camera, gallery, file }

/// Front and back of Aadhaar / PAN / college ID on one A4 page at true size.
class IdCopyScreen extends StatefulWidget {
  const IdCopyScreen({super.key});

  @override
  State<IdCopyScreen> createState() => _IdCopyScreenState();
}

class _IdCopyScreenState extends State<IdCopyScreen> {
  _Side? _front, _back;
  bool _busy = false;
  File? _out;

  Future<void> _add(bool front) async {
    final l = context.l10n;
    final source = await showModalBottomSheet<_Source>(
      useRootNavigator: true,
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (Platform.isAndroid)
            ListTile(
              leading: const Icon(Icons.document_scanner_outlined),
              title: Text(l.scanWithCamera),
              subtitle: Text(l.scanWithCameraHint),
              onTap: () => Navigator.pop(ctx, _Source.scan),
            ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l.takePhoto),
            onTap: () => Navigator.pop(ctx, _Source.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l.chooseFromGallery),
            onTap: () => Navigator.pop(ctx, _Source.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.folder_open_outlined),
            title: Text(l.imageChooseFile),
            onTap: () => Navigator.pop(ctx, _Source.file),
          ),
        ]),
      ),
    );
    if (source == null) return;

    Uint8List? bytes;
    var scanned = false;
    if (source == _Source.scan) {
      try {
        bytes = (await scanDocuments(pageLimit: 1))?.first;
        scanned = bytes != null;
      } on ScannerUnavailable {
        if (mounted) showSnack(context, l.scannerUnavailable);
        return;
      }
    } else if (source == _Source.file) {
      if (!mounted) return;
      final f = (await pickFiles(context, imageExtensions)).firstOrNull;
      bytes = f == null ? null : (await asReadableImage(f.bytes)).bytes;
    } else {
      final f = await ImagePicker()
          .pickImage(source: source == _Source.camera ? ImageSource.camera : ImageSource.gallery);
      bytes = await f?.readAsBytes();
    }
    if (bytes == null || !mounted) return;

    // The scanner has already cropped; a plain photo opens the editor with
    // the card's edges found automatically.
    final edit = scanned ? PageEdit.none : await editPage(context, bytes, autoDetect: true);
    if (edit == null) return;
    await _apply(front, bytes, edit);
  }

  Future<void> _edit(bool front) async {
    final side = front ? _front! : _back!;
    final edit = await editPage(context, side.original, initial: side.edit);
    if (edit != null) await _apply(front, side.original, edit);
  }

  Future<void> _apply(bool front, Uint8List original, PageEdit edit) async {
    setState(() => _busy = true);
    try {
      final out = await applyPageEdit(original, edit, maxSide: 1400, quality: 88);
      setState(() {
        final side = _Side(original, edit, out.bytes);
        if (front) {
          _front = side;
        } else {
          _back = side;
        }
        _out = null;
      });
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    try {
      final bytes = await PdfTools.idCardCopy(_front!.out, _back!.out);
      final f = await AppFiles.saveExport('pdf', 'ID_copy_${DateTime.now().millisecondsSinceEpoch}.pdf', bytes);
      setState(() => _out = f);
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _sideCard(String label, _Side? side, bool front) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _busy ? null : () => side == null ? _add(front) : _edit(front),
        child: AspectRatio(
          aspectRatio: 85.6 / 54,
          child: side == null
              ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  TintTile(Icons.add_a_photo_outlined, tint: front ? Tint.blue : Tint.violet, size: 56),
                  const SizedBox(height: 10),
                  Text(label, textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
                ])
              : Stack(fit: StackFit.expand, children: [
                  Image.memory(side.out, fit: BoxFit.cover, gaplessPlayback: true),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: Row(children: [
                      _overlayButton(Icons.crop_rotate, l.editPage, () => _edit(front)),
                      const SizedBox(width: 6),
                      _overlayButton(Icons.swap_horiz, l.replace, () => _add(front)),
                    ]),
                  ),
                ]),
        ),
      ),
    );
  }

  Widget _overlayButton(IconData icon, String tooltip, VoidCallback onTap) => Material(
        color: Colors.black54,
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: tooltip,
          visualDensity: VisualDensity.compact,
          icon: Icon(icon, color: Colors.white, size: 20),
          onPressed: _busy ? null : onTap,
        ),
      );

  /// The A4 page to scale, laid out like [PdfTools.idCardCopy]: 20 mm
  /// margin, cards centred, 15 mm apart.
  Widget _a4Preview() {
    final theme = Theme.of(context);
    final l = context.l10n;
    Widget slot(_Side? side, double k) => Container(
          width: 85.6 * k,
          height: 54 * k,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF1F6),
            border: Border.all(color: theme.colorScheme.outlineVariant, width: 0.5),
          ),
          child: side == null ? null : Image.memory(side.out, fit: BoxFit.cover, cacheWidth: 300, gaplessPlayback: true),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.sheetPreview, style: theme.textTheme.titleMedium),
                Text('A4 · 85.6×54 mm', style: monoText(context)),
              ]),
            ),
            if (_front != null && _back != null) StatusChip(l.statReady),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Center(
              child: SizedBox(
                width: 180,
                child: AspectRatio(
                  aspectRatio: 210 / 297,
                  child: LayoutBuilder(builder: (context, box) {
                    final k = box.maxWidth / 210;
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(top: 20 * k),
                        child: Column(children: [slot(_front, k), SizedBox(height: 15 * k), slot(_back, k)]),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final out = _out;
    return Scaffold(
      appBar: AppBar(
        title: TitleWithSubtitle(l.toolIdCopy, l.toolIdCopySub),
        bottom: _busy
            ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator(minHeight: 3))
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (out == null) ...[
            Text(l.idCopyIntro,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
            const SizedBox(height: 16),
            _sideCard(l.tapToAddFront, _front, true),
            const SizedBox(height: 12),
            _sideCard(l.tapToAddBack, _back, false),
            const SizedBox(height: 16),
            _a4Preview(),
          ] else ...[
            Icon(Icons.check_circle, size: 56, color: AppColors.success),
            const SizedBox(height: 8),
            OutputCard(file: out, title: l.idCopyReady),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _out = null),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l.editPages),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => setState(() {
                    _front = _back = null;
                    _out = null;
                  }),
                  icon: const Icon(Icons.add),
                  label: Text(l.makeAnotherCopy),
                ),
              ),
            ]),
          ],
        ],
      ),
      bottomNavigationBar: out == null
          ? BottomBar(
              child: Padding(
                padding: EdgeInsets.zero,
                child: BusyButton(
                  label: l.createA4Copy,
                  busy: _busy,
                  onPressed: _front != null && _back != null ? _create : null,
                  icon: Icons.picture_as_pdf_outlined,
                ),
              ),
            )
          : null,
    );
  }
}
