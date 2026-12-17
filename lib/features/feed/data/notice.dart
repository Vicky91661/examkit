/// Exam notices: the notification feed (design doc v2, "Notifications:
/// new notification, last date, correction window, admit card release").
/// Published as JSON like the presets; every notice links to the official
/// document it was taken from.
library;

import 'dart:convert';

import '../../tracker/data/application.dart';
import 'job.dart';

enum NoticeKind { calendar, notification, dates, correction, admitCard, answerKey, result, other }

class Notice {
  const Notice({
    required this.id,
    required this.exam,
    required this.year,
    required this.kind,
    required this.title,
    required this.published,
    required this.sourceUrl,
    this.examId,
    this.dates = const {},
    this.tentative = false,
    this.applyToTracker = true,
    this.note,
    this.job,
    this.updates,
    this.updatedBy = const [],
    this.updatesTitle,
  });

  /// Unique and stable; used to remember what the student has seen.
  final String id;

  /// Catalog exam id, when the exam has a preset.
  final String? examId;

  /// Display name, e.g. "UPSC Civil Services 2027".
  final String exam;

  /// The exam cycle the dates belong to (matches [Application.year]).
  final int year;
  final NoticeKind kind;
  final String title;
  final DateTime published;
  final Map<KeyDate, DateTime> dates;

  /// From an annual calendar: the body may still move these dates.
  final bool tentative;

  /// False for dates the tracker's single set doesn't model, e.g. a second
  /// session of the same exam: shown in the feed, never merged into an
  /// application or used for reminders.
  final bool applyToTracker;
  final String sourceUrl;
  final String? note;

  /// Recruitment details, for notices that open applications (Latest jobs).
  final JobInfo? job;

  /// Id of the earlier notice this one corrects or extends.
  final String? updates;

  /// Later notices that correct or extend this one, oldest first. Their
  /// dates are already applied to [dates] (see [Feed.parse]).
  final List<Notice> updatedBy;

  /// Title of the notice [updates] points to, when it is in the feed.
  final String? updatesTitle;

  Notice _linked(List<Notice> later, String? originalTitle) => Notice(
    id: id,
    examId: examId,
    exam: exam,
    year: year,
    kind: kind,
    title: title,
    published: published,
    sourceUrl: sourceUrl,
    dates: {...dates, for (final u in later) ...u.dates},
    tentative: tentative && later.every((u) => u.dates.isEmpty),
    applyToTracker: applyToTracker,
    note: note,
    job: job,
    updates: updates,
    updatedBy: later,
    updatesTitle: originalTitle,
  );

  bool isNew(Set<String> seen, DateTime now) =>
      !seen.contains(id) && now.difference(published).inDays <= 30;

  factory Notice.fromJson(Map<String, dynamic> j) {
    final keys = KeyDate.values.asNameMap();
    final url = j['sourceUrl'] as String;
    if (Uri.tryParse(url)?.scheme != 'https') throw FormatException('${j['id']}: sourceUrl must be https');
    return Notice(
      id: j['id'] as String,
      examId: j['examId'] as String?,
      exam: j['exam'] as String,
      year: (j['year'] as num).toInt(),
      kind: NoticeKind.values.asNameMap()[j['kind']] ?? NoticeKind.other,
      title: j['title'] as String,
      published: DateTime.parse(j['published'] as String),
      sourceUrl: url,
      // Date names this version doesn't know are skipped, not an error.
      dates: {
        for (final e in (j['dates'] as Map<String, dynamic>? ?? const {}).entries)
          if (keys[e.key] != null) keys[e.key]!: DateTime.parse(e.value as String),
      },
      tentative: j['tentative'] as bool? ?? false,
      applyToTracker: j['applyToTracker'] as bool? ?? true,
      note: j['note'] as String?,
      job: j['job'] == null ? null : JobInfo.fromJson(j['job'] as Map<String, dynamic>, j['id'] as String),
      updates: j['updates'] as String?,
    );
  }
}

class Feed {
  const Feed({required this.version, required this.updated, required this.notices, this.applyHosts = const {}});
  final int version;
  final DateTime updated;
  final List<Notice> notices;

  /// Exact website names (e.g. "apps.cbexams.com") where a job's Apply
  /// button may show, besides the trusted portals bundled in the app. Exact
  /// names only, so a broad ending like "co.in" can't let in other sites.
  /// They come with the feed so a new application site works without an app
  /// update. They only open a link: filling in the student's details is
  /// still limited to the bundled list (PortalCatalog.isTrusted).
  final Set<String> applyHosts;

  /// A plain host name: letters, digits and hyphens, at least one dot.
  static final _hostPattern = RegExp(r'^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$');

  /// [uri] is https on one of [applyHosts].
  bool allowsApply(Uri? uri) => uri != null && uri.scheme == 'https' && applyHosts.contains(uri.host.toLowerCase());

  static final empty = Feed(version: 0, updated: DateTime.utc(1970), notices: const []);

  /// Throws on anything malformed, so a bad upload is never cached.
  ///
  /// A notice that [Notice.updates] another (a corrigendum, a date
  /// extension) is kept as its own notice, and its dates are applied to the
  /// original, so the original (and its job) shows the current last date.
  /// An update whose original isn't in the feed is shown on its own.
  factory Feed.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    var notices = [
      for (final n in j['notices'] as List<dynamic>) Notice.fromJson(n as Map<String, dynamic>),
    ];
    final ids = <String>{};
    for (final n in notices) {
      if (!ids.add(n.id)) throw FormatException('duplicate notice id ${n.id}');
    }
    final byId = {for (final n in notices) n.id: n};
    final later = <String, List<Notice>>{};
    for (final n in notices) {
      if (n.updates != null && n.updates != n.id && byId.containsKey(n.updates)) (later[n.updates!] ??= []).add(n);
    }
    for (final u in later.values) {
      u.sort((a, b) => a.published.compareTo(b.published));
    }
    notices = [
      for (final n in notices)
        if (later[n.id] != null || (n.updates != null && byId.containsKey(n.updates)))
          n._linked(later[n.id] ?? const [], byId[n.updates]?.title)
        else
          n,
    ];
    notices.sort((a, b) => b.published.compareTo(a.published));
    final hosts = <String>{};
    for (final h in (j['applyHosts'] as List<dynamic>? ?? const [])) {
      if (h is! String || !_hostPattern.hasMatch(h)) throw FormatException('applyHosts: "$h" is not a host name');
      hosts.add(h);
    }
    return Feed(
      version: (j['version'] as num).toInt(),
      updated: DateTime.parse(j['updated'] as String),
      notices: notices,
      applyHosts: hosts,
    );
  }

  /// Notices for the followed exams, newest first.
  List<Notice> following(Set<String> examIds) =>
      [for (final n in notices) if (n.examId != null && examIds.contains(n.examId)) n];

  List<Notice> forExam(String examId) => [for (final n in notices) if (n.examId == examId) n];
}

/// One official date and the notice it comes from.
class OfficialDate {
  const OfficialDate(this.date, this.notice);
  final DateTime date;
  final Notice notice;
}

/// The latest official value of each date for one exam cycle: a later
/// notice (a revised schedule) overrides an earlier one (the calendar).
Map<KeyDate, OfficialDate> officialDates(List<Notice> notices, String examId, int year) {
  final relevant = [
    for (final n in notices)
      if (n.applyToTracker && n.examId == examId && n.year == year) n,
  ]
    ..sort((a, b) => a.published.compareTo(b.published));
  return {
    for (final n in relevant)
      for (final e in n.dates.entries) e.key: OfficialDate(e.value, n),
  };
}

/// The cycle to track for [examId] now: the earliest year with an official
/// date still ahead, or null when the feed has none.
int? currentCycle(List<Notice> notices, String examId, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  int? best;
  for (final n in notices) {
    if (n.examId != examId || !n.applyToTracker) continue;
    if (n.dates.values.any((d) => !d.isBefore(today)) && (best == null || n.year < best)) best = n.year;
  }
  return best;
}

/// A date where the application differs from the official one.
class DateDiff {
  const DateDiff(this.kind, this.mine, this.official);
  final KeyDate kind;
  final DateTime? mine;
  final OfficialDate official;
}

/// Official dates the application doesn't have yet, or has differently.
List<DateDiff> dateDiffs(Application app, List<Notice> notices) {
  if (app.examId == null) return const [];
  final official = officialDates(notices, app.examId!, app.year);
  return [
    for (final k in KeyDate.values)
      if (official[k] case final o? when app.dates[k] != o.date) DateDiff(k, app.dates[k], o),
  ];
}

/// The application with every official date applied.
Application withOfficialDates(Application app, List<DateDiff> diffs) {
  var next = app;
  for (final d in diffs) {
    next = next.withDate(d.kind, d.official.date);
  }
  return next;
}

/// Official dates per (exam id, cycle) for the followed exams, with a
/// display name, for reminders.
Map<(String, int), ({String exam, Map<KeyDate, DateTime> dates})> followedOfficialDates(
    Feed feed, Set<String> following) {
  final keys = {for (final n in feed.following(following)) (n.examId!, n.year): n.exam};
  return {
    for (final e in keys.entries)
      e.key: (
        exam: e.value,
        dates: {for (final d in officialDates(feed.notices, e.key.$1, e.key.$2).entries) d.key: d.value.date},
      ),
  };
}
