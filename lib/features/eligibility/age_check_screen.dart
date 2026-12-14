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
      appBar: AppBar(title: TitleWithSubtitle(l.toolAge, exam?.name ?? l.toolAgeSub)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (presetRule != null)
          Card(
            child: ListTile(
              title: Text('${l.cutoffDate}: ${fmt(presetRule.cutoff)}'),
              subtitle: Text([
                if (presetRule.label != null) presetRule.label!,
                if (presetRule.bornNotBefore != null) l.bornFrom(fmt(presetRule.bornNotBefore!)),
                if (presetRule.bornNotAfter != null) l.bornUntil(fmt(presetRule.bornNotAfter!)),
              ].join('\n')),
            ),
          )
        else ...[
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
              decoration: InputDecoration(labelText: l.cutoffDate, border: const OutlineInputBorder()),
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
            padding: const EdgeInsets.only(top: 4),
            child: Text(l.maxAgeHelp, style: theme.textTheme.bodySmall),
          ),
        ],
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: categoryField.options.contains(category) ? category : null,
          decoration: InputDecoration(labelText: l.fCategory, border: const OutlineInputBorder()),
          items: [for (final o in categoryField.options) DropdownMenuItem(value: o, child: Text(l.option(o)))],
          onChanged: (v) => setState(() => _category = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.fPwd),
          value: pwd,
          onChanged: (v) => setState(() => _pwd = v),
        ),
        if (rule.dependsOnGender)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.ageFemale),
            value: female,
            onChanged: (v) => setState(() => _female = v),
          ),
        if (rule.domicile != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.ageDomicile(rule.domicile!)),
            subtitle: Text(l.ageDomicileHelp),
            value: domiciled,
            onChanged: (v) => setState(() => _domiciled = v),
          ),
        const SizedBox(height: 8),
        if (result == null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.cake_outlined),
              title: Text(l.ageNoDob),
              trailing: TextButton(onPressed: () => context.go('/profile/section/0'), child: Text(l.openProfile)),
            ),
          )
        else
          _ResultCard(result: result, cutoff: rule.cutoff, fmt: fmt),
        if (profile['exServiceman'] == 'Yes')
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l.exServicemanNote, style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: 16),
        Text(l.ageDisclaimer, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
      ]),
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
    return Card(
      color: ok ? AppColors.successSoft : theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(ok ? Icons.check_circle : Icons.cancel, color: ok ? AppColors.success : theme.colorScheme.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                switch (result.verdict) {
                  AgeVerdict.eligible => l.ageEligible,
                  AgeVerdict.tooYoung => l.ageTooYoung,
                  AgeVerdict.tooOld => l.ageTooOld,
                },
                style: theme.textTheme.titleMedium,
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Text(l.ageOnDate(fmt(cutoff), a.years, a.months, a.days)),
          if (result.earliestDob != null) Text(l.bornFrom(fmt(result.earliestDob!))),
          if (result.latestDob != null) Text(l.bornUntil(fmt(result.latestDob!))),
          if (result.relaxationYears > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l.relaxationApplied(result.relaxationYears), style: theme.textTheme.bodySmall),
            ),
        ]),
      ),
    );
  }
}
