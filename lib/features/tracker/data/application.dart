/// One exam application the student is tracking (design doc: Application,
/// v2). Stored encrypted on the phone; included in backups.
library;

/// Where the application stands. Fee payment is tracked separately because
/// some portals take the fee before final submission and some after.
enum AppStatus { planned, applied, admitCard, appeared, result }

/// Dates from the notification that matter to the student.
enum KeyDate {
  lastDate(deadline: true),
  feeLastDate(deadline: true),
  correctionFrom,
  correctionTill(deadline: true),
  admitCard,
  examDate,
  answerKey,
  result;

  const KeyDate({this.deadline = false});

  /// Missing it can't be undone: reminded 3 days early and on the day.
  final bool deadline;
}

enum FileKind { confirmation, feeReceipt, admitCard, other }

/// A file kept with an application (encrypted like Vault documents).
class TrackerFile {
  const TrackerFile({required this.kind, required this.path, required this.ext, required this.addedOn});
  final FileKind kind;
  final String path;
  final String ext;
  final DateTime addedOn;

  bool get isPdf => ext.toLowerCase() == '.pdf';

  Map<String, dynamic> toJson() => {'kind': kind.name, 'path': path, 'ext': ext, 'addedOn': addedOn.toIso8601String()};

  factory TrackerFile.fromJson(Map<String, dynamic> j) => TrackerFile(
    kind: FileKind.values.asNameMap()[j['kind']] ?? FileKind.other,
    path: j['path'] as String,
    ext: j['ext'] as String? ?? '.pdf',
    addedOn: DateTime.parse(j['addedOn'] as String),
  );
}

class Application {
  const Application({
    required this.id,
    required this.seq,
    required this.examName,
    required this.year,
    required this.createdOn,
    this.examId,
    this.status = AppStatus.planned,
    this.applicationNo = '',
    this.registrationNo = '',
    this.passwordHint = '',
    this.feePaid = false,
    this.feeAmount = '',
    this.transactionId = '',
    this.dates = const {},
    this.result = '',
    this.notes = '',
    this.files = const [],
  });

  final String id;

  /// Small stable number used for notification ids.
  final int seq;

  /// Catalog exam id, or null for an exam typed in by the student.
  final String? examId;
  final String examName;
  final int year;
  final DateTime createdOn;
  final AppStatus status;
  final String applicationNo;

  /// Registration / OTR number (UPSC, SSC, state PSCs).
  final String registrationNo;

  /// A reminder of the password, never the password itself.
  final String passwordHint;
  final bool feePaid;
  final String feeAmount;
  final String transactionId;
  final Map<KeyDate, DateTime> dates;
  final String result;
  final String notes;
  final List<TrackerFile> files;

  bool get finished => status == AppStatus.result;

  /// The [KeyDate]s that still matter at this [status]: no "last date"
  /// once applied, no fee date once paid, no admit card once it's out.
  bool isRelevant(KeyDate k) => switch (k) {
    KeyDate.lastDate => status == AppStatus.planned,
    KeyDate.feeLastDate => !feePaid && status.index <= AppStatus.applied.index,
    KeyDate.correctionFrom || KeyDate.correctionTill => status == AppStatus.applied,
    KeyDate.admitCard => status == AppStatus.applied,
    KeyDate.examDate => status == AppStatus.applied || status == AppStatus.admitCard,
    KeyDate.answerKey || KeyDate.result => status != AppStatus.planned && status != AppStatus.result,
  };

  Application copyWith({
    String? examName,
    int? year,
    AppStatus? status,
    String? applicationNo,
    String? registrationNo,
    String? passwordHint,
    bool? feePaid,
    String? feeAmount,
    String? transactionId,
    Map<KeyDate, DateTime>? dates,
    String? result,
    String? notes,
    List<TrackerFile>? files,
  }) => Application(
    id: id,
    seq: seq,
    examId: examId,
    examName: examName ?? this.examName,
    year: year ?? this.year,
    createdOn: createdOn,
    status: status ?? this.status,
    applicationNo: applicationNo ?? this.applicationNo,
    registrationNo: registrationNo ?? this.registrationNo,
    passwordHint: passwordHint ?? this.passwordHint,
    feePaid: feePaid ?? this.feePaid,
    feeAmount: feeAmount ?? this.feeAmount,
    transactionId: transactionId ?? this.transactionId,
    dates: dates ?? this.dates,
    result: result ?? this.result,
    notes: notes ?? this.notes,
    files: files ?? this.files,
  );

  Application withDate(KeyDate k, DateTime? d) {
    final next = {...dates};
    if (d == null) {
      next.remove(k);
    } else {
      next[k] = DateTime(d.year, d.month, d.day);
    }
    return copyWith(dates: next);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'seq': seq,
    if (examId != null) 'examId': examId,
    'examName': examName,
    'year': year,
    'createdOn': createdOn.toIso8601String(),
    'status': status.name,
    'applicationNo': applicationNo,
    'registrationNo': registrationNo,
    'passwordHint': passwordHint,
    'feePaid': feePaid,
    'feeAmount': feeAmount,
    'transactionId': transactionId,
    'dates': {for (final e in dates.entries) e.key.name: _day(e.value)},
    'result': result,
    'notes': notes,
    'files': [for (final f in files) f.toJson()],
  };

  factory Application.fromJson(Map<String, dynamic> j) {
    final keys = KeyDate.values.asNameMap();
    return Application(
      id: j['id'] as String,
      seq: (j['seq'] as num).toInt(),
      examId: j['examId'] as String?,
      examName: j['examName'] as String,
      year: (j['year'] as num).toInt(),
      createdOn: DateTime.parse(j['createdOn'] as String),
      status: AppStatus.values.asNameMap()[j['status']] ?? AppStatus.planned,
      applicationNo: j['applicationNo'] as String? ?? '',
      registrationNo: j['registrationNo'] as String? ?? '',
      passwordHint: j['passwordHint'] as String? ?? '',
      feePaid: j['feePaid'] as bool? ?? false,
      feeAmount: j['feeAmount'] as String? ?? '',
      transactionId: j['transactionId'] as String? ?? '',
      dates: {
        for (final e in (j['dates'] as Map<String, dynamic>? ?? const {}).entries)
          if (keys[e.key] != null) keys[e.key]!: DateTime.parse(e.value as String),
      },
      result: j['result'] as String? ?? '',
      notes: j['notes'] as String? ?? '',
      files: [
        for (final f in (j['files'] as List<dynamic>? ?? const [])) TrackerFile.fromJson(f as Map<String, dynamic>),
      ],
    );
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// A date still ahead for an application, for Home and the list.
class UpcomingDate {
  const UpcomingDate(this.app, this.kind, this.date);
  final Application app;
  final KeyDate kind;
  final DateTime date;

  int daysFrom(DateTime now) => date.difference(DateTime(now.year, now.month, now.day)).inDays;
}

/// Relevant dates from today on (within [days] when given), soonest first.
List<UpcomingDate> upcomingDates(List<Application> apps, DateTime now, {int? days}) {
  final today = DateTime(now.year, now.month, now.day);
  final out = <UpcomingDate>[
    for (final a in apps)
      for (final e in a.dates.entries)
        if (a.isRelevant(e.key) &&
            !e.value.isBefore(today) &&
            (days == null || !e.value.isAfter(today.add(Duration(days: days)))))
          UpcomingDate(a, e.key, e.value),
  ];
  out.sort((a, b) => a.date.compareTo(b.date));
  return out;
}

/// [upcomingDates] with an application's dates on the same day together
/// ("Last date to apply · Last date for fee"), in the same order.
List<List<UpcomingDate>> sameDayGroups(List<UpcomingDate> dates) {
  final out = <List<UpcomingDate>>[];
  final byKey = <String, List<UpcomingDate>>{};
  for (final u in dates) {
    final key = '${u.app.id}|${u.date.year}-${u.date.month}-${u.date.day}';
    final group = byKey[key];
    if (group != null) {
      group.add(u);
    } else {
      out.add(byKey[key] = [u]);
    }
  }
  return out;
}

/// Unfinished applications first, by their next date (none last), then
/// finished ones, newest first.
List<Application> sortedApplications(List<Application> apps, DateTime now) {
  DateTime? next(Application a) {
    final u = upcomingDates([a], now);
    return u.isEmpty ? null : u.first.date;
  }

  final active = apps.where((a) => !a.finished).toList()
    ..sort((a, b) {
      final na = next(a), nb = next(b);
      if (na == null && nb == null) return b.createdOn.compareTo(a.createdOn);
      if (na == null) return 1;
      if (nb == null) return -1;
      return na.compareTo(nb);
    });
  final done = apps.where((a) => a.finished).toList()..sort((a, b) => b.createdOn.compareTo(a.createdOn));
  return [...active, ...done];
}
