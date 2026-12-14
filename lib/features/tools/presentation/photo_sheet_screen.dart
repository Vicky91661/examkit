import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../core/imaging/face_check.dart';
import '../../../core/pdf/photo_sheet.dart';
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
    return Scaffold(
      appBar: AppBar(title: TitleWithSubtitle(l.toolPhotoSheet, l.toolPhotoSheetSub)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.photoSheetIntro),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 72,
            height: 90,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: source == null
                ? const Icon(Icons.portrait_outlined)
                : Image.memory(source, fit: ready ? BoxFit.contain : BoxFit.cover, cacheWidth: 200),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (_picked == null && vaultPhoto != null) Text(l.vaultPhoto),
              Wrap(spacing: 8, runSpacing: 4, children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : _pickMade,
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(l.printFromMade),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _pick,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(source == null ? l.pickPhoto : l.changePhoto),
                ),
              ]),
              TextButton.icon(
                onPressed: () => context.push('/tools/photo-maker'),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(l.toolPhotoMaker),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        DropdownButtonFormField<PhotoSize>(
          key: ValueKey(_size),
          initialValue: _size,
          decoration: InputDecoration(labelText: l.photoSizeLabel, border: const OutlineInputBorder()),
          items: [
            DropdownMenuItem(value: PhotoSize.passport, child: Text(l.sizePassport)),
            DropdownMenuItem(value: PhotoSize.stampSmall, child: Text(l.sizeStampSmall)),
            DropdownMenuItem(value: PhotoSize.stamp, child: Text(l.sizeStamp)),
            DropdownMenuItem(value: PhotoSize.square2in, child: Text(l.sizeSquare)),
          ],
          onChanged: (v) => setState(() {
            _size = v ?? PhotoSize.passport;
            final a = _pickedAspect;
            _ready = _size == _madeSize || (a != null && _fitsSize(a, _size));
            _out = null;
            _count = null;
          }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<SheetPaper>(
          initialValue: _paper,
          decoration: InputDecoration(labelText: l.paper, border: const OutlineInputBorder()),
          items: [
            DropdownMenuItem(value: SheetPaper.a4, child: Text(l.paperA4)),
            DropdownMenuItem(value: SheetPaper.photo4x6, child: Text(l.paperPhoto)),
          ],
          onChanged: (v) => setState(() { _paper = v ?? SheetPaper.a4; _out = null; _count = null; }),
        ),
        const SizedBox(height: 12),
        Text(l.photoHowMany, style: theme.textTheme.titleSmall),
        Row(children: [
          IconButton.outlined(
            onPressed: count > 1 ? () => setState(() { _count = count - 1; _out = null; }) : null,
            icon: const Icon(Icons.remove),
          ),
          Expanded(
            child: Slider(
              value: count.toDouble(),
              min: 1,
              max: fit.toDouble(),
              divisions: fit > 1 ? fit - 1 : null,
              label: '$count',
              onChanged: fit > 1 ? (v) => setState(() { _count = v.round(); _out = null; }) : null,
            ),
          ),
          IconButton.outlined(
            onPressed: count < fit ? () => setState(() { _count = count + 1; _out = null; }) : null,
            icon: const Icon(Icons.add),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(l.photoCountOf(count, fit), style: theme.textTheme.bodySmall),
        ),
        const SizedBox(height: 8),
        if (ready)
          Text(l.printReadyMade, style: theme.textTheme.bodySmall)
        else
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.addNameDate),
            value: _strip,
            onChanged: (v) => setState(() { _strip = v; _out = null; }),
          ),
        const SizedBox(height: 8),
        BusyButton(
          label: l.createSheet,
          busy: _busy,
          icon: Icons.grid_view,
          onPressed: source == null ? null : () => _create(source, ready),
        ),
        const SizedBox(height: 16),
        if (_out != null) OutputCard(file: _out!, title: l.sheetReady),
      ]),
    );
  }
}
