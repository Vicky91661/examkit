import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../data/profile_repository.dart';
import '../data/profile_schema.dart';

class ProfileSectionScreen extends ConsumerStatefulWidget {
  const ProfileSectionScreen({super.key, required this.sectionIndex});
  final int sectionIndex;

  @override
  ConsumerState<ProfileSectionScreen> createState() => _ProfileSectionScreenState();
}

class _ProfileSectionScreenState extends ConsumerState<ProfileSectionScreen> {
  final _controllers = <String, TextEditingController>{};
  final _choices = <String, String?>{};
  bool _loaded = false;
  bool _saving = false;

  ProfileSection get _section => profileSections[widget.sectionIndex];

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _init(Map<String, String> values) {
    if (_loaded) return;
    for (final f in _section.fields) {
      if (f.kind == FieldKind.choice) {
        final v = values[f.key];
        _choices[f.key] = f.options.contains(v) ? v : null;
      } else {
        _controllers[f.key] = TextEditingController(text: values[f.key] ?? '');
      }
    }
    _loaded = true;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final current = {...?ref.read(profileProvider).value};
    for (final f in _section.fields) {
      current[f.key] = f.kind == FieldKind.choice
          ? (_choices[f.key] ?? '')
          : _controllers[f.key]!.text;
    }
    await ref.read(profileProvider.notifier).saveAll(current);
    if (!mounted) return;
    showSnack(context, context.l10n.sectionSaved(context.l10n.sectionTitle(_section)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final values = ref.watch(profileProvider).value;
    if (values == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _init(values);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.sectionTitle(_section))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final f in _section.fields)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _field(f)),
          const SizedBox(height: 8),
          BusyButton(label: context.l10n.save, busy: _saving, onPressed: _save),
        ],
      ),
    );
  }

  Widget _field(ProfileField f) {
    final l = context.l10n;
    final decoration = InputDecoration(
      labelText: l.fieldLabel(f),
      helperText: l.fieldHint(f),
      border: const OutlineInputBorder(),
    );
    switch (f.kind) {
      case FieldKind.choice:
        return DropdownButtonFormField<String>(
          initialValue: _choices[f.key],
          decoration: decoration,
          items: [for (final o in f.options) DropdownMenuItem(value: o, child: Text(l.option(o)))],
          onChanged: (v) => setState(() => _choices[f.key] = v),
        );
      case FieldKind.date:
        final c = _controllers[f.key]!;
        final d = DateTime.tryParse(c.text);
        return InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: d ?? DateTime(2004),
              firstDate: DateTime(1960),
              lastDate: DateTime.now(),
            );
            if (picked != null) {
              setState(() => c.text = DateFormat('yyyy-MM-dd', 'en_US').format(picked));
            }
          },
          child: InputDecorator(
            decoration: decoration,
            child: Text(d == null
                ? l.tapToChoose
                : DateFormat('d MMMM yyyy', Localizations.localeOf(context).languageCode).format(d)),
          ),
        );
      case FieldKind.number:
      case FieldKind.phone:
        return TextField(
          controller: _controllers[f.key],
          decoration: decoration,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            if (f.key == 'aadhaarLast4') LengthLimitingTextInputFormatter(4),
            if (f.kind == FieldKind.phone) LengthLimitingTextInputFormatter(10),
          ],
        );
      case FieldKind.email:
        return TextField(
          controller: _controllers[f.key],
          decoration: decoration,
          keyboardType: TextInputType.emailAddress,
        );
      case FieldKind.text:
        return TextField(
          controller: _controllers[f.key],
          decoration: decoration,
          textCapitalization: TextCapitalization.words,
        );
    }
  }
}
