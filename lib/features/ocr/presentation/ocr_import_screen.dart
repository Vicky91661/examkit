import '../../../core/storage/file_kind.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/data/profile_schema.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/presentation/vault_screen.dart' show pickDocument;
import '../data/ocr_parse.dart';
import '../data/ocr_reader.dart';
import '../../../app/theme.dart';

extension on OcrDocKind {
  DocType get docType => switch (this) {
        OcrDocKind.aadhaar => DocType.aadhaar,
        OcrDocKind.class10 => DocType.class10,
        OcrDocKind.class12 => DocType.class12,
      };
}

OcrDocKind? ocrKindFor(DocType t) => switch (t) {
      DocType.aadhaar => OcrDocKind.aadhaar,
      DocType.class10 => OcrDocKind.class10,
      DocType.class12 => OcrDocKind.class12,
      _ => null,
    };

/// Arguments: read a Vault file straight away, or start by choosing.
class OcrImportArgs {
  const OcrImportArgs({this.kind, this.doc});
  final OcrDocKind? kind;
  final VaultDoc? doc;
}

/// Reads an Aadhaar card or marksheet on the phone and lets the student
/// confirm each value before it goes into the Master Profile.
class OcrImportScreen extends ConsumerStatefulWidget {
  const OcrImportScreen({super.key, this.args = const OcrImportArgs()});
  final OcrImportArgs args;

  @override
  ConsumerState<OcrImportScreen> createState() => _OcrImportScreenState();
}

class _Row {
  _Row(this.field, this.value, {required this.current}) : selected = current.isEmpty;
  final ProfileField field;
  String value;
  final String current;
  bool selected;
  bool get same => value.trim().toLowerCase() == current.trim().toLowerCase();
}

class _OcrImportScreenState extends ConsumerState<OcrImportScreen> {
  OcrDocKind? _kind;
  bool _busy = false;
  List<_Row>? _rows;
  List<String> _text = const [];

  /// A document picked here (not from the Vault), offered for saving.
  ({Uint8List bytes, String ext})? _picked;
  bool _saveToVault = true;

  @override
  void initState() {
    super.initState();
    _kind = widget.args.kind ?? (widget.args.doc == null ? null : ocrKindFor(widget.args.doc!.type));
    final doc = widget.args.doc;
    if (doc != null && _kind != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _readVault(doc));
    }
  }

  Future<void> _readVault(VaultDoc doc) async {
    setState(() => _busy = true);
    try {
      final bytes = await ref.read(vaultRepositoryProvider).read(doc);
      await _read(bytes, doc.ext, picked: false);
    } catch (e, st) {
      debugPrint('Vault read failed: $e\n$st');
      if (mounted) {
        setState(() => _busy = false);
        showSnack(context, context.l10n.somethingWrong);
      }
    }
  }

  Future<void> _pick() async {
    final picked = await pickDocument(context);
    if (picked == null || !mounted) return;
    setState(() => _busy = true);
    await _read(picked.bytes, picked.ext, picked: true);
    if (mounted) setState(() => _picked = picked);
  }

  Future<void> _read(Uint8List bytes, String ext, {required bool picked}) async {
    final l = context.l10n;
    try {
      final kind = fileKindOf(bytes);
      final isPdf = kind == FileKind.pdf || (kind == FileKind.unknown && ext.toLowerCase() == '.pdf');
      final text = isPdf
          ? await OcrReader.readPdf(bytes, askPassword: _askPassword)
          : await OcrReader.readImageBytes(bytes);
      final found = parseDocument(_kind!, text);
      final profile = await ref.read(profileProvider.future);
      final rows = <_Row>[];
      for (final f in allProfileFields) {
        final s = found.where((x) => x.key == f.key).firstOrNull;
        if (s != null) rows.add(_Row(f, s.value, current: profile[f.key] ?? ''));
      }
      if (!mounted) return;
      setState(() {
        _text = text;
        _rows = rows;
        _saveToVault = picked && !(ref.read(vaultProvider).value?.has(_kind!.docType) ?? false);
      });
    } on OcrLockedPdf {
      if (mounted) showSnack(context, l.ocrLockedPdf);
    } catch (e, st) {
      debugPrint('OCR failed (${bytes.length} bytes, $ext, ${fileKindOf(bytes)}): $e\n$st');
      if (mounted) showSnack(context, l.ocrFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPassword() async {
    final l = context.l10n;
    final pw = await askText(
      context,
      title: l.ocrPdfPassword,
      okLabel: l.portalOpen,
      help: l.ocrPdfPasswordHint,
      obscure: true,
    );
    return (pw == null || pw.isEmpty) ? null : pw;
  }

  Future<void> _save() async {
    final l = context.l10n;
    final chosen = _rows!.where((r) => r.selected && !r.same && r.value.trim().isNotEmpty).toList();
    final profile = {...await ref.read(profileProvider.future)};
    for (final r in chosen) {
      profile[r.field.key] = r.value.trim();
    }
    await ref.read(profileProvider.notifier).saveAll(profile);
    final picked = _picked;
    if (_saveToVault && picked != null) {
      await ref.read(vaultProvider.notifier).add(_kind!.docType, picked.bytes, picked.ext);
    }
    if (!mounted) return;
    showSnack(context, l.ocrSaved(chosen.length));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rows = _rows;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.ocrTitle),
        bottom: _busy
            ? const PreferredSize(preferredSize: Size.fromHeight(4), child: LinearProgressIndicator())
            : null,
      ),
      body: _busy
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l.ocrReading, textAlign: TextAlign.center),
              ),
            )
          : rows == null
              ? (_kind == null ? _chooseKind(context) : _chooseSource(context))
              : _review(context, rows),
      bottomNavigationBar: rows == null || rows.isEmpty || _busy
          ? null
          : BottomBar(
              child: Padding(
                padding: EdgeInsets.zero,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: rows.any((r) => r.selected && !r.same) || (_saveToVault && _picked != null)
                      ? _save
                      : null,
                  icon: const Icon(Icons.check),
                  label: Text(l.ocrAddToProfile(rows.where((r) => r.selected && !r.same).length)),
                ),
              ),
            ),
    );
  }

  Widget _privacyNote(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.lock_outline, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(context.l10n.ocrPrivacy, style: Theme.of(context).textTheme.bodySmall)),
      ]);

  Widget _chooseKind(BuildContext context) {
    final l = context.l10n;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.ocrChooseDoc, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      for (final (kind, icon) in [
        (OcrDocKind.aadhaar, Icons.badge_outlined),
        (OcrDocKind.class10, Icons.school_outlined),
        (OcrDocKind.class12, Icons.school),
      ])
        Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(l.docLabel(kind.docType)),
            subtitle: Text(kind == OcrDocKind.aadhaar ? l.ocrReadsAadhaar : l.ocrReadsMarksheet),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => setState(() => _kind = kind),
          ),
        ),
      const SizedBox(height: 16),
      _privacyNote(context),
    ]);
  }

  Widget _chooseSource(BuildContext context) {
    final l = context.l10n;
    final kind = _kind!;
    final inVault = ref.watch(vaultProvider).value?[kind.docType] ?? const <VaultDoc>[];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.docLabel(kind.docType), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(l.ocrPhotoTips, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 12),
      for (final (i, d) in inVault.indexed)
        Card(
          child: ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(l.ocrFromVault),
            subtitle: Text('${l.docFileN(i + 1)} · ${d.isPdf ? 'PDF' : 'JPG'}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _readVault(d),
          ),
        ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.add_a_photo_outlined),
          title: Text(l.ocrNewPhotoOrPdf),
          subtitle: Text(l.ocrNewPhotoOrPdfSub),
          trailing: const Icon(Icons.chevron_right),
          onTap: _pick,
        ),
      ),
      const SizedBox(height: 16),
      _privacyNote(context),
    ]);
  }

  Widget _review(BuildContext context, List<_Row> rows) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    String show(_Row r, String v) {
      if (r.field.kind != FieldKind.date || v.isEmpty) return v;
      final d = DateTime.tryParse(v);
      return d == null ? v : DateFormat('d MMM yyyy', lang).format(d);
    }

    if (rows.isEmpty) {
      return ListView(padding: const EdgeInsets.all(16), children: [
        Icon(Icons.search_off, size: 48, color: theme.colorScheme.outline),
        const SizedBox(height: 12),
        Text(l.ocrNothingFound, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        FilledButton.tonal(onPressed: () => setState(() => _rows = null), child: Text(l.ocrTryAgain)),
        if (_text.isNotEmpty) _rawText(context),
      ]);
    }
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      Text(l.ocrCheckEach, style: theme.textTheme.bodyMedium),
      const SizedBox(height: 8),
      for (final r in rows)
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 12, 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Checkbox(
                value: r.same || r.selected,
                onChanged: r.same ? null : (v) => setState(() => r.selected = v ?? false),
              ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SizedBox(height: 4),
                  Text(l.fieldLabel(r.field), style: theme.textTheme.labelMedium),
                  if (r.field.kind == FieldKind.date)
                    InkWell(
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: DateTime.tryParse(r.value) ?? DateTime(2000),
                          firstDate: DateTime(1950),
                          lastDate: DateTime.now(),
                        );
                        if (d != null) {
                          setState(() {
                            r.value = DateFormat('yyyy-MM-dd').format(d);
                            r.selected = true;
                          });
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(children: [
                          Text(show(r, r.value), style: theme.textTheme.bodyLarge),
                          const SizedBox(width: 8),
                          Icon(Icons.edit_calendar, size: 18, color: theme.colorScheme.primary),
                        ]),
                      ),
                    )
                  else
                    TextFormField(
                      initialValue: r.value,
                      style: theme.textTheme.bodyLarge,
                      decoration: const InputDecoration(isDense: true),
                      onChanged: (v) => setState(() {
                        r.value = v;
                        r.selected = true;
                      }),
                    ),
                  const SizedBox(height: 4),
                  if (r.same)
                    Text(l.ocrAlreadyInProfile, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.success))
                  else if (r.current.isNotEmpty)
                    Text(l.ocrReplaces(show(r, r.current)),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                ]),
              ),
            ]),
          ),
        ),
      if (_picked != null)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _saveToVault,
          onChanged: (v) => setState(() => _saveToVault = v ?? false),
          title: Text(l.ocrAlsoSaveToVault(l.docLabel(_kind!.docType))),
        ),
      const SizedBox(height: 8),
      _privacyNote(context),
      _rawText(context),
    ]);
  }

  Widget _rawText(BuildContext context) => ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(context.l10n.ocrShowText, style: Theme.of(context).textTheme.bodySmall),
        children: [
          SelectableText(maskIdNumbers(_text.join('\n')), style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}
