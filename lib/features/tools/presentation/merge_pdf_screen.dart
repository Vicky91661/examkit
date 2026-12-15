import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/pdf/pdf_tools.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';

class _PdfItem {
  _PdfItem(this.name, this.bytes, this.pages);
  final String name;
  final Uint8List bytes;
  final int pages;
}

class MergePdfScreen extends StatefulWidget {
  const MergePdfScreen({super.key, this.initial = const []});
  final List<InputFile> initial;

  @override
  State<MergePdfScreen> createState() => _MergePdfScreenState();
}

class _MergePdfScreenState extends State<MergePdfScreen> {
  final _items = <_PdfItem>[];
  bool _busy = false;
  File? _out;

  @override
  void initState() {
    super.initState();
    if (widget.initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _addAll(widget.initial));
    }
  }

  Future<void> _add() async {
    final files = await pickFiles(context, const ['pdf'], multiple: true);
    if (files.isNotEmpty) await _addAll(files);
  }

  Future<void> _addAll(List<InputFile> files) async {
    setState(() => _busy = true);
    try {
      for (final f in files) {
        final pages = await PdfTools.pageCount(f.bytes);
        setState(() => _items.add(_PdfItem(f.name, f.bytes, pages)));
      }
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.couldNotOpenFile);
    } finally {
      if (mounted) setState(() { _busy = false; _out = null; });
    }
  }

  Future<void> _merge() async {
    setState(() => _busy = true);
    try {
      final bytes = await PdfTools.merge([for (final i in _items) i.bytes]);
      final f = await AppFiles.saveExport(
          'pdf', 'Merged_${DateTime.now().millisecondsSinceEpoch}.pdf', bytes);
      setState(() => _out = f);
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _items.fold<int>(0, (s, i) => s + i.pages);
    final size = _items.fold<int>(0, (s, i) => s + i.bytes.length);
    final l = context.l10n;
    final theme = Theme.of(context);
    final hasItems = _items.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        // Square while the navy summary continues below it.
        shape: hasItems ? const RoundedRectangleBorder() : null,
        title: TitleWithSubtitle(l.toolMerge, l.toolMergeSub),
        actions: [
          HeaderPillButton(icon: Icons.add, label: l.addPdfs, amber: true, onPressed: _busy ? () {} : _add),
          const SizedBox(width: 8),
        ],
      ),
      body: SeamlessTop(
        enabled: hasItems,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (hasItems)
              HeaderBand(children: [
                HeaderSummary(
                  '${l.filesCount(_items.length)} · ${l.pagesCount(total)} · ${AppFiles.sizeLabel(size)}',
                  badge: _items.length >= 2 ? l.statReady : null,
                ),
              ]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (!hasItems) ...[
                  const SizedBox(height: 16),
                  EmptyHint(icon: Icons.merge_type, text: l.mergeHint),
                ] else ...[
                  SectionHeader(
                    '${l.toolMerge} (${_items.length})',
                    trailing: Text(l.dragToReorder, style: theme.textTheme.labelMedium),
                  ),
                  ReorderableListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    onReorderItem: (a, b) => setState(() {
                      _items.insert(b, _items.removeAt(a));
                      _out = null;
                    }),
                    children: [
                      for (var i = 0; i < _items.length; i++)
                        Card(
                          key: ObjectKey(_items[i]),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                            child: Row(children: [
                              ReorderableDragStartListener(
                                index: i,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Icon(Icons.drag_indicator, color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ),
                              TintTile(Icons.picture_as_pdf_outlined, tint: const [Tint.amber, Tint.blue, Tint.violet][i % 3]),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('${i + 1}. ${_items[i].name}',
                                      maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                                  Text(
                                    '${l.pagesCount(_items[i].pages)} · ${AppFiles.sizeLabel(_items[i].bytes.length)}',
                                    style: monoText(context),
                                  ),
                                ]),
                              ),
                              IconButton(
                                tooltip: l.delete,
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() {
                                  _items.removeAt(i);
                                  _out = null;
                                }),
                              ),
                            ]),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _add,
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(l.addPdfs),
                ),
                const SizedBox(height: 16),
                if (_out != null) OutputCard(file: _out!, title: l.mergedPdf),
              ]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: hasItems
          ? BottomBar(
              child: BusyButton(
                label: l.mergeButton,
                busy: _busy,
                onPressed: _items.length >= 2 ? _merge : null,
                icon: Icons.merge_type,
              ),
            )
          : null,
    );
  }
}
