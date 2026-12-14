import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../core/imaging/convert.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';

/// Changes a photo's file format: HEIC/WebP/PNG to JPG, JPG to PNG or PDF,
/// and so on. The picker already turns HEIC into something readable.
class ConvertScreen extends StatefulWidget {
  const ConvertScreen({super.key});

  @override
  State<ConvertScreen> createState() => _ConvertScreenState();
}

class _ConvertScreenState extends State<ConvertScreen> {
  Uint8List? _src;
  String _name = 'photo';
  ImageFormat _to = ImageFormat.jpg;
  int _quality = 90;
  bool _busy = false;
  File? _out;

  Future<void> _pick() async {
    try {
      final picked = await pickImage(context);
      if (picked == null) return;
      setState(() {
        _src = picked.bytes;
        _name = 'photo_${DateTime.now().millisecondsSinceEpoch}';
        _out = null;
      });
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    }
  }

  Future<void> _convert() async {
    final src = _src;
    if (src == null) return;
    setState(() => _busy = true);
    try {
      final bytes = await convertImage(src, _to, quality: _quality);
      final f = await AppFiles.saveExport('converted', p.setExtension(_name, '.${_to.ext}'), bytes);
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
    final theme = Theme.of(context);
    final src = _src;
    return Scaffold(
      appBar: AppBar(title: TitleWithSubtitle(l.toolConvert, l.toolConvertSub)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (src == null)
          EmptyHint(icon: Icons.transform, text: l.toolConvertSub)
        else
          Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(src, width: 72, height: 72, fit: BoxFit.cover, cacheWidth: 200),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(l.convertSource(imageFormatName(src) ?? '?', AppFiles.sizeLabel(src.length)))),
          ]),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _pick,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(src == null ? l.pickPhoto : l.changePhoto),
        ),
        const SizedBox(height: 20),
        Text(l.convertTo, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in ImageFormat.values)
            ChoiceChip(
              label: Text(f.label),
              selected: _to == f,
              onSelected: (_) => setState(() { _to = f; _out = null; }),
            ),
        ]),
        if (!_to.keepsTransparency) ...[
          const SizedBox(height: 8),
          Text(l.convertNoTransparency, style: theme.textTheme.bodySmall),
        ],
        if (_to.lossy || _to == ImageFormat.pdf) ...[
          const SizedBox(height: 12),
          Text(l.convertQuality(_quality), style: theme.textTheme.titleSmall),
          Slider(
            value: _quality.toDouble(),
            min: 30,
            max: 100,
            divisions: 14,
            label: '$_quality',
            onChanged: (v) => setState(() { _quality = v.round(); _out = null; }),
          ),
        ],
        const SizedBox(height: 12),
        BusyButton(
          label: l.convertButton,
          busy: _busy,
          icon: Icons.transform,
          onPressed: src == null ? null : _convert,
        ),
        const SizedBox(height: 16),
        if (_out != null)
          OutputCard(
            file: _out!,
            title: l.convertReady,
            subtitle: '${_to.label} · ${AppFiles.sizeLabel(_out!.lengthSync())}',
          ),
      ]),
    );
  }
}
