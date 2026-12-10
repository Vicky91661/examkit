/// Age eligibility for exam forms.
///
/// Notifications phrase limits differently ("must not have attained 32",
/// "20–30 years, both inclusive"), but they all reduce to a window of birth
/// dates for the unreserved category. Relaxation moves the earliest allowed
/// birth date back by N years. Everything here works on those bounds.
library;

/// Years added to the upper age limit, central government norms.
const defaultRelaxation = <String, int>{
  'SC': 5,
  'ST': 5,
  'OBC (NCL)': 3,
};

/// Added for persons with benchmark disability, on top of category relaxation.
const defaultPwdRelaxation = 10;

class AgeRule {
  const AgeRule({
    required this.cutoff,
    required this.bornNotBefore,
    required this.bornNotAfter,
    this.relaxation = defaultRelaxation,
    this.pwdRelaxation = defaultPwdRelaxation,
    this.label,
    this.domicile,
    this.maxRelaxation,
  });

  /// Date on which age is counted.
  final DateTime cutoff;

  /// Unreserved category: earliest and latest allowed date of birth (inclusive).
  final DateTime? bornNotBefore;
  final DateTime? bornNotAfter;
  /// Years added to the upper limit, keyed by profile category. A key ending
  /// in `|F` (e.g. `General (UR)|F`) applies to women instead of the plain key;
  /// many state police notices set different limits for women.
  final Map<String, int> relaxation;
  final int pwdRelaxation;

  /// State exams: relaxation (category, women, PwD) applies only to candidates
  /// domiciled in this state; everyone else gets the unreserved limits.
  final String? domicile;

  /// Ceiling on the total relaxation from all grounds together, when the
  /// notification sets one (e.g. MPPSC: "never above 45" with a 40 base → 5).
  final int? maxRelaxation;

  /// True when the limits differ for women, so the UI should ask.
  bool get dependsOnGender => relaxation.keys.any((k) => k.endsWith('|F'));

  /// e.g. "2027 cycle (assumed)".
  final String? label;

  /// From an age range as Indian notifications use it: "20–30 years" means
  /// the candidate has turned [minAge] but has not yet turned [maxAge] on
  /// [cutoff]. (IBPS PO 2025, age on 01.08.2025: born 02.08.1995–01.08.2005.)
  factory AgeRule.fromAges({required DateTime cutoff, int? minAge, int? maxAge}) => AgeRule(
        cutoff: cutoff,
        bornNotAfter: minAge == null ? null : _addYears(cutoff, -minAge),
        bornNotBefore: maxAge == null ? null : _addYears(cutoff, -maxAge).add(const Duration(days: 1)),
      );

  /// Preset JSON: `{"cutoff":"2027-08-01","bornNotBefore":"1995-08-02",
  /// "bornNotAfter":"2006-08-01","relaxation":{"SC":5},"pwd":10,"label":"…"}`.
  factory AgeRule.fromJson(Map<String, dynamic> j) => AgeRule(
        cutoff: DateTime.parse(j['cutoff'] as String),
        bornNotBefore: _date(j['bornNotBefore']),
        bornNotAfter: _date(j['bornNotAfter']),
        relaxation: (j['relaxation'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as int)) ??
            defaultRelaxation,
        pwdRelaxation: j['pwd'] as int? ?? defaultPwdRelaxation,
        label: j['label'] as String?,
        domicile: j['domicile'] as String?,
        maxRelaxation: j['maxRelax'] as int?,
      );

  static DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String);
}

/// Completed years, months and days between [dob] and [on].
({int years, int months, int days}) ageOn(DateTime dob, DateTime on) {
  var years = on.year - dob.year;
  var months = on.month - dob.month;
  var days = on.day - dob.day;
  if (days < 0) {
    months--;
    days += DateTime(on.year, on.month, 0).day; // days in the previous month
  }
  if (months < 0) {
    years--;
    months += 12;
  }
  return (years: years, months: months, days: days);
}

enum AgeVerdict { eligible, tooYoung, tooOld }

class AgeResult {
  const AgeResult({
    required this.verdict,
    required this.age,
    required this.relaxationYears,
    this.earliestDob,
    this.latestDob,
  });

  final AgeVerdict verdict;
  final ({int years, int months, int days}) age;

  /// Extra years allowed for this candidate's category, PwD status etc.
  final int relaxationYears;

  /// Allowed window for this candidate after relaxation (inclusive).
  final DateTime? earliestDob;
  final DateTime? latestDob;
}

AgeResult checkAge(
  DateTime dob,
  AgeRule rule, {
  String? category,
  bool pwd = false,
  bool female = false,
  bool domiciled = true,
}) {
  // State exams give no age relaxation of any kind to other states' candidates.
  final base = (female ? rule.relaxation['$category|F'] : null) ?? rule.relaxation[category] ?? 0;
  final total = domiciled ? base + (pwd ? rule.pwdRelaxation : 0) : 0;
  final cap = rule.maxRelaxation;
  final relax = cap != null && total > cap ? cap : total;
  final earliest = rule.bornNotBefore == null ? null : _addYears(rule.bornNotBefore!, -relax);
  final latest = rule.bornNotAfter;
  final d = DateTime(dob.year, dob.month, dob.day);
  final verdict = latest != null && d.isAfter(latest)
      ? AgeVerdict.tooYoung
      : earliest != null && d.isBefore(earliest)
          ? AgeVerdict.tooOld
          : AgeVerdict.eligible;
  return AgeResult(
    verdict: verdict,
    age: ageOn(d, rule.cutoff),
    relaxationYears: relax,
    earliestDob: earliest,
    latestDob: latest,
  );
}

/// Same day and month [years] later (29 Feb → 28 Feb in common years).
DateTime _addYears(DateTime d, int years) {
  final y = d.year + years;
  final lastDay = DateTime(y, d.month + 1, 0).day;
  return DateTime(y, d.month, d.day > lastDay ? lastDay : d.day);
}
