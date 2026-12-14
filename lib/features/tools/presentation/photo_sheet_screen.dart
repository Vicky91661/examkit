import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../core/imaging/face_check.dart';
import '../../../core/pdf/photo_sheet.dart';
import '../../../app/theme.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';
import 'resize_screen.dart' show imageSizeInBackground;

/// A photo handed over from the photo maker, already cut to [size].
class PhotoPrintArgs {
  const PhotoPrintArgs(this.bytes, {required this.size});
  final Uint8List bytes;
  final PhotoSize size;
}

/// Photos saved by the photo maker, newest first. The size is read back
/// from the file name (`Photo_<size>_…`).
Future<List<({File file, PhotoSize size})>> madePhotos() async {
  final d = await AppFiles.dir(p.join('exports', 'photos'));
  final out = <({File file, PhotoSize size, DateTime at})>[];
  for (final e in d.listSync().whereType<File>()) {
    final name = p.basename(e.path);
    if (!name.startsWith('Photo_') || !name.endsWith('.jpg')) continue;
    final size = PhotoSize.values.where((s) => name.startsWith('Photo_${s.name}_')).firstOrNull;
    if (size != null) out.add((file: e, size: size, at: e.lastModifiedSync()));
  }
  out.sort((a, b) => b.at.compareTo(a.at));
  return [for (final m in out) (file: m.file, size: m.size)];
}

/// Prints passport and stamp photos at their real size on A4 (or 4×6),
/// as many copies as needed. A photo from the maker prints as it is; any
/// other photo is cropped around the face first.
class PhotoSheetScreen extends ConsumerStatefulWidget {
  const PhotoSheetScreen({super.key, this.args});

  final PhotoPrintArgs? args;

  @override
  ConsumerState<PhotoSheetScreen> createState() => _PhotoSheetScreenState();
}

class _PhotoSheetScreenState extends ConsumerState<PhotoSheetScreen> {
  Uint8List? _picked;

  /// The picked photo is already made to the size (no crop needed).
  bool _ready = false;

  /// The size the photo maker made the picked photo at.
  PhotoSize? _madeSize;

  /// Width / height of the picked photo, when known.
  double? _pickedAspect;
  PhotoSize _size = PhotoSize.passport;
  SheetPaper _paper = SheetPaper.a4;
  bool _strip = false;

  /// Photos on the sheet; null means as many as fit.
  int? _count;
  bool _busy = false;
  File? _out;

  @override
  void initState() {
    super.initState();
    final a = widget.args;
    if (a != null) {
      _picked = a.bytes;
      _size = a.size;
      _madeSize = a.size;
      _ready = true;
      _measure(a.bytes);
    }
  }

  Future<void> _measure(Uint8List bytes) async {
    final dims = await imageSizeInBackground(bytes);
    if (!mounted || dims == null) return;
    setState(() => _pickedAspect = dims.$1 / dims.$2);
  }

  /// Within 1.5% of the size's shape: treat as made to size.
  bool _fitsSize(double aspect, PhotoSize s) => (aspect / (s.widthMm / s.heightMm) - 1).abs() < 0.015;

  Future<void> _pick() async {
    try {
      final picked = await pickImage(context);
      if (picked == null) return;
      final dims = await imageSizeInBackground(picked.bytes);
      if (!mounted) return;
      if (dims == null) return showSnack(context, context.l10n.notAnImage);
      final aspect = dims.$1 / dims.$2;
      setState(() {
        _picked = picked.bytes;
        _pickedAspect = aspect;
        _madeSize = null;
        _ready = _fitsSize(aspect, _size);
        _out = null;
      });
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    }
  }

  Future<void> _pickMade() async {
    final l = context.l10n;
    final made = await madePhotos();
    if (!mounted) return;
    if (made.isEmpty) return showSnack(context, l.printNoneMade);
    final chosen = await showModalBottomSheet<({File file, PhotoSize size})>(
      useRootNavigator: true,
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: GridView.count(
          shrinkWrap: true,
          crossAxisCount: 4,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.7,
          children: [
            for (final m in made.take(24))
              InkWell(
                onTap: () => Navigator.pop(ctx, m),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Theme.of(ctx).colorScheme.outlineVariant),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.file(m.file, fit: BoxFit.contain, cacheWidth: 200),
                ),
              ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    final bytes = await chosen.file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _picked = bytes;
      _size = chosen.size;
      _madeSize = chosen.size;
      _ready = true;
      _pickedAspect = null;
      _out = null;
      _count = null;
    });
    _measure(bytes);
  }

  /// Printed cell in mm: the size's width, and the photo's own height for
  /// a ready photo (a name strip or signature panel makes it taller).
  (double, double) _cell() {
    final a = _pickedAspect;
    if (_ready && a != null) return (_size.widthMm, _size.widthMm / a);
    return (_size.widthMm, _size.heightMm);
  }

  Future<void> _create(Uint8List source, bool ready) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final Uint8List photo;
      if (ready) {
        photo = source;
      } else {
        FaceBox? face;
        try {
          face = (await checkPhoto(source)).face;
        } catch (_) {
          // No face detection on this device: top-biased crop instead.
        }
        final name = ref.read(profileProvider).value?['fullName'];
        photo = await preparePrintPhoto(
          source,
          _size,
          face: face,
          name: _strip ? name : null,
          date: _strip ? DateFormat('dd/MM/yyyy', 'en_US').format(DateTime.now()) : null,
        );
      }
      final (w, h) = ready ? _cell() : (_size.widthMm, _size.heightMm);
      final pdf = await photoSheetPdfMm(photo, w, h, _paper, count: _count);
      final f = await AppFiles.saveExport(
          'photos', 'Photo_sheet_${_size.name}_${_paper.name}_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf);
      setState(() => _out = f);
    } catch (e) {
      if (mounted) showSnack(context, l.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final vaultPhoto = ref.watch(vaultBytesProvider(DocType.photo)).value;
    final source = _picked ?? vaultPhoto;
    final ready = _picked != null && _ready;
    final (cw, ch) = ready ? _cell() : (_size.widthMm, _size.heightMm);
    final grid = sheetGridMm(_paper, cw, ch);
    final fit = grid.cols * grid.rows;
    final count = (_count ?? fit).clamp(1, fit);
    void setCount(int v) => setState(() {
          _count = v;
          _out = null;
        });
    return Scaffold(
      appBar: AppBar(title: TitleWithSubtitle(l.toolPhotoSheet, l.toolPhotoSheetSub)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 72,
                height: 90,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                clipBehavior: Clip.antiAlias,
                child: source == null
                    ? Icon(Icons.portrait_outlined, color: theme.colorScheme.onSurfaceVariant)
                    : Image.memory(source, fit: ready ? BoxFit.contain : BoxFit.cover, cacheWidth: 200),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    _picked == null && vaultPhoto != null ? l.vaultPhoto : l.photoSheetIntro,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    SmallPillButton(
                      icon: Icons.photo_library_outlined,
                      label: source == null ? l.pickPhoto : l.changePhoto,
                      onPressed: _busy ? null : _pick,
                    ),
                    SmallPillButton(
                      icon: Icons.auto_awesome_outlined,
                      label: l.printFromMade,
                      onPressed: _busy ? null : _pickMade,
                    ),
                    SmallPillButton(
                      icon: Icons.edit_outlined,
                      label: l.toolPhotoMaker,
                      onPressed: () => context.push('/tools/photo-maker'),
                    ),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
        SectionHeader(l.paper, trailing: Text('300 DPI', style: monoText(context))),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (paper, label) in [(SheetPaper.a4, l.paperA4), (SheetPaper.photo4x6, l.paperPhoto)])
            ChoiceChip(
              label: Text(label),
              selected: _paper == paper,
              onSelected: (_) => setState(() {
                _paper = paper;
                _out = null;
                _count = null;
              }),
            ),
        ]),
        SectionHeader(l.photoSizeLabel),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (size, label) in [
            (PhotoSize.passport, l.sizePassport),
            (PhotoSize.stampSmall, l.sizeStampSmall),
            (PhotoSize.stamp, l.sizeStamp),
            (PhotoSize.square2in, l.sizeSquare),
          ])
            ChoiceChip(
              label: Text(label),
              selected: _size == size,
              onSelected: (_) => setState(() {
                _size = size;
                final a = _pickedAspect;
                _ready = _size == _madeSize || (a != null && _fitsSize(a, _size));
                _out = null;
                _count = null;
              }),
            ),
        ]),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.sheetPreview, style: theme.textTheme.titleMedium),
                    Text('$count × ${_mm(cw)}×${_mm(ch)} mm', style: monoText(context)),
                  ]),
                ),
                if (source != null) StatusChip(l.statReady),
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
                    width: grid.landscape ? 280 : 210,
                    child: _SheetPreview(
                      paper: _paper,
                      landscape: grid.landscape,
                      cols: grid.cols,
                      count: count,
                      cellMm: (cw, ch),
                      photo: source,
                      fit: ready ? BoxFit.fill : BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(l.photoHowMany, style: theme.textTheme.titleSmall),
              Row(children: [
                IconButton.outlined(
                  onPressed: count > 1 ? () => setCount(count - 1) : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Slider(
                    value: count.toDouble(),
                    min: 1,
                    max: fit.toDouble(),
                    divisions: fit > 1 ? fit - 1 : null,
                    label: '$count',
                    onChanged: fit > 1 ? (v) => setCount(v.round()) : null,
                  ),
                ),
                IconButton.outlined(
                  onPressed: count < fit ? () => setCount(count + 1) : null,
                  icon: const Icon(Icons.add),
                ),
              ]),
              Text(l.photoCountOf(count, fit),
                  textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        if (ready)
          NoteBox(icon: Icons.check_circle_outline, text: l.printReadyMade, tint: Tint.green)
        else
          Card(
            child: SwitchListTile(
              title: Text(l.addNameDate),
              value: _strip,
              onChanged: (v) => setState(() {
                _strip = v;
                _out = null;
              }),
            ),
          ),
        if (_out != null) ...[const SizedBox(height: 16), OutputCard(file: _out!, title: l.sheetReady)],
      ]),
      bottomNavigationBar: BottomBar(
        child: BusyButton(
          label: l.createSheet,
          busy: _busy,
          icon: Icons.grid_view,
          onPressed: source == null ? null : () => _create(source, ready),
        ),
      ),
    );
  }
}

String _mm(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// The paper drawn to scale with the photos where they will print.
class _SheetPreview extends StatelessWidget {
  const _SheetPreview({
    required this.paper,
    required this.landscape,
    required this.cols,
    required this.count,
    required this.cellMm,
    required this.photo,
    required this.fit,
  });

  final SheetPaper paper;
  final bool landscape;
  final int cols;
  final int count;
  final (double, double) cellMm;
  final Uint8List? photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pw = landscape ? paper.heightMm : paper.widthMm;
    final ph = landscape ? paper.widthMm : paper.heightMm;
    return AspectRatio(
      aspectRatio: pw / ph,
      child: LayoutBuilder(builder: (context, box) {
        final k = box.maxWidth / pw;
        final (cw, ch) = cellMm;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(2),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Stack(children: [
            for (var i = 0; i < count; i++)
              Positioned(
                left: (paper.marginMm + (i % cols) * (cw + sheetGapMm)) * k,
                top: (paper.marginMm + (i ~/ cols) * (ch + sheetGapMm)) * k,
                width: cw * k,
                height: ch * k,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(border: Border.all(color: theme.colorScheme.outlineVariant, width: 0.5)),
                  child: photo == null
                      ? const ColoredBox(color: Color(0xFFEFF1F6))
                      : Image.memory(photo!, fit: fit, cacheWidth: 120, gaplessPlayback: true),
                ),
              ),
          ]),
        );
      }),
    );
  }
}
