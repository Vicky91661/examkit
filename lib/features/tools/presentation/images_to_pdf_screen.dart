import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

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

/// One page: the untouched photo, how it is edited, and the result.
class _Page {
  _Page(this.original, this.edit, this.out);
  final Uint8List original;
  PageEdit edit;
  PdfPage out;
}

/// Camera scans or gallery photos → one PDF, ready to share on WhatsApp.
class ImagesToPdfScreen extends StatefulWidget {
  const ImagesToPdfScreen({super.key, this.initial = const []});
  final List<Uint8List> initial;

  @override
  State<ImagesToPdfScreen> createState() => _ImagesToPdfScreenState();
}

class _ImagesToPdfScreenState extends State<ImagesToPdfScreen> {
  final _pages = <_Page>[];
  final _name = TextEditingController(text: _defaultName());
  PageSize _size = PageSize.a4;
  bool _busy = false;
  File? _out;

  static String _defaultName() => 'Scan_${DateFormat('yyyyMMdd_HHmm', 'en_US').format(DateTime.now())}';

  @override
  void initState() {
    super.initState();
    if (widget.initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _addPhotos(widget.initial));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() job) async {
    setState(() => _busy = true);
    try {
      await job();
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Android: ML Kit scanner (live edges, auto-capture, its own filters).
  /// Elsewhere, or if it can't run: a camera photo, then our editor.
  Future<void> _scan() async {
    List<Uint8List>? scans;
    try {
      scans = await scanDocuments();
    } on ScannerUnavailable {
      if (Platform.isAndroid && mounted) showSnack(context, context.l10n.scannerUnavailable);
      return _cameraThenEdit();
    }
    if (scans == null) return;
    final pages = scans;
    await _guard(() async {
      for (final b in pages) {
        final out = await applyPageEdit(b, PageEdit.none);
        setState(() => _pages.add(_Page(b, PageEdit.none, out)));
      }
    });
  }

  Future<void> _cameraThenEdit() async {
    final f = await ImagePicker().pickImage(source: ImageSource.camera);
    if (f == null || !mounted) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    final edit = await editPage(context, bytes, autoDetect: true);
    if (edit == null) return;
    await _guard(() async {
      final out = await applyPageEdit(bytes, edit);
      setState(() => _pages.add(_Page(bytes, edit, out)));
    });
  }

  Future<void> _choosePhotos() async {
    final l = context.l10n;
    final fromFiles = await showModalBottomSheet<bool>(
      useRootNavigator: true,
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l.chooseFromGallery),
            onTap: () => Navigator.pop(ctx, false),
          ),
          ListTile(
            leading: const Icon(Icons.folder_open_outlined),
            title: Text(l.imageChooseFile),
            onTap: () => Navigator.pop(ctx, true),
          ),
        ]),
      ),
    );
    if (fromFiles == null || !mounted) return;
    final List<Uint8List> raw;
    if (fromFiles) {
      final files = await pickFiles(context, imageExtensions, multiple: true);
      raw = [for (final f in files) (await asReadableImage(f.bytes)).bytes];
    } else {
      final files = await ImagePicker().pickMultiImage();
      raw = [for (final f in files) await f.readAsBytes()];
    }
    if (raw.isEmpty) return;
    await _addPhotos(raw);
  }

  /// Photos are cropped to the document automatically when its edges are
  /// clear; the student can adjust any page afterwards.
  Future<void> _addPhotos(List<Uint8List> raw) => _guard(() async {
        var found = 0;
        for (final b in raw) {
          final corners = await findCorners(b);
          if (corners != null) found++;
          final edit = PageEdit(corners: corners);
          final out = await applyPageEdit(b, edit);
          setState(() => _pages.add(_Page(b, edit, out)));
        }
        if (found > 0 && mounted) showSnack(context, context.l10n.edgesFoundAdjust);
      });

  Future<void> _edit(_Page page) async {
    final edit = await editPage(context, page.original, initial: page.edit);
    if (edit == null) return;
    await _guard(() async {
      final out = await applyPageEdit(page.original, edit);
      setState(() {
        page.edit = edit;
        page.out = out;
      });
    });
  }

  Future<void> _create() => _guard(() async {
        final bytes = await PdfTools.imagesToPdf([for (final p in _pages) p.out], size: _size);
        final safe = AppFiles.safeName(_name.text);
        final f = await AppFiles.saveExport('pdf', '${safe.isEmpty ? 'Scan' : safe}.pdf', bytes);
        setState(() => _out = f);
      });

  void _startOver() => setState(() {
        _pages.clear();
        _out = null;
        _name.text = _defaultName();
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final out = _out;
    final editing = out == null && _pages.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        // Square while the navy summary continues below it.
        shape: editing ? const RoundedRectangleBorder() : null,
        title: TitleWithSubtitle(l.toolImagesToPdf, l.toolImagesToPdfSub),
        bottom: _busy
            ? const PreferredSize(preferredSize: Size.fromHeight(3), child: LinearProgressIndicator(minHeight: 3))
            : null,
      ),
      body: out != null
          ? _result(out)
          : _pages.isEmpty
              ? _empty()
              : SeamlessTop(child: _editor()),
      bottomNavigationBar: out == null && _pages.isNotEmpty
          ? BottomBar(
              child: Padding(
                padding: EdgeInsets.zero,
                child: BusyButton(
                  label: '${l.createPdf} · ${l.pagesCount(_pages.length)}',
                  busy: _busy,
                  onPressed: _create,
                  icon: Icons.picture_as_pdf_outlined,
                ),
              ),
            )
          : null,
    );
  }

  Widget _empty() {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const TintTile(Icons.document_scanner_outlined, tint: Tint.amber, size: 88),
          const SizedBox(height: 16),
          Text(l.addPagesHint, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _busy ? null : _scan,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.document_scanner_outlined),
                  const SizedBox(width: 8),
                  Text(l.scanWithCamera, style: const TextStyle(fontSize: 16)),
                ]),
                const SizedBox(height: 2),
                Text(l.scanWithCameraHint, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _choosePhotos,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l.choosePhotos),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _editor() {
    final l = context.l10n;
    final theme = Theme.of(context);
    final total = _pages.fold<int>(0, (n, p) => n + p.out.bytes.length);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        HeaderBand(children: [
          HeaderSummary('${l.pagesCount(_pages.length)} · ${l.pageSizeLabel(_size)} · ${AppFiles.sizeLabel(total)}'),
        ]),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionHeader('${l.toolImagesToPdf} (${_pages.length})'),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(l.tapPageToEdit,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (a, b) => setState(() => _pages.insert(b, _pages.removeAt(a))),
          children: [
            for (final (i, p) in _pages.indexed)
              Card(
                key: ObjectKey(p),
                margin: const EdgeInsets.symmetric(vertical: 4),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _busy ? null : () => _edit(p),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(children: [
                      ReorderableDragStartListener(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(Icons.drag_indicator, color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                      Container(
                        width: 64,
                        height: 84,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: theme.colorScheme.outlineVariant),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.memory(p.out.bytes, fit: BoxFit.contain, cacheWidth: 180, gaplessPlayback: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.pageN(i + 1), style: theme.textTheme.titleSmall),
                          Text(AppFiles.sizeLabel(p.out.bytes.length), style: monoText(context)),
                          const SizedBox(height: 4),
                          Wrap(spacing: 6, runSpacing: 4, children: [
                            if (p.edit.corners != null) _tag(Icons.crop, l.cropTab),
                            if (p.edit.filter != PageFilter.original)
                              _tag(Icons.tune, l.pageFilterLabel(p.edit.filter)),
                          ]),
                        ]),
                      ),
                      IconButton(
                        tooltip: l.editPage,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: _busy ? null : () => _edit(p),
                      ),
                      IconButton(
                        tooltip: l.delete,
                        icon: const Icon(Icons.delete_outline),
                        color: theme.colorScheme.error,
                        onPressed: _busy ? null : () => setState(() => _pages.remove(p)),
                      ),
                    ]),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _scan,
              icon: const Icon(Icons.document_scanner_outlined),
              label: Text(l.scanWithCamera, overflow: TextOverflow.ellipsis),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _choosePhotos,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(l.choosePhotos, overflow: TextOverflow.ellipsis),
            ),
          ),
        ]),
        SectionHeader(l.pdfSettings),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(
                controller: _name,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.fileName, border: const OutlineInputBorder(), suffixText: '.pdf'),
              ),
              const SizedBox(height: 14),
              Text(l.pageSize, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final ps in PageSize.values)
                  ChoiceChip(
                    label: Text(l.pageSizeLabel(ps)),
                    selected: _size == ps,
                    onSelected: (_) => setState(() => _size = ps),
                  ),
              ]),
            ]),
          ),
        ),
          ]),
        ),
      ],
    );
  }

  Widget _tag(IconData icon, String text) => StatusChip(text, tint: Tint.blue);

  Widget _result(File out) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        Icon(Icons.check_circle, size: 56, color: AppColors.success),
        const SizedBox(height: 8),
        Text(l.pdfReady, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
        Text('${l.pagesCount(_pages.length)} · ${AppFiles.sizeLabel(out.lengthSync())}',
            style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Center(
          child: Container(
            constraints: const BoxConstraints(maxHeight: 260),
            decoration: BoxDecoration(
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Image.memory(_pages.first.out.bytes, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 16),
        OutputCard(file: out, title: l.pdfReady),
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
              onPressed: _startOver,
              icon: const Icon(Icons.add),
              label: Text(l.startNewPdf),
            ),
          ),
        ]),
      ],
    );
  }
}
