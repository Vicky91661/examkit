import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../../app/theme.dart';
import '../../../core/pdf/pdf_sign.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';

/// Put the student's signature on one or more pages of a PDF (a form,
/// declaration or undertaking), placed and sized by hand.
class SignPdfScreen extends ConsumerStatefulWidget {
  const SignPdfScreen({super.key, this.initial});
  final InputFile? initial;

  @override
  ConsumerState<SignPdfScreen> createState() => _SignPdfScreenState();
}

const _defaultSpot = (x: 0.6, y: 0.82, w: 0.28);

/// [inkPreview] off the UI thread. Top level on purpose: a closure made
/// inside a State method can carry the State, which can't be sent to
/// another isolate.
Future<Uint8List> _inkPreviewInBackground(Uint8List sig) => Isolate.run(() => inkPreview(sig));

class _SignPdfScreenState extends ConsumerState<SignPdfScreen> {
  PdfDocument? _doc;
  Uint8List? _bytes;
  String _name = '';
  int _page = 0;
  final Map<int, SignSpot> _spots = {};
  Uint8List? _picked;
  double? _sigAspect; // height / width
  Uint8List? _ink; // the signature with see-through paper, for the preview
  Uint8List? _aspectOf;
  bool _busy = false;
  File? _out;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFile(widget.initial!));
    }
  }

  @override
  void dispose() {
    _doc?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final f = await pickPdf(context);
    if (f != null) await _openFile(f);
  }

  Future<void> _openFile(InputFile f) async {
    setState(() => _busy = true);
    try {
      final doc = await PdfDocument.openData(f.bytes, sourceName: 'signpdf-${DateTime.now().microsecondsSinceEpoch}');
      await _doc?.dispose();
      setState(() {
        _doc = doc;
        _bytes = f.bytes;
        _name = p.basenameWithoutExtension(f.name);
        _page = doc.pages.length - 1; // declarations are usually on the last page
        _spots.clear();
        _out = null;
      });
    } catch (_) {
      if (mounted) showSnack(context, context.l10n.couldNotOpenPdf);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickSignature() async {
    final r = await pickImage(context);
    if (r == null) return;
    setState(() {
      _picked = r.bytes;
      _out = null;
    });
  }

  /// Height / width of [sig] and its preview, made once per image.
  Future<void> _measure(Uint8List sig) async {
    if (identical(sig, _aspectOf)) return;
    _aspectOf = sig;
    _inkPreviewInBackground(sig).then((ink) {
      if (mounted && identical(sig, _aspectOf)) setState(() => _ink = ink);
    }, onError: (_) {});
    try {
      final buf = await ui.ImmutableBuffer.fromUint8List(sig);
      final desc = await ui.ImageDescriptor.encoded(buf);
      final aspect = desc.height / desc.width;
      desc.dispose();
      buf.dispose();
      if (mounted && identical(sig, _aspectOf)) setState(() => _sigAspect = aspect);
    } catch (_) {
      if (mounted) setState(() => _sigAspect = 0.4);
    }
  }

  Future<void> _save(Uint8List sig) async {
    final l = context.l10n;
    if (_spots.isEmpty) return showSnack(context, l.signPdfNothingPlaced);
    setState(() => _busy = true);
    try {
      final out = await signPdf(_bytes!, sig, {for (final e in _spots.entries) e.key: [e.value]});
      final f = await AppFiles.saveExport('pdf', '${AppFiles.safeName(_name)}_signed.pdf', out);
      if (mounted) setState(() => _out = f);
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
    final vaultSig = ref.watch(vaultBytesProvider(DocType.signature)).value;
    final sig = _picked ?? vaultSig;
    if (sig != null) _measure(sig);
    final doc = _doc;
    final openButton = OutlinedButton.icon(
      onPressed: _busy ? null : _open,
      icon: const Icon(Icons.upload_file_outlined),
      label: Text(doc == null ? l.openAPdf : l.openAnotherPdf),
    );
    final card = _signatureCard(context, sig, fromVault: _picked == null && vaultSig != null);
    if (doc == null) {
      return Scaffold(
        appBar: AppBar(title: TitleWithSubtitle(l.toolSignPdf, l.toolSignPdfSub)),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(l.signPdfHint, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          card,
          const SizedBox(height: 12),
          openButton,
          if (_busy) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
        ]),
      );
    }
    // The page sits outside the scrolling list, so dragging the signature
    // never scrolls the screen.
    return Scaffold(
      appBar: AppBar(
        // Square while the navy page bar continues below it.
        shape: const RoundedRectangleBorder(),
        title: TitleWithSubtitle(l.toolSignPdf, l.toolSignPdfSub),
      ),
      body: SeamlessTop(
        child: Column(children: [
        HeaderBand(children: [
          PageNavBar(
            label: l.signPdfPageOf(_page + 1, doc.pages.length),
            onPrev: _page > 0 ? () => setState(() => _page--) : null,
            onNext: _page < doc.pages.length - 1 ? () => setState(() => _page++) : null,
          ),
        ]),
        const SizedBox(height: 8),
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.45,
          child: Center(child: _pageView(doc, sig)),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            if (sig != null) _pageControls(context),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.signPdfSignedPages(_spots.length), textAlign: TextAlign.center, style: monoText(context)),
            ),
            if (_out != null) ...[
              const SizedBox(height: 12),
              OutputCard(file: _out!, title: l.signedPdf, note: l.signPdfNote),
            ],
            const SizedBox(height: 16),
            card,
            const SizedBox(height: 8),
            openButton,
          ]),
        ),
        ]),
      ),
      bottomNavigationBar: BottomBar(
        child: BusyButton(
          label: l.signPdfSave,
          busy: _busy,
          icon: Icons.save_outlined,
          onPressed: sig == null ? null : () => _save(sig),
        ),
      ),
    );
  }

  Widget _signatureCard(BuildContext context, Uint8List? sig, {required bool fromVault}) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (sig == null)
            Text(l.signPdfNoSignature)
          else
            Row(children: [
              Container(
                width: 120,
                height: 48,
                color: Colors.white,
                padding: const EdgeInsets.all(4),
                child: Image.memory(sig, fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(fromVault ? l.signPdfUsingVault : l.signPdfUsingPicked, style: theme.textTheme.bodySmall),
              ),
            ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            OutlinedButton.icon(
              onPressed: () => context.push('/tools/signature'),
              icon: const Icon(Icons.draw_outlined, size: 18),
              label: Text(l.signPdfDraw),
            ),
            OutlinedButton.icon(
              onPressed: _pickSignature,
              icon: const Icon(Icons.photo_outlined, size: 18),
              label: Text(l.signPdfPickImage),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _pageView(PdfDocument doc, Uint8List? sig) {
    final page = doc.pages[_page];
    final spot = _spots[_page];
    final aspect = _sigAspect ?? 0.4;
    return AspectRatio(
      aspectRatio: page.width / page.height,
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        return DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)),
          child: Stack(children: [
            Positioned.fill(
              child: PdfPageView(key: ValueKey(_page), document: doc, pageNumber: _page + 1, maximumDpi: 150),
            ),
            if (spot != null && sig != null)
              Positioned(
                left: spot.x * w,
                top: spot.y * h,
                width: spot.w * w,
                height: spot.w * w * aspect,
                child: GestureDetector(
                  onPanUpdate: (d) => setState(() {
                    final sh = spot.w * w * aspect / h;
                    _spots[_page] = (
                      x: (spot.x + d.delta.dx / w).clamp(0.0, 1 - spot.w),
                      y: (spot.y + d.delta.dy / h).clamp(0.0, (1 - sh).clamp(0.0, 1.0)),
                      w: spot.w,
                    );
                    _out = null;
                  }),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).colorScheme.primary, width: 1.5),
                    ),
                    child: _ink == null ? null : Image.memory(_ink!, fit: BoxFit.fill, gaplessPlayback: true),
                  ),
                ),
              ),
          ]),
        );
      }),
    );
  }

  Widget _pageControls(BuildContext context) {
    final l = context.l10n;
    final spot = _spots[_page];
    if (spot == null) {
      return FilledButton.tonalIcon(
        onPressed: () => setState(() {
          _spots[_page] = _defaultSpot;
          _out = null;
        }),
        icon: const Icon(Icons.draw_outlined),
        label: Text(l.signPdfPlaceHere),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l.signPdfDragHint, style: Theme.of(context).textTheme.bodySmall),
      Row(children: [
        Text(l.signPdfSize),
        Expanded(
          child: Slider(
            value: spot.w,
            min: 0.1,
            max: 0.6,
            onChanged: (v) => setState(() {
              _spots[_page] = (x: spot.x.clamp(0.0, 1 - v), y: spot.y, w: v);
              _out = null;
            }),
          ),
        ),
      ]),
      TextButton.icon(
        onPressed: () => setState(() {
          _spots.remove(_page);
          _out = null;
        }),
        icon: const Icon(Icons.delete_outline),
        label: Text(l.signPdfRemove),
      ),
    ]);
  }
}
