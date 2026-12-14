import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../app/theme.dart';
import '../../../core/pdf/pdf_tools.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';

/// Exports each PDF page as a JPG, for portals that only accept images.
class PdfToImagesScreen extends StatefulWidget {
  const PdfToImagesScreen({super.key, this.initial});
  final InputFile? initial;

  @override
  State<PdfToImagesScreen> createState() => _PdfToImagesScreenState();
}

class _PdfToImagesScreenState extends State<PdfToImagesScreen> {
  InputFile? _in;
  double _dpi = 150;
  bool _busy = false;
  String? _status;
  List<File> _out = [];

  @override
  void initState() {
    super.initState();
    _in = widget.initial;
  }

  Future<void> _run() async {
    final input = _in!;
    final l = context.l10n;
    setState(() { _busy = true; _out = []; });
    try {
      final pages = await PdfTools.rasterize(input.bytes, dpi: _dpi, quality: 88,
          onProgress: (d, t) => setState(() => _status = l.pageProgress(d, t)));
      final stem = AppFiles.safeName(p.basenameWithoutExtension(input.name));
      final files = <File>[];
      for (var i = 0; i < pages.length; i++) {
        files.add(await AppFiles.saveExport('images', '${stem}_page${i + 1}.jpg', pages[i].jpg));
      }
      setState(() => _out = files);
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
      appBar: AppBar(title: TitleWithSubtitle(l.toolPdfToImages, l.toolPdfToImagesSub)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (input == null) ...[
            EmptyHint(icon: Icons.image_outlined, text: l.pdfToImagesHint),
            const SizedBox(height: 16),
          ] else ...[
            Card(
              child: RowTile(
                leading: const TintTile(Icons.picture_as_pdf_outlined, tint: Tint.rose),
                title: input.name,
                extra: Text(AppFiles.sizeLabel(input.bytes.length), style: monoText(context)),
              ),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: _busy ? null : () async {
              final f = await pickPdf(context);
              if (f != null) setState(() { _in = f; _out = []; });
            },
            icon: const Icon(Icons.upload_file_outlined),
            label: Text(input == null ? l.chooseAPdf : l.chooseAnotherPdf),
          ),
          if (input != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: SegmentedButton<double>(
                  segments: [
                    ButtonSegment(value: 100, label: Text(l.qualitySmall)),
                    ButtonSegment(value: 150, label: Text(l.qualityNormal)),
                    ButtonSegment(value: 220, label: Text(l.qualitySharp)),
                  ],
                  selected: {_dpi},
                  onSelectionChanged: (s) => setState(() => _dpi = s.first),
                ),
              ),
            ),
          ],
          if (_out.isNotEmpty) ...[
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => AppFiles.share(_out),
              icon: const Icon(Icons.share_outlined),
              label: Text(l.shareAllImages(_out.length)),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < _out.length; i++) ...[
              const SizedBox(height: 8),
              OutputCard(file: _out[i], title: l.pageN(i + 1), preview: _out[i].readAsBytesSync()),
            ],
          ],
        ],
      ),
      bottomNavigationBar: input == null
          ? null
          : BottomBar(
              child: BusyButton(label: _status ?? l.convertToJpg, busy: _busy, onPressed: _run, icon: Icons.image_outlined),
            ),
    );
  }
}
