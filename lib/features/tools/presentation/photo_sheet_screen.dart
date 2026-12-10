import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/imaging/face_check.dart';
import '../../../core/pdf/photo_sheet.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';

/// A page of identical passport photos at true size, for forms, ID cards
/// and document verification.
class PhotoSheetScreen extends ConsumerStatefulWidget {
  const PhotoSheetScreen({super.key});

  @override
  ConsumerState<PhotoSheetScreen> createState() => _PhotoSheetScreenState();
}

class _PhotoSheetScreenState extends ConsumerState<PhotoSheetScreen> {
  Uint8List? _picked;
  PhotoSize _size = PhotoSize.passport;
  SheetPaper _paper = SheetPaper.a4;
  bool _strip = false;
  bool _busy = false;
  File? _out;

  Future<void> _pick() async {
    final p = await pickImage(context);
    if (p != null) setState(() { _picked = p.bytes; _out = null; });
  }

  Future<void> _create(Uint8List source) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      FaceBox? face;
      try {
        face = (await checkPhoto(source)).face;
      } catch (_) {
        // No face detection on this device: top-biased crop instead.
      }
      final name = ref.read(profileProvider).value?['fullName'];
      final photo = await preparePrintPhoto(
        source,
        _size,
        face: face,
        name: _strip ? name : null,
        date: _strip ? DateFormat('dd/MM/yyyy', 'en_US').format(DateTime.now()) : null,
      );
      final pdf = await photoSheetPdf(photo, _size, _paper);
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
    final vaultPhoto = ref.watch(vaultBytesProvider(DocType.photo)).value;
    final source = _picked ?? vaultPhoto;
    final grid = sheetGrid(_paper, _size);
    return Scaffold(
      appBar: AppBar(title: Text(l.toolPhotoSheet)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.photoSheetIntro),
        const SizedBox(height: 16),
        Row(children: [
          Container(
            width: 72,
            height: 90,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: source == null
                ? const Icon(Icons.portrait_outlined)
                : Image.memory(source, fit: BoxFit.cover, cacheWidth: 200),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (_picked == null && vaultPhoto != null) Text(l.vaultPhoto),
              OutlinedButton.icon(
                onPressed: _busy ? null : _pick,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(source == null ? l.pickPhoto : l.changePhoto),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        DropdownButtonFormField<PhotoSize>(
          initialValue: _size,
          decoration: InputDecoration(labelText: l.photoSizeLabel, border: const OutlineInputBorder()),
          items: [
            DropdownMenuItem(value: PhotoSize.passport, child: Text(l.sizePassport)),
            DropdownMenuItem(value: PhotoSize.stamp, child: Text(l.sizeStamp)),
            DropdownMenuItem(value: PhotoSize.square2in, child: Text(l.sizeSquare)),
          ],
          onChanged: (v) => setState(() { _size = v ?? PhotoSize.passport; _out = null; }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<SheetPaper>(
          initialValue: _paper,
          decoration: InputDecoration(labelText: l.paper, border: const OutlineInputBorder()),
          items: [
            DropdownMenuItem(value: SheetPaper.a4, child: Text(l.paperA4)),
            DropdownMenuItem(value: SheetPaper.photo4x6, child: Text(l.paperPhoto)),
          ],
          onChanged: (v) => setState(() { _paper = v ?? SheetPaper.a4; _out = null; }),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text(l.photosPerSheet(grid.cols * grid.rows), style: Theme.of(context).textTheme.bodySmall),
        ),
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
          onPressed: source == null ? null : () => _create(source),
        ),
        const SizedBox(height: 16),
        if (_out != null) OutputCard(file: _out!, title: l.sheetReady),
      ]),
    );
  }
}
