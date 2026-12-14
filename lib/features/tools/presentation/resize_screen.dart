import 'dart:io';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import '../../../app/theme.dart';
import '../../../core/imaging/image_pipeline.dart';
import '../../../core/imaging/image_spec.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';

/// Width and height of a photo after EXIF rotation, or null if it can't be
/// read. Top-level on purpose: a closure made inside a State method can
/// capture the State, which can't be sent to another isolate, and the call
/// then fails without showing anything.
Future<(int, int)?> imageSizeInBackground(Uint8List bytes) => Isolate.run(() => _imageSize(bytes));

(int, int)? _imageSize(Uint8List bytes) {
  final i = img.decodeImage(bytes);
  if (i == null) return null;
  final o = img.bakeOrientation(i);
  return (o.width, o.height);
}

/// Resize any photo to custom pixels or centimetres and a KB window, for
/// exams that are not in the catalog or for everyday use.
class ResizeScreen extends StatefulWidget {
  const ResizeScreen({super.key, this.initial});
  final Uint8List? initial;

  @override
  State<ResizeScreen> createState() => _ResizeScreenState();
}

class _ResizeScreenState extends State<ResizeScreen> {
  Uint8List? _src;
  int _srcW = 0, _srcH = 0;
  bool _cm = false;
  ImageProcess _process = ImageProcess.none;
  final _w = TextEditingController();
  final _h = TextEditingController();
  final _dpi = TextEditingController(text: '200');
  final _minKb = TextEditingController(text: '10');
  final _maxKb = TextEditingController(text: '50');
  bool _busy = false;
  File? _out;
  ProcessResult? _result;

  @override
  void dispose() {
    for (final c in [_w, _h, _dpi, _minKb, _maxKb]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) _setSource(widget.initial!);
  }

  Future<void> _pick() async {
    try {
      final picked = await pickImage(context);
      if (picked == null) return;
      await _setSource(picked.bytes);
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    }
  }

  Future<void> _setSource(Uint8List bytes) async {
    final dims = await imageSizeInBackground(bytes);
    if (dims == null) {
      if (mounted) showSnack(context, context.l10n.notAnImage);
      return;
    }
    setState(() {
      _src = bytes;
      _srcW = dims.$1;
      _srcH = dims.$2;
      _out = null;
      _result = null;
    });
  }

  ImageSpec? _spec() {
    final minKb = double.tryParse(_minKb.text) ?? 0;
    final maxKb = double.tryParse(_maxKb.text);
    if (maxKb == null || maxKb <= minKb) {
      showSnack(context, context.l10n.errMaxKb);
      return null;
    }
    if (_cm) {
      final w = double.tryParse(_w.text), h = double.tryParse(_h.text);
      if (w == null || h == null) {
        showSnack(context, context.l10n.errCmNeeded);
        return null;
      }
      return ImageSpec(widthCm: w, heightCm: h, dpi: int.tryParse(_dpi.text) ?? 200,
          minKb: minKb, maxKb: maxKb, process: _process);
    }
    var w = int.tryParse(_w.text), h = int.tryParse(_h.text);
    if (w == null && h == null) {
      w = _srcW;
      h = _srcH;
    } else {
      h ??= (w! * _srcH / _srcW).round();
      w ??= (h * _srcW / _srcH).round();
    }
    return ImageSpec(widthPx: w, heightPx: h, minKb: minKb, maxKb: maxKb, process: _process);
  }

  Future<void> _run() async {
    final spec = _spec();
    if (spec == null || _src == null) return;
    setState(() => _busy = true);
    try {
      final r = await processImageInBackground(_src!, spec);
      final f = await AppFiles.saveExport('resized',
          'photo_${spec.targetWidth}x${spec.targetHeight}_${DateTime.now().millisecondsSinceEpoch}.jpg',
          r.bytes);
      setState(() {
        _result = r;
        _out = f;
      });
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final num = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];
    final l = context.l10n;
    final theme = Theme.of(context);
    final src = _src;
    InputDecoration box(String label) => InputDecoration(labelText: label, border: const OutlineInputBorder());
    return Scaffold(
      appBar: AppBar(title: TitleWithSubtitle(l.toolResize, l.toolResizeSub)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                if (src == null)
                  const TintTile(Icons.add_photo_alternate_outlined, tint: Tint.teal, size: 56)
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Image.memory(src, width: 56, height: 56, fit: BoxFit.cover, cacheWidth: 200),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (src == null)
                      Text(l.pickPhotoToResize,
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
                    else
                      Text('${l.originalInfo(_srcW, _srcH)} · ${AppFiles.sizeLabel(src.length)}',
                          style: monoText(context)),
                    const SizedBox(height: 8),
                    SmallPillButton(
                      icon: Icons.photo_library_outlined,
                      label: src == null ? l.pickPhoto : l.changePhoto,
                      onPressed: _pick,
                    ),
                  ]),
                ),
              ]),
            ),
          ),
          SectionHeader(l.thisIsA),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (p, label) in [
              (ImageProcess.none, l.kindAnyPhoto),
              (ImageProcess.photo, l.kindPassport),
              (ImageProcess.ink, l.kindSignature),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _process == p,
                onSelected: (_) => setState(() => _process = p),
              ),
          ]),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(l.pixels)),
                    ButtonSegment(value: true, label: Text(l.centimetres)),
                  ],
                  selected: {_cm},
                  onSelectionChanged: (s) => setState(() => _cm = s.first),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: TextField(
                        controller: _w,
                        inputFormatters: num,
                        keyboardType: TextInputType.number,
                        decoration: box(_cm ? l.widthCm : l.widthPx)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                        controller: _h,
                        inputFormatters: num,
                        keyboardType: TextInputType.number,
                        decoration: box(_cm ? l.heightCm : l.heightPx)),
                  ),
                  if (_cm) ...[
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 80,
                      child: TextField(
                          controller: _dpi,
                          inputFormatters: num,
                          keyboardType: TextInputType.number,
                          decoration: box('DPI')),
                    ),
                  ],
                ]),
                if (!_cm)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(l.keepProportions,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: TextField(
                        controller: _minKb, inputFormatters: num, keyboardType: TextInputType.number, decoration: box(l.minKb)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                        controller: _maxKb, inputFormatters: num, keyboardType: TextInputType.number, decoration: box(l.maxKb)),
                  ),
                ]),
              ]),
            ),
          ),
          if (_out != null && _result != null) ...[
            const SizedBox(height: 16),
            OutputCard(file: _out!, title: l.resizedPhoto, checks: _result!.checks, preview: _result!.bytes),
          ],
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: BusyButton(
          label: l.resizeButton,
          busy: _busy,
          onPressed: src == null ? null : _run,
          icon: Icons.photo_size_select_large,
        ),
      ),
    );
  }
}
