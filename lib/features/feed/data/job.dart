/// Latest jobs: recruitment notices with what a student needs to decide and
/// apply (design doc, "Latest jobs"). Every value comes from the body's own
/// notice; [JobInfo.applyUrl] opens the official form in the portal browser.
library;

import '../../eligibility/age_rules.dart';
import '../../tracker/data/application.dart';
import 'notice.dart';

/// Education levels, lowest first, as profile key prefixes.
const qualificationLevels = ['c10', 'c12', 'ug', 'pg'];

/// Kind of appointment the notice offers.
enum JobType { permanent, contract, apprentice }

class JobInfo {
  const JobInfo({
    required this.org,
    this.posts,
    this.applyFrom,
    this.applyUrl,
    this.fee,
    this.qualification,
    this.age,
    this.state,
    this.otr = false,
    this.goals = const [],
    this.advtNo,
    this.type,
    this.pay,
  });

  /// Recruiting body, e.g. "UP Police Recruitment and Promotion Board".
  final String org;

  /// Number of vacancies, when the notice gives one total.
  final int? posts;
  final DateTime? applyFrom;

  /// The official page where the application starts (HTTPS).
  final String? applyUrl;

  /// Fee by category, as one line from the notice.
  final String? fee;

  /// Minimum level: one of [qualificationLevels].
  final String? qualification;

  /// Age limits, for jobs whose exam has no preset (a preset's rule wins).
  final AgeRule? age;

  /// State of a state-level job; null for all-India jobs.
  final String? state;

  /// The notice requires One Time Registration before applying.
  final bool otr;

  /// Goal ids (see Goal in goals.dart) the job is for, e.g. police, banking.
  final List<String> goals;

  /// Advertisement number as printed, e.g. "CEN 08/2026".
  final String? advtNo;

  /// Permanent, contract or apprenticeship; null when the notice doesn't say.
  final JobType? type;

  /// Pay as one line from the notice, e.g. "Level 6 (Rs 35,400–1,12,400)".
  final String? pay;

  factory JobInfo.fromJson(Map<String, dynamic> j, String id) {
    final url = j['applyUrl'] as String?;
    if (url != null && Uri.tryParse(url)?.scheme != 'https') throw FormatException('$id: applyUrl must be https');
    final q = j['qualification'] as String?;
    if (q != null && !qualificationLevels.contains(q)) throw FormatException('$id: unknown qualification $q');
    return JobInfo(
      org: j['org'] as String,
      posts: (j['posts'] as num?)?.toInt(),
      applyFrom: j['applyFrom'] == null ? null : DateTime.parse(j['applyFrom'] as String),
      applyUrl: url,
      fee: j['fee'] as String?,
      qualification: q,
      age: j['age'] == null ? null : AgeRule.fromJson(j['age'] as Map<String, dynamic>),
      state: j['state'] as String?,
      otr: j['otr'] as bool? ?? false,
      goals: [...?(j['goals'] as List<dynamic>?)?.cast<String>()],
      advtNo: j['advtNo'] as String?,
      // A type this version doesn't know is left out, not an error.
      type: JobType.values.asNameMap()[j['type']],
      pay: j['pay'] as String?,
    );
  }
}

enum JobStatus { upcoming, open, closed }

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Open from [JobInfo.applyFrom] through the last date, both included.
JobStatus jobStatus(Notice n, DateTime now) {
  final today = _day(now);
  final from = n.job?.applyFrom;
  final last = n.dates[KeyDate.lastDate];
  if (from != null && today.isBefore(_day(from))) return JobStatus.upcoming;
  if (last != null && today.isAfter(_day(last))) return JobStatus.closed;
  return JobStatus.open;
}

/// Days left to apply, counting today; null without a last date.
int? daysLeft(Notice n, DateTime now) {
  final last = n.dates[KeyDate.lastDate];
  return last == null ? null : _day(last).difference(_day(now)).inDays;
}

/// The jobs in [notices] that can still be applied for, soonest deadline
/// first (upcoming ones by opening date, after the open ones).
List<Notice> currentJobs(List<Notice> notices, DateTime now) {
  final out = [
    for (final n in notices)
      if (n.job != null && jobStatus(n, now) != JobStatus.closed) n,
  ];
  DateTime key(Notice n) =>
      (jobStatus(n, now) == JobStatus.upcoming ? n.job!.applyFrom : n.dates[KeyDate.lastDate]) ?? DateTime(9999);
  out.sort((a, b) {
    final sa = jobStatus(a, now).index, sb = jobStatus(b, now).index;
    if (sa != sb) return sb.compareTo(sa); // open (1) before upcoming (0)
    return key(a).compareTo(key(b));
  });
  return out;
}

/// The highest level the profile has anything filled for, or null.
String? highestLevel(Map<String, String> p) {
  bool has(String level) => ['Degree', 'University', 'Year', 'Percent', 'Board', 'Roll', 'Stream']
      .any((a) => (p['$level$a'] ?? '').trim().isNotEmpty);
  for (final level in qualificationLevels.reversed) {
    if (has(level)) return level;
  }
  return null;
}

enum Fit {
  /// Age and qualification both fit, as far as the profile shows.
  likely,
  tooYoung,
  tooOld,
  qualification,

  /// The age can't be checked without a date of birth.
  needDob,

  /// The notice gives nothing ExamKit can check.
  unknown,
}

/// A hint, never a verdict: the student confirms in the notice.
Fit jobFit(Notice n, Map<String, String> profile, {AgeRule? presetAge}) {
  final job = n.job;
  if (job == null) return Fit.unknown;
  final rule = presetAge ?? job.age;
  final need = job.qualification;
  if (need != null) {
    final have = highestLevel(profile);
    if (have != null && qualificationLevels.indexOf(have) < qualificationLevels.indexOf(need)) {
      return Fit.qualification;
    }
  }
  if (rule != null) {
    final dob = DateTime.tryParse(profile['dob'] ?? '');
    if (dob == null) return Fit.needDob;
    final home = (profile['domicileState'] ?? '').trim().toLowerCase();
    final r = checkAge(
      dob,
      rule,
      category: profile['category'],
      pwd: profile['pwd'] == 'Yes',
      female: profile['gender'] == 'Female',
      domiciled: rule.domicile == null || home.isEmpty || home == rule.domicile!.toLowerCase(),
    );
    if (r.verdict == AgeVerdict.tooYoung) return Fit.tooYoung;
    if (r.verdict == AgeVerdict.tooOld) return Fit.tooOld;
  }
  if (rule == null && need == null) return Fit.unknown;
  return Fit.likely;
}

/// Profile fields almost every application form asks for, checked before
/// opening the form so the fill has them.
const coreApplyFields = [
  'fullName',
  'dob',
  'gender',
  'category',
  'fatherName',
  'motherName',
  'mobile',
  'email',
  'addrLine1',
  'district',
  'state',
  'pin',
  'c10Board',
  'c10Year',
];

List<String> missingForApply(Map<String, String> profile) =>
    [for (final k in coreApplyFields) if ((profile[k] ?? '').trim().isEmpty) k];
