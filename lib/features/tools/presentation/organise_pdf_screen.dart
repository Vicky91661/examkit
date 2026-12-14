import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../../app/theme.dart';
import '../../../core/pdf/pdf_tools.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';

class _PageEntry {
  _PageEntry(this.index);
  final int index;
  int quarterTurns = 0;
}

/// Remove, reorder and rotate pages of one PDF.
class OrganisePdfScreen extends StatefulWidget {
  const OrganisePdfScreen({super.key, this.initial});
  final InputFile? initial;

  @override
  State<OrganisePdfScreen> createState() => _OrganisePdfScreenState();
}

class _OrganisePdfScreenState extends State<OrganisePdfScreen> {
  PdfDocument? _doc;
  Uint8List? _bytes;
  String _name = '';
  List<_PageEntry> _pages = [];
  bool _busy = false;
  File? _out;

  @override
  void dispose() {
    _doc?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFile(widget.initial!));
    }
  }

  Future<void> _open() async {
    final f = await pickPdf(context);
    if (f != null) await _openFile(f);
  }

  Future<void> _openFile(InputFile f) async {
    setState(() => _busy = true);
    try {
      final bytes = f.bytes;
      final doc = await PdfDocument.openData(bytes,
          sourceName: 'organise-${DateTime.now().microsecondsSinceEpoch}');
      await _doc?.dispose();
      setState(() {
        _doc = doc;
        _bytes = bytes;
        _name = p.basenameWithoutExtension(f.name);
        _pages = [for (var i = 0; i < doc.pages.length; i++) _PageEntry(i)];
        _out = null;
      });
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.couldNotOpenPdf);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final out = await PdfTools.rearrange(_bytes!, [
        for (final e in _pages) (index: e.index, quarterTurns: e.quarterTurns),
      ]);
      final f = await AppFiles.saveExport(
          'pdf', '${AppFiles.safeName(_name)}_edited.pdf', out);
      setState(() => _out = f);
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final doc = _doc;
    final removed = doc == null ? 0 : doc.pages.length - _pages.length;
    final l = context.l10n;
    final theme = Theme.of(context);
    final hasDoc = doc != null;
    return Scaffold(
      appBar: AppBar(
        // Square while the navy summary continues below it.
        shape: hasDoc ? const RoundedRectangleBorder() : null,
        title: TitleWithSubtitle(l.toolOrganise, l.toolOrganiseSub),
        actions: [
          HeaderPillButton(icon: Icons.upload_file_outlined, label: l.openAPdf, amber: true, onPressed: _busy ? () {} : _open),
          const SizedBox(width: 8),
        ],
      ),
      body: SeamlessTop(
        enabled: hasDoc,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (hasDoc)
              HeaderBand(children: [
                HeaderSummary(
                  '$_name.pdf · ${l.pagesCount(doc.pages.length)} · ${AppFiles.sizeLabel(_bytes!.length)}',
                ),
              ]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (!hasDoc) ...[
                  const SizedBox(height: 16),
                  EmptyHint(icon: Icons.auto_awesome_motion_outlined, text: l.organiseHint),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _open,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: Text(l.openAPdf),
                  ),
                ] else ...[
                  SectionHeader(
                    '${l.pagesKept(_pages.length)}${removed > 0 ? ' · ${l.pagesRemoved(removed)}' : ''}',
                    trailing: Text(l.dragToReorder, style: theme.textTheme.labelMedium),
                  ),
                  ReorderableListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    onReorderItem: (a, b) => setState(() {
                      _pages.insert(b, _pages.removeAt(a));
                      _out = null;
                    }),
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        Card(
                          key: ObjectKey(_pages[i]),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
                            child: Row(children: [
                              ReorderableDragStartListener(
                                index: i,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Icon(Icons.drag_indicator, color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ),
                              Container(
                                width: 72,
                                height: 96,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  border: Border.all(color: theme.colorScheme.outlineVariant),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: RotatedBox(
                                  quarterTurns: _pages[i].quarterTurns,
                                  child: PdfPageView(document: doc, pageNumber: _pages[i].index + 1, maximumDpi: 40),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(l.pageN(_pages[i].index + 1), style: theme.textTheme.titleSmall),
                                  const SizedBox(height: 4),
                                  Text('${i + 1} / ${_pages.length}', style: monoText(context)),
                                ]),
                              ),
                              IconButton(
                                tooltip: l.rotate,
                                icon: const Icon(Icons.rotate_right),
                                onPressed: () => setState(() {
                                  _pages[i].quarterTurns = (_pages[i].quarterTurns + 1) % 4;
                                  _out = null;
                                }),
                              ),
                              IconButton(
                                tooltip: l.removePage,
                                icon: const Icon(Icons.delete_outline),
                                color: theme.colorScheme.error,
                                onPressed: _pages.length <= 1
                                    ? null
                                    : () => setState(() {
                                          _pages.removeAt(i);
                                          _out = null;
                                        }),
                              ),
                            ]),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                if (_out != null) OutputCard(file: _out!, title: l.editedPdf),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: hasDoc
          ? BottomBar(
              child: BusyButton(label: l.saveNewPdf, busy: _busy, onPressed: _save, icon: Icons.save_outlined),
            )
          : null,
    );
  }
}
