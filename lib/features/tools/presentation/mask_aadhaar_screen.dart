import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/imaging/aadhaar_mask.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';
import '../data/aadhaar_masker.dart';

/// Makes a masked copy of an Aadhaar (photo or e-Aadhaar PDF): the first 8
/// digits of the number and of the VID are covered, found by on-device
/// OCR. The student checks the result, and can add or remove boxes.
/// A file to mask, handed in from the Vault.
typedef MaskInput = ({Uint8List bytes, bool isPdf});

class MaskAadhaarScreen extends ConsumerStatefulWidget {
  const MaskAadhaarScreen({super.key, this.initial});
  final MaskInput? initial;

  @override
  ConsumerState<MaskAadhaarScreen> createState() => _MaskAadhaarScreenState();
}

class _MaskAadhaarScreenState extends ConsumerState<MaskAadhaarScreen> {
  List<MaskPage>? _pages;
  bool _isPdf = false;
  int _page = 0;
  bool _finding = false;
  bool _busy = false;
  File? _out;
  Offset? _dragStart, _dragNow; // in image pixels

  @override
  void initState() {
    super.initState();
    final f = widget.initial;
    if (f != null) WidgetsBinding.instance.addPostFrameCallback((_) => _load(f.bytes, isPdf: f.isPdf));
  }

  Future<String?> _askPassword() async {
    final l = context.l10n;
    final pw = await askText(context,
        title: l.ocrPdfPassword, okLabel: l.ok, help: l.ocrPdfPasswordHint, obscure: true);
    return (pw == null || pw.isEmpty) ? null : pw;
  }

  Future<void> _load(Uint8List bytes, {required bool isPdf}) async {
    final l = context.l10n;
    setState(() {
      _finding = true;
      _out = null;
    });
    try {
      final pages = await loadForMasking(bytes, isPdf: isPdf, askPassword: _askPassword);
      if (!mounted) return;
      if (pages.isEmpty) return showSnack(context, l.couldNotOpenPdf);
      setState(() {
        _pages = pages;
        _isPdf = isPdf;
        _page = 0;
      });
    } on MaskLockedPdf {
      if (mounted) showSnack(context, l.ocrLockedPdf);
    } catch (_) {
      if (mounted) showSnack(context, isPdf ? l.couldNotOpenPdf : l.notAnImage);
    } finally {
      if (mounted) setState(() => _finding = false);
    }
  }

  Future<void> _pickPhoto() async {
    final r = await pickImage(context);
    if (r != null) await _load(r.bytes, isPdf: false);
  }

  Future<void> _pickPdf() async {
    final f = await pickPdf(context);
    if (f != null) await _load(f.bytes, isPdf: true);
  }

  Future<void> _fromVault() async {
    final docs = await ref.read(vaultProvider.future);
    final d = docs.primary(DocType.aadhaar);
    if (d == null) return;
    final bytes = await ref.read(vaultRepositoryProvider).read(d);
    await _load(bytes, isPdf: d.isPdf);
  }

  Future<void> _make() async {
    final pages = _pages!;
    setState(() => _busy = true);
    try {
      final bytes = await buildMasked(pages, asPdf: _isPdf);
      final f = await AppFiles.saveExport(
          'aadhaar', 'Aadhaar_masked_${DateTime.now().millisecondsSinceEpoch}.${_isPdf ? 'pdf' : 'jpg'}', bytes);
      if (mounted) setState(() => _out = f);
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pages = _pages;
    final hasVault = ref.watch(vaultProvider).value?.primary(DocType.aadhaar) != null;
    final sources = Wrap(spacing: 8, runSpacing: 8, children: [
      SmallPillButton(icon: Icons.photo_outlined, label: l.maskPickPhoto, onPressed: _finding ? null : _pickPhoto),
      SmallPillButton(icon: Icons.picture_as_pdf_outlined, label: l.maskPickPdf, onPressed: _finding ? null : _pickPdf),
      if (hasVault)
        SmallPillButton(icon: Icons.inventory_2_outlined, label: l.maskFromVault, onPressed: _finding ? null : _fromVault),
    ]);
    final sourceRows = GroupCard(children: [
      if (hasVault)
        RowTile(
          leading: const TintTile(Icons.inventory_2_outlined, tint: Tint.green),
          title: l.maskFromVault,
          trailing: const Icon(Icons.chevron_right),
          onTap: _finding ? null : _fromVault,
        ),
      RowTile(
        leading: const TintTile(Icons.photo_outlined, tint: Tint.blue),
        title: l.maskPickPhoto,
        trailing: const Icon(Icons.chevron_right),
        onTap: _finding ? null : _pickPhoto,
      ),
      RowTile(
        leading: const TintTile(Icons.picture_as_pdf_outlined, tint: Tint.rose),
        title: l.maskPickPdf,
        trailing: const Icon(Icons.chevron_right),
        onTap: _finding ? null : _pickPdf,
      ),
    ]);

    if (pages == null) {
      return Scaffold(
        appBar: AppBar(title: TitleWithSubtitle(l.toolMaskAadhaar, l.toolMaskAadhaarSub)),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          EmptyHint(icon: Icons.privacy_tip_outlined, text: l.maskHint),
          const SizedBox(height: 16),
          sourceRows,
          if (_finding) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 8),
            Text(l.maskFinding, textAlign: TextAlign.center),
          ],
        ]),
      );
    }

    final total = pages.fold(0, (n, p) => n + p.boxes.length);
    return Scaffold(
      appBar: AppBar(
        // Square while the navy summary continues below it.
        shape: const RoundedRectangleBorder(),
        title: TitleWithSubtitle(l.toolMaskAadhaar, l.toolMaskAadhaarSub),
      ),
      body: SeamlessTop(
        child: Column(children: [
        HeaderBand(children: [
          HeaderSubtitle(total == 0 ? l.maskFoundNone : l.maskFound(total)),
          if (pages.length > 1) ...[
            const SizedBox(height: 8),
            PageNavBar(
              label: l.signPdfPageOf(_page + 1, pages.length),
              onPrev: _page > 0 ? () => setState(() => _page--) : null,
              onNext: _page < pages.length - 1 ? () => setState(() => _page++) : null,
            ),
          ],
        ]),
        const SizedBox(height: 8),

        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.42,
          child: Center(child: _editor(pages[_page])),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            if (_out != null) ...[
              OutputCard(file: _out!, title: l.toolMaskAadhaar),
              const SizedBox(height: 12),
            ],
            NoteBox(icon: Icons.touch_app_outlined, text: l.maskEditHint, tint: Tint.blue),
            const SizedBox(height: 8),
            NoteBox(icon: Icons.qr_code_2, text: l.maskQrNote),
            const SizedBox(height: 16),
            sources,
          ]),
        ),
        ]),
      ),
      bottomNavigationBar: BottomBar(
        child: BusyButton(label: l.maskMake, busy: _busy, icon: Icons.privacy_tip_outlined, onPressed: _make),
      ),
    );
  }

  /// The page with its black boxes. Drag to add a box, tap one to remove it.
  Widget _editor(MaskPage pg) {
    return AspectRatio(
      aspectRatio: pg.width / pg.height,
      child: LayoutBuilder(builder: (context, box) {
        final s = box.maxWidth / pg.width; // screen units per image pixel
        Offset toImage(Offset local) => Offset(
            (local.dx / s).clamp(0.0, pg.width.toDouble()), (local.dy / s).clamp(0.0, pg.height.toDouble()));
        Widget rect(PixelBox b, {bool draft = false}) => Positioned(
              left: b.left * s,
              top: b.top * s,
              width: math.max(1, (b.right - b.left) * s),
              height: math.max(1, (b.bottom - b.top) * s),
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    color: draft ? Colors.black54 : Colors.black,
                    border: Border.all(color: Colors.redAccent, width: 1),
                  ),
                ),
              ),
            );
        final a = _dragStart, b = _dragNow;
        return GestureDetector(
          onTapUp: (d) {
            final p = toImage(d.localPosition);
            final i = pg.boxes.lastIndexWhere(
                (r) => p.dx >= r.left && p.dx <= r.right && p.dy >= r.top && p.dy <= r.bottom);
            if (i >= 0) {
              setState(() {
                pg.boxes = [...pg.boxes]..removeAt(i);
                _out = null;
              });
            }
          },
          onPanStart: (d) => setState(() => _dragStart = _dragNow = toImage(d.localPosition)),
          onPanUpdate: (d) => setState(() => _dragNow = toImage(d.localPosition)),
          onPanEnd: (_) => setState(() {
            final a = _dragStart, b = _dragNow;
            _dragStart = _dragNow = null;
            if (a == null || b == null) return;
            final r = _box(a, b);
            if (r.right - r.left < 4 || r.bottom - r.top < 4) return;
            pg.boxes = [...pg.boxes, r];
            _out = null;
          }),
          child: Stack(children: [
            Positioned.fill(child: Image.memory(pg.jpg, fit: BoxFit.fill, gaplessPlayback: true)),
            for (final r in pg.boxes) rect(r),
            if (a != null && b != null) rect(_box(a, b), draft: true),
          ]),
        );
      }),
    );
  }

  static PixelBox _box(Offset a, Offset b) => (
        left: math.min(a.dx, b.dx),
        top: math.min(a.dy, b.dy),
        right: math.max(a.dx, b.dx),
        bottom: math.max(a.dy, b.dy),
      );
}
