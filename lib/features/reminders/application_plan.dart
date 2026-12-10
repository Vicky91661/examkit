import '../tracker/data/application.dart';

/// When, relative to a [KeyDate], a reminder comes.
enum DateStage {
  /// 3 days before a deadline, 09:00.
  early,

  /// On the day, 09:00 (exam day: 06:00).
  onDay,

  /// Evening before the exam, 18:00.
  eve,
}

class DateReminder {
  const DateReminder({
    required this.app,
    required this.kind,
    required this.stage,
    required this.at,
    required this.date,
  });
  final Application app;
  final KeyDate kind;
  final DateStage stage;
  final DateTime at;
  final DateTime date;

  int get id => idFor(app.seq, kind, stage);

  /// Above certificate ids (1000–1300); 32 slots per application.
  static int idFor(int seq, KeyDate k, DateStage s) => 100000 + seq * 32 + k.index * 3 + s.index;

  static bool isApplicationId(int id) => id >= 100000;

  @override
  String toString() => '${app.seq}/${kind.name}/${stage.name}@$at';
}

/// Reminders for every relevant date of unfinished applications:
/// deadlines (last date, fee, correction close) 3 days early and on the
/// day; the exam the evening before and that morning; other dates on the
/// day. Times already past are left out.
List<DateReminder> planApplicationReminders(List<Application> apps, DateTime now) {
  final out = <DateReminder>[];
  for (final a in apps) {
    if (a.finished) continue;
    for (final e in a.dates.entries) {
      final k = e.key, d = e.value;
      if (!a.isRelevant(k)) continue;
      final stages = <(DateStage, DateTime)>[
        if (k.deadline) (DateStage.early, DateTime(d.year, d.month, d.day - 3, 9)),
        if (k == KeyDate.examDate) ...[
          (DateStage.eve, DateTime(d.year, d.month, d.day - 1, 18)),
          (DateStage.onDay, DateTime(d.year, d.month, d.day, 6)),
        ] else
          (DateStage.onDay, DateTime(d.year, d.month, d.day, 9)),
      ];
      for (final (stage, at) in stages) {
        if (at.isAfter(now)) out.add(DateReminder(app: a, kind: k, stage: stage, at: at, date: d));
      }
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// A deadline from the notice feed for a followed exam the student hasn't
/// started an application for.
class FeedReminder {
  const FeedReminder({
    required this.id,
    required this.examId,
    required this.exam,
    required this.kind,
    required this.stage,
    required this.at,
    required this.date,
  });
  final int id;
  final String examId;
  final String exam;
  final KeyDate kind;
  final DateStage stage;
  final DateTime at;
  final DateTime date;

  /// Feed reminders use 200000 and up (still "ours" for cancelling).
  static const base = 200000;

  @override
  String toString() => '$examId/${kind.name}/${stage.name}@$at';
}

/// Last date and fee last date, 3 days early and on the day, for followed
/// exams with no application for that cycle. Ids are given in date order.
List<FeedReminder> planFeedReminders(
  Map<(String, int), ({String exam, Map<KeyDate, DateTime> dates})> official,
  List<Application> apps,
  DateTime now,
) {
  final out = <FeedReminder>[];
  for (final MapEntry(key: (examId, year), value: v) in official.entries) {
    if (apps.any((a) => a.examId == examId && a.year == year)) continue;
    for (final k in const [KeyDate.lastDate, KeyDate.feeLastDate]) {
      final d = v.dates[k];
      if (d == null) continue;
      for (final (stage, at) in [
        (DateStage.early, DateTime(d.year, d.month, d.day - 3, 9)),
        (DateStage.onDay, DateTime(d.year, d.month, d.day, 9)),
      ]) {
        if (at.isAfter(now)) {
          out.add(FeedReminder(id: 0, examId: examId, exam: v.exam, kind: k, stage: stage, at: at, date: d));
        }
      }
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at) != 0 ? a.at.compareTo(b.at) : a.examId.compareTo(b.examId));
  return [
    for (final (i, r) in out.indexed)
      FeedReminder(
          id: FeedReminder.base + i,
          examId: r.examId,
          exam: r.exam,
          kind: r.kind,
          stage: r.stage,
          at: r.at,
          date: r.date),
  ];
}
