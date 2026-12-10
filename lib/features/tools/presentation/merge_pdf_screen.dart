import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/pdf/pdf_tools.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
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
    final files = await FilePicker.pickFiles(
        type: FileType.custom, allowedExtensions: ['pdf']);
    if (files.isEmpty) return;
    await _addAll([for (final f in files) (name: f.name, bytes: await f.xFile.readAsBytes())]);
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
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.toolMerge)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : _add,
            icon: const Icon(Icons.add),
            label: Text(l.addPdfs),
          ),
          const SizedBox(height: 12),
          if (_items.isEmpty)
            EmptyHint(icon: Icons.merge_type, text: l.mergeHint)
          else ...[
            Text('${l.filesCount(_items.length)} · ${l.pagesCount(total)} · ${l.dragToReorder}'),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorderItem: (a, b) => setState(() {
                _items.insert(b, _items.removeAt(a));
                _out = null;
              }),
              children: [
                for (var i = 0; i < _items.length; i++)
                  ListTile(
                    key: ObjectKey(_items[i]),
                    leading: const Icon(Icons.picture_as_pdf_outlined),
                    title: Text(_items[i].name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${l.pagesCount(_items[i].pages)} · ${AppFiles.sizeLabel(_items[i].bytes.length)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() { _items.removeAt(i); _out = null; }),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            BusyButton(
              label: l.mergeButton,
              busy: _busy,
              onPressed: _items.length >= 2 ? _merge : null,
              icon: Icons.merge_type,
            ),
          ],
          const SizedBox(height: 16),
          if (_out != null) OutputCard(file: _out!, title: l.mergedPdf),
        ],
      ),
    );
  }
}
