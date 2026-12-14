import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../../core/pdf/pdf_tools.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';

/// Shrinks a PDF by a preset level or to a target size such as
/// "under 200 KB" for portal uploads.
class CompressPdfScreen extends StatefulWidget {
  const CompressPdfScreen({super.key, this.initial});
  final InputFile? initial;

  @override
  State<CompressPdfScreen> createState() => _CompressPdfScreenState();
}

class _CompressPdfScreenState extends State<CompressPdfScreen> {
  InputFile? _in;
  int _pages = 0;
  bool _toTarget = true;
  CompressLevel _level = CompressLevel.medium;
  final _target = TextEditingController(text: '200');
  bool _mb = false;
  bool _busy = false;
  String? _status;
  File? _out;
  String? _note;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) _load(widget.initial!);
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  Future<void> _load(InputFile f) async {
    try {
      final n = await PdfTools.pageCount(f.bytes);
      setState(() { _in = f; _pages = n; _out = null; _note = null; });
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.couldNotOpenPdf);
    }
  }

  Future<void> _run() async {
    final input = _in!;
    final l = context.l10n;
    setState(() { _busy = true; _status = l.compressing; });
    try {
      Uint8List bytes;
      String? note;
      if (_toTarget) {
        final v = double.tryParse(_target.text);
        if (v == null || v <= 0) {
          showSnack(context, l.enterTarget);
          return;
        }
        final maxBytes = (v * (_mb ? 1024 * 1024 : 1024)).floor();
        final r = await PdfTools.compressToSize(input.bytes, maxBytes,
            onStatus: (level) => setState(() => _status = l.tryingLevel(l.compressLevel(level))));
        bytes = r.bytes;
        note = r.reachedTarget
            ? null
            : l.couldNotReachTarget('${_target.text} ${_mb ? 'MB' : 'KB'}', AppFiles.sizeLabel(r.bytes.length));
      } else {
        bytes = await PdfTools.compress(input.bytes, _level,
            onProgress: (d, t) => setState(() => _status = l.pageProgress(d, t)));
      }
      if (bytes.length >= input.bytes.length) {
        note = l.alreadySmall;
      }
      final f = await AppFiles.saveExport('pdf',
          '${AppFiles.safeName(p.basenameWithoutExtension(input.name))}_compressed.pdf', bytes);
      setState(() { _out = f; _note = note; });
    } catch (e) {
      if (mounted) showSnack(context, l.error(e));
    } finally {
      if (mounted) setState(() { _busy = false; _status = null; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final input = _in;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: TitleWithSubtitle(l.toolCompress, l.toolCompressSub)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : () async {
              final f = await pickPdf(context);
              if (f != null) await _load(f);
            },
            icon: const Icon(Icons.folder_open_outlined),
            label: Text(input == null ? l.chooseAPdf : l.chooseAnotherPdf),
          ),
          const SizedBox(height: 12),
          if (input == null)
            EmptyHint(icon: Icons.compress, text: l.compressHint)
          else ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: Text(input.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${l.pagesCount(_pages)} · ${AppFiles.sizeLabel(input.bytes.length)}'),
            ),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: true, label: Text(l.targetSize)),
                ButtonSegment(value: false, label: Text(l.level)),
              ],
              selected: {_toTarget},
              onSelectionChanged: (s) => setState(() => _toTarget = s.first),
            ),
            const SizedBox(height: 12),
            if (_toTarget)
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _target,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                    decoration: InputDecoration(labelText: l.under, border: const OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('KB')),
                    ButtonSegment(value: true, label: Text('MB')),
                  ],
                  selected: {_mb},
                  onSelectionChanged: (s) => setState(() => _mb = s.first),
                ),
              ])
            else
              DropdownButtonFormField<CompressLevel>(
                initialValue: _level,
                decoration: InputDecoration(labelText: l.compression, border: const OutlineInputBorder()),
                items: [for (final c in CompressLevel.values) DropdownMenuItem(value: c, child: Text(l.compressLevel(c)))],
                onChanged: (v) => setState(() => _level = v ?? CompressLevel.medium),
              ),
            const SizedBox(height: 8),
            Text(l.compressNote,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            BusyButton(label: _status ?? l.compressButton, busy: _busy, onPressed: _run, icon: Icons.compress),
          ],
          const SizedBox(height: 16),
          if (_out != null && input != null)
            OutputCard(
              file: _out!,
              title: l.compressedPdf,
              subtitle: '${AppFiles.sizeLabel(input.bytes.length)} → ${AppFiles.sizeLabel(_out!.lengthSync())}',
              note: _note,
            ),
        ],
      ),
    );
  }
}
