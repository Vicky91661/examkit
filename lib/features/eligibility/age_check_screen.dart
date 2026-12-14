import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../exams/data/exam_repository.dart';
import '../profile/data/profile_repository.dart';
import '../profile/data/profile_schema.dart';
import 'age_rules.dart';
import '../../shared/widgets.dart';
import '../../app/theme.dart';
import '../../shared/design.dart';

/// Age eligibility from the profile's date of birth, category and PwD
/// status. With [examId], uses that exam's preset; otherwise the student
/// types the cutoff date and age range from the notification.
class AgeCheckScreen extends ConsumerStatefulWidget {
  const AgeCheckScreen({super.key, this.examId});
  final String? examId;

  @override
  ConsumerState<AgeCheckScreen> createState() => _AgeCheckScreenState();
}

class _AgeCheckScreenState extends ConsumerState<AgeCheckScreen> {
  DateTime _cutoff = DateTime(DateTime.now().year + 1, 8, 1);
  final _min = TextEditingController(text: '21');
  final _max = TextEditingController(text: '32');
  String? _category;
  bool? _pwd;
  bool? _female;
  bool? _domiciled;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    String fmt(DateTime d) => DateFormat('d MMM yyyy', lang).format(d);
    final profile = ref.watch(profileProvider).value ?? const <String, String>{};
    final exam = widget.examId == null ? null : ref.watch(examByIdProvider(widget.examId!)).value;
    final dob = DateTime.tryParse(profile['dob'] ?? '');
    final category = _category ?? profile['category'];
    final pwd = _pwd ?? profile['pwd'] == 'Yes';
    final categoryField = profileFieldByKey('category')!;

    final presetRule = exam?.ageRule;
    final rule = presetRule ??
        AgeRule.fromAges(cutoff: _cutoff, minAge: int.tryParse(_min.text), maxAge: int.tryParse(_max.text));
    final female = _female ?? profile['gender'] == 'Female';
    final home = (profile['domicileState'] ?? '').trim().toLowerCase();
    final domiciled = _domiciled ??
        (rule.domicile == null || home.isEmpty || home == rule.domicile!.toLowerCase());
    final result = dob == null
        ? null
        : checkAge(dob, rule, category: category, pwd: pwd, female: female, domiciled: domiciled);

    return Scaffold(
      appBar: AppBar(
        // Square while the navy result continues below it.
        shape: const RoundedRectangleBorder(),
        title: TitleWithSubtitle(l.toolAge, exam?.name ?? l.toolAgeSub),
      ),
      body: SeamlessTop(
        child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          HeaderBand(children: [
            if (result == null)
              _NoDob(onOpen: () => context.go('/profile/section/0'))
            else
              _ResultCard(result: result, cutoff: rule.cutoff, fmt: fmt),
          ]),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SectionHeader(l.cutoffDate),
              if (presetRule != null)
                Card(
                  child: RowTile(
                    leading: const TintTile(Icons.event_outlined, tint: Tint.indigo),
                    title: fmt(presetRule.cutoff),
                    subtitle: [
                      if (presetRule.label != null) presetRule.label!,
                      if (presetRule.bornNotBefore != null) l.bornFrom(fmt(presetRule.bornNotBefore!)),
                      if (presetRule.bornNotAfter != null) l.bornUntil(fmt(presetRule.bornNotAfter!)),
                    ].join('\n'),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      InkWell(
                        onTap: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _cutoff,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (d != null) setState(() => _cutoff = d);
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: l.cutoffDate,
                            border: const OutlineInputBorder(),
                            suffixIcon: const Icon(Icons.event_outlined),
                          ),
                          child: Text(fmt(_cutoff)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _number(_min, l.minAgeLabel)),
                        const SizedBox(width: 12),
                        Expanded(child: _number(_max, l.maxAgeLabel)),
                      ]),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(l.maxAgeHelp,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ),
                    ]),
                  ),
                ),
              SectionHeader(l.fCategory),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final o in categoryField.options)
                  ChoiceChip(
                    label: Text(l.option(o)),
                    selected: category == o,
                    onSelected: (_) => setState(() => _category = o),
                  ),
              ]),
              const SizedBox(height: 12),
              Card(
                child: Column(children: [
                  SwitchListTile(
                    title: Text(l.fPwd),
                    value: pwd,
                    onChanged: (v) => setState(() => _pwd = v),
                  ),
                  if (rule.dependsOnGender)
                    SwitchListTile(
                      title: Text(l.ageFemale),
                      value: female,
                      onChanged: (v) => setState(() => _female = v),
                    ),
                  if (rule.domicile != null)
                    SwitchListTile(
                      title: Text(l.ageDomicile(rule.domicile!)),
                      subtitle: Text(l.ageDomicileHelp),
                      value: domiciled,
                      onChanged: (v) => setState(() => _domiciled = v),
                    ),
                ]),
              ),
              if (profile['exServiceman'] == 'Yes') ...[
                const SizedBox(height: 12),
                NoteBox(icon: Icons.military_tech_outlined, text: l.exServicemanNote, tint: Tint.blue),
              ],
              const SizedBox(height: 16),
              Text(l.ageDisclaimer, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _number(TextEditingController c, String label) => TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onChanged: (_) => setState(() {}),
      );
}

/// The verdict on the navy header: eligible or not, and the exact age.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.cutoff, required this.fmt});
  final AgeResult result;
  final DateTime cutoff;
  final String Function(DateTime) fmt;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final ok = result.verdict == AgeVerdict.eligible;
    final a = result.age;
    const muted = Color(0xFFB9C6E4);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.navyCard, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
              switch (result.verdict) {
                AgeVerdict.eligible => l.ageEligible,
                AgeVerdict.tooYoung => l.ageTooYoung,
                AgeVerdict.tooOld => l.ageTooOld,
              },
              style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
          ),
          Icon(ok ? Icons.check_circle : Icons.cancel, color: ok ? const Color(0xFF6EE7A8) : const Color(0xFFFF8A80)),
        ]),
        const SizedBox(height: 6),
        Text(l.ageOnDate(fmt(cutoff), a.years, a.months, a.days),
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white)),
        if (result.earliestDob != null)
          Text(l.bornFrom(fmt(result.earliestDob!)), style: monoText(context, color: muted)),
        if (result.latestDob != null) Text(l.bornUntil(fmt(result.latestDob!)), style: monoText(context, color: muted)),
        if (result.relaxationYears > 0) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.amber, borderRadius: BorderRadius.circular(999)),
            child: Text(l.relaxationApplied(result.relaxationYears),
                style: theme.textTheme.labelMedium?.copyWith(color: AppColors.navyDeep)),
          ),
        ],
      ]),
    );
  }
}

/// No date of birth yet: point to the profile.
class _NoDob extends StatelessWidget {
  const _NoDob({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.navyCard, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Row(children: [
        const Icon(Icons.cake_outlined, color: AppColors.amber),
        const SizedBox(width: 12),
        Expanded(
          child: Text(l.ageNoDob, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white)),
        ),
        const SizedBox(width: 8),
        HeaderPillButton(icon: Icons.person_outline, label: l.openProfile, amber: true, onPressed: onOpen),
      ]),
    );
  }
}
