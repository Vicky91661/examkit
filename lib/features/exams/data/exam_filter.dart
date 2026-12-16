/// Search and filters for the Exams tab. Pure functions, so they are tested
/// without the UI.
library;

import '../../eligibility/age_rules.dart';
import '../../goals/data/goals.dart';
import 'exam_spec.dart';

/// How the student's date of birth compares with an exam's age limits.
enum AgeFit { fits, tooYoung, tooOld, unknown }

/// [AgeFit.unknown] when the exam has no age rule or the profile has no date
/// of birth. Uses the same category, PwD, gender and domicile relaxations as
/// the age checker.
AgeFit ageFitFor(ExamSpec exam, Map<String, String> profile) {
  final rule = exam.ageRule;
  final dob = DateTime.tryParse(profile['dob'] ?? '');
  if (rule == null || dob == null) return AgeFit.unknown;
  // As the age checker: only a domicile state counts for relaxations.
  final home = (profile['domicileState'] ?? '').trim().toLowerCase();
  final r = checkAge(
    dob,
    rule,
    category: profile['category'],
    pwd: profile['pwd'] == 'Yes',
    female: profile['gender'] == 'Female',
    domiciled: rule.domicile == null || home.isEmpty || home == rule.domicile!.toLowerCase(),
  );
  return switch (r.verdict) {
    AgeVerdict.eligible => AgeFit.fits,
    AgeVerdict.tooYoung => AgeFit.tooYoung,
    AgeVerdict.tooOld => AgeFit.tooOld,
  };
}

class ExamFilter {
  const ExamFilter({
    this.query = '',
    this.state,
    this.group,
    this.myGoals = false,
    this.ageFits = false,
    this.withSizes = false,
  });

  final String query;

  /// null = every exam, '' = all-India exams only, otherwise that state's
  /// exams together with the all-India ones.
  final String? state;

  /// A catalog group ("Banking", "Teaching"...); null = all.
  final String? group;

  /// Only exams the student follows through their goals.
  final bool myGoals;

  /// Hide exams the student is too young or too old for.
  final bool ageFits;

  /// Only exams with ready-made photo/signature sizes.
  final bool withSizes;

  /// Filters besides the search text (the state picked from the profile
  /// counts too).
  int get activeCount =>
      (state != null ? 1 : 0) + (group != null ? 1 : 0) + (myGoals ? 1 : 0) + (ageFits ? 1 : 0) + (withSizes ? 1 : 0);

  bool get isActive => query.trim().isNotEmpty || activeCount > 0;
}

/// Every word of [query] appears in the exam's name, body, state, group or
/// id, in any order: "bihar police", "ssc cgl", "upessc tgt".
bool matchesQuery(ExamSpec e, String query) {
  final words = query.toLowerCase().split(RegExp(r'[\s,]+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return true;
  final hay = [e.name, e.body, e.state ?? '', e.group, e.id.replaceAll('-', ' ')].join(' ').toLowerCase();
  // "teacher" should also find the Teaching group and "teach" both.
  return words.every((w) => hay.contains(w) || (w.length > 5 && hay.contains(w.substring(0, w.length - 2))));
}

/// [goalIds]: the exam ids the student's goals follow (see [goalExamIds]).
List<ExamSpec> filterExams(
  List<ExamSpec> exams,
  ExamFilter f, {
  Map<String, String> profile = const {},
  Set<String> goalIds = const {},
}) =>
    [
      for (final e in exams)
        if (switch (f.state) {
              null => true,
              '' => e.state == null,
              final s => e.state == s || e.state == null,
            } &&
            (f.group == null || e.group == f.group) &&
            (!f.myGoals || goalIds.contains(e.id)) &&
            (!f.withSizes || e.uploads.isNotEmpty) &&
            (!f.ageFits || switch (ageFitFor(e, profile)) { AgeFit.tooYoung || AgeFit.tooOld => false, _ => true }) &&
            matchesQuery(e, f.query))
          e,
    ];
