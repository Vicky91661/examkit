import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/imaging/signature.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';

/// Sign with a finger; get a trimmed signature as a transparent PNG or a JPG
/// on white, keep it as the Vault signature, or resize it for a form.
class SignatureScreen extends ConsumerStatefulWidget {
  const SignatureScreen({super.key});

  @override
  ConsumerState<SignatureScreen> createState() => _SignatureScreenState();
}

const _inks = [Color(0xFF111111), Color(0xFF0B3D91)];
const _penWidth = 3.2;

class _SignatureScreenState extends ConsumerState<SignatureScreen> {
  final SignatureStrokes _strokes = [];
  Color _ink = _inks.first;
  bool _transparent = true;
  bool _busy = false;
  Size _pad = Size.zero;
  File? _out;
  Uint8List? _bytes;

  void _changed() => setState(() { _out = null; _bytes = null; });

  Future<void> _make() async {
    final l = context.l10n;
    if (_strokes.isEmpty) return showSnack(context, l.sigEmpty);
    setState(() => _busy = true);
    try {
      final bytes = await exportSignature(_strokes, _pad, ink: _ink, width: _penWidth, transparent: _transparent);
      final f = await AppFiles.saveExport(
          'signatures', 'Signature_${DateTime.now().millisecondsSinceEpoch}.${_transparent ? 'png' : 'jpg'}', bytes);
      if (mounted) setState(() { _out = f; _bytes = bytes; });
    } catch (e) {
      if (mounted) showSnack(context, e is StateError ? l.sigEmpty : l.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveToVault() async {
    final bytes = _bytes;
    if (bytes == null) return;
    await ref.read(vaultProvider.notifier).add(DocType.signature, bytes, _transparent ? '.png' : '.jpg');
    if (mounted) showSnack(context, context.l10n.docSaved(context.l10n.docLabel(DocType.signature)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: TitleWithSubtitle(l.toolSignature, l.toolSignatureSub)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(l.sigHint, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AspectRatio(
          aspectRatio: 2.4,
          child: LayoutBuilder(builder: (context, box) {
            _pad = box.biggest;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: theme.colorScheme.outlineVariant, width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(children: [
                  // A guide line to sign on, not part of the export.
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: box.maxHeight * 0.28,
                    child: Container(height: 1, color: Colors.black12),
                  ),
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (d) => setState(() {
                        _strokes.add([d.localPosition]);
                        _out = null;
                      }),
                      onPanUpdate: (d) => setState(() => _strokes.last.add(d.localPosition)),
                      child: CustomPaint(painter: _PadPainter(_strokes, _ink)),
                    ),
                  ),
                ]),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        Row(children: [
          SmallPillButton(
            icon: Icons.undo,
            label: l.sigUndo,
            onPressed: _strokes.isEmpty ? null : () { _strokes.removeLast(); _changed(); },
          ),
          const SizedBox(width: 8),
          SmallPillButton(
            icon: Icons.delete_outline,
            label: l.sigClear,
            onPressed: _strokes.isEmpty ? null : () { _strokes.clear(); _changed(); },
          ),
          const Spacer(),
          Text(l.sigInk, style: theme.textTheme.labelLarge),
          const SizedBox(width: 8),
          for (final c in _inks)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Semantics(
                label: c == _inks.first ? l.sigInkBlack : l.sigInkBlue,
                selected: _ink == c,
                button: true,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () { _ink = c; _changed(); },
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _ink == c ? theme.colorScheme.primary : Colors.transparent,
                        width: 3,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: Text(l.sigTransparent),
            value: _transparent,
            onChanged: (v) { _transparent = v; _changed(); },
          ),
        ),
        const SizedBox(height: 16),
        BusyButton(label: l.sigMake, busy: _busy, icon: Icons.draw_outlined, onPressed: _make),
        const SizedBox(height: 16),
        NoteBox(icon: Icons.info_outline, text: l.sigNote),
        if (_out != null && _bytes != null) ...[
          const SizedBox(height: 16),
          OutputCard(file: _out!, title: l.sigReady, preview: _bytes),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
              onPressed: _saveToVault,
              icon: const Icon(Icons.inventory_2_outlined),
              label: Text(l.sigSaveVault),
            ),
            OutlinedButton.icon(
              onPressed: () => context.push('/tools/resize', extra: _bytes),
              icon: const Icon(Icons.photo_size_select_large),
              label: Text(l.sigResize),
            ),
          ]),
        ],
      ]),
    );
  }
}

class _PadPainter extends CustomPainter {
  _PadPainter(this.strokes, this.ink);
  final SignatureStrokes strokes;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) => paintSignature(canvas, strokes, ink, _penWidth);

  // Strokes are edited in place, so always repaint.
  @override
  bool shouldRepaint(_PadPainter old) => true;
}
