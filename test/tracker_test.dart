import 'dart:typed_data';

import 'package:examkit/features/feed/data/feed_repository.dart';
import 'package:examkit/features/profile/data/profile_repository.dart';
import 'package:examkit/features/reminders/application_plan.dart';
import 'package:examkit/features/reminders/expiry_plan.dart';
import 'package:examkit/features/settings/data/backup_service.dart';
import 'package:examkit/features/tracker/data/application.dart';
import 'package:examkit/features/tracker/data/tracker_repository.dart';
import 'package:examkit/features/vault/data/vault_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Application app({
  int seq = 1,
  AppStatus status = AppStatus.planned,
  bool feePaid = false,
  Map<KeyDate, DateTime> dates = const {},
  String id = 'a1',
}) =>
    Application(
      id: id,
      seq: seq,
      examId: 'ssc-cgl',
      examName: 'SSC CGL',
      year: 2026,
      createdOn: DateTime(2026, 12, 1),
      status: status,
      feePaid: feePaid,
      dates: dates,
    );

// In-memory stand-ins so the backup round trip runs without the keystore.
class _Profile extends ProfileRepository {
  Map<String, String> values = {};
  @override
  Future<Map<String, String>> load() async => values;
  @override
  Future<void> save(Map<String, String> v) async => values = v;
}

class _Vault extends VaultRepository {
  @override
  Future<VaultFiles> load() async => {};
  @override
  Future<void> deleteAll() async {}
}

class _Tracker extends TrackerRepository {
  List<Application> apps = [];
  final blobs = <String, Uint8List>{};
  @override
  Future<List<Application>> load() async => apps;
  @override
  Future<void> replaceAll(List<Application> a) async => apps = a;
  @override
  Future<void> deleteAll() async {
    apps = [];
    blobs.clear();
  }

  @override
  Future<TrackerFile> storeFile(FileKind kind, Uint8List bytes, String ext, {DateTime? addedOn}) async {
    final path = 'mem/${blobs.length}';
    blobs[path] = bytes;
    return TrackerFile(kind: kind, path: path, ext: ext, addedOn: addedOn ?? DateTime(2026));
  }

  @override
  Future<Uint8List> readFile(TrackerFile f) async => blobs[f.path]!;
}

void main() {
  group('Application', () {
    test('JSON round trip keeps every field', () {
      final a = app(status: AppStatus.applied, feePaid: true, dates: {
        KeyDate.lastDate: DateTime(2027, 1, 10),
        KeyDate.examDate: DateTime(2027, 3, 5),
      }).copyWith(
        applicationNo: 'CGL2026-123',
        registrationNo: 'OTR9',
        passwordHint: 'pet + year',
        feeAmount: '100',
        transactionId: 'TXN1',
        result: 'Qualified',
        notes: 'centre: Patna',
        files: [TrackerFile(kind: FileKind.feeReceipt, path: 'p', ext: '.pdf', addedOn: DateTime(2026, 12, 2))],
      );
      final b = Application.fromJson(a.toJson());
      expect(b.toJson(), a.toJson());
      expect(b.dates[KeyDate.examDate], DateTime(2027, 3, 5));
      expect(b.files.single.kind, FileKind.feeReceipt);
    });

    test('unknown status, date or file kinds from a newer version are tolerated', () {
      final j = app().toJson()
        ..['status'] = 'interview'
        ..['dates'] = {'interview': '2027-01-01', 'lastDate': '2027-01-10'}
        ..['files'] = [
          {'kind': 'marksheet', 'path': 'p', 'ext': '.pdf', 'addedOn': '2026-12-01T00:00:00.000'},
        ];
      final a = Application.fromJson(j);
      expect(a.status, AppStatus.planned);
      expect(a.dates.keys, [KeyDate.lastDate]);
      expect(a.files.single.kind, FileKind.other);
    });

    test('dates that stop mattering as the application moves on', () {
      final planned = app();
      expect(planned.isRelevant(KeyDate.lastDate), isTrue);
      expect(planned.isRelevant(KeyDate.examDate), isFalse);
      final applied = app(status: AppStatus.applied);
      expect(applied.isRelevant(KeyDate.lastDate), isFalse);
      expect(applied.isRelevant(KeyDate.feeLastDate), isTrue);
      expect(app(status: AppStatus.applied, feePaid: true).isRelevant(KeyDate.feeLastDate), isFalse);
      expect(applied.isRelevant(KeyDate.admitCard), isTrue);
      expect(app(status: AppStatus.admitCard).isRelevant(KeyDate.admitCard), isFalse);
      expect(app(status: AppStatus.admitCard).isRelevant(KeyDate.examDate), isTrue);
      expect(app(status: AppStatus.appeared).isRelevant(KeyDate.result), isTrue);
      expect(app(status: AppStatus.result).isRelevant(KeyDate.result), isFalse);
    });

    test('withDate keeps only the day and can clear', () {
      final a = app().withDate(KeyDate.lastDate, DateTime(2027, 1, 10, 15, 30));
      expect(a.dates[KeyDate.lastDate], DateTime(2027, 1, 10));
      expect(a.withDate(KeyDate.lastDate, null).dates, isEmpty);
    });
  });

  test('upcoming dates: relevant, from today, soonest first, within a window', () {
    final now = DateTime(2026, 12, 10, 20);
    final a = app(id: 'a', dates: {
      KeyDate.lastDate: DateTime(2026, 12, 20),
      KeyDate.examDate: DateTime(2027, 2, 1), // not relevant until applied
    });
    final b = app(id: 'b', seq: 2, status: AppStatus.applied, dates: {
      KeyDate.feeLastDate: DateTime(2026, 12, 10), // today still counts
      KeyDate.lastDate: DateTime(2026, 12, 12), // already applied
      KeyDate.admitCard: DateTime(2026, 12, 1), // past
    });
    final u = upcomingDates([a, b], now);
    expect(u.map((x) => (x.app.id, x.kind)), [('b', KeyDate.feeLastDate), ('a', KeyDate.lastDate)]);
    expect(u.first.daysFrom(now), 0);
    expect(upcomingDates([a, b], now, days: 5).length, 1);
    final sameDay = a.withDate(KeyDate.feeLastDate, a.dates[KeyDate.lastDate]!);
    expect([for (final g in sameDayGroups(upcomingDates([sameDay, b], now))) g.map((x) => x.kind).toList()], [
      [KeyDate.feeLastDate],
      [KeyDate.lastDate, KeyDate.feeLastDate],
    ]);
  });

  test('list order: next date first, undated next, finished last', () {
    final now = DateTime(2026, 12, 10);
    final soon = app(id: 'soon', dates: {KeyDate.lastDate: DateTime(2026, 12, 12)});
    final later = app(id: 'later', dates: {KeyDate.lastDate: DateTime(2027, 1, 12)});
    final undated = app(id: 'undated');
    final done = app(id: 'done', status: AppStatus.result);
    expect(sortedApplications([done, undated, later, soon], now).map((a) => a.id), ['soon', 'later', 'undated', 'done']);
  });

  group('planApplicationReminders', () {
    test('deadline: 3 days early and on the day at 09:00', () {
      final plan = planApplicationReminders([
        app(dates: {KeyDate.lastDate: DateTime(2027, 1, 10)}),
      ], DateTime(2026, 12, 10));
      expect(plan.map((r) => (r.stage, r.at)), [
        (DateStage.early, DateTime(2027, 1, 7, 9)),
        (DateStage.onDay, DateTime(2027, 1, 10, 9)),
      ]);
    });

    test('exam: evening before at 18:00 and that morning at 06:00', () {
      final plan = planApplicationReminders([
        app(status: AppStatus.admitCard, dates: {KeyDate.examDate: DateTime(2027, 3, 5)}),
      ], DateTime(2026, 12, 10));
      expect(plan.map((r) => (r.stage, r.at)), [
        (DateStage.eve, DateTime(2027, 3, 4, 18)),
        (DateStage.onDay, DateTime(2027, 3, 5, 6)),
      ]);
    });

    test('no reminders for dates that no longer matter, are past, or finished applications', () {
      final now = DateTime(2027, 1, 8);
      expect(
          planApplicationReminders([
            app(status: AppStatus.applied, dates: {KeyDate.lastDate: DateTime(2027, 1, 10)}),
            app(seq: 2, status: AppStatus.result, dates: {KeyDate.result: DateTime(2027, 2, 1)}),
          ], now),
          isEmpty);
      final plan = planApplicationReminders([
        app(dates: {KeyDate.lastDate: DateTime(2027, 1, 10)}),
      ], now);
      expect(plan.single.stage, DateStage.onDay, reason: 'the 3-day reminder (7 Jan) is past');
    });

    test('ids never collide with each other or with certificate reminders', () {
      final ids = <int>{};
      for (var seq = 1; seq <= 60; seq++) {
        for (final k in KeyDate.values) {
          for (final s in DateStage.values) {
            expect(ids.add(DateReminder.idFor(seq, k, s)), isTrue);
          }
        }
      }
      expect(ids.intersection(allReminderIds.toSet()), isEmpty);
      expect(allReminderIds.any(DateReminder.isApplicationId), isFalse);
    });
  });

  test('new applications get the next free seq', () {
    final repo = TrackerRepository();
    final a = repo.create([app(seq: 3), app(seq: 7)], examName: 'X', year: 2026);
    expect(a.seq, 8);
    expect(repo.create([], examName: 'X', year: 2026).seq, 1);
  });

  group('backup', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('applications and their files survive a backup round trip', () async {
      final tracker = _Tracker();
      final receipt = await tracker.storeFile(FileKind.feeReceipt, Uint8List.fromList([1, 2, 3]), '.pdf');
      tracker.apps = [
        app(status: AppStatus.applied, dates: {KeyDate.examDate: DateTime(2027, 3, 5)})
            .copyWith(applicationNo: 'CGL-1', files: [receipt]),
      ];
      final bytes = await BackupService(_Profile(), _Vault(), tracker).encode('pass');

      final other = _Tracker();
      final service = BackupService(_Profile(), _Vault(), other);
      await service.restore(await BackupCodec.decode(bytes, 'pass'));
      final got = other.apps.single;
      expect(got.applicationNo, 'CGL-1');
      expect(got.dates[KeyDate.examDate], DateTime(2027, 3, 5));
      expect(got.files.single.kind, FileKind.feeReceipt);
      expect(await other.readFile(got.files.single), [1, 2, 3]);
    });

    test('followed exams are backed up; an older backup leaves them alone', () async {
      SharedPreferences.setMockInitialValues({'followedExams': ['upsc-cse', 'nta-jee-main']});
      final bytes = await BackupService(_Profile(), _Vault(), _Tracker()).encode('pass');
      final payload = await BackupCodec.decode(bytes, 'pass');
      expect(payload['followedExams'], ['nta-jee-main', 'upsc-cse']);

      SharedPreferences.setMockInitialValues({'followedExams': ['ssc-cgl']});
      await BackupService(_Profile(), _Vault(), _Tracker()).restore(payload);
      expect(await loadFollowed(), {'nta-jee-main', 'upsc-cse'});

      await BackupService(_Profile(), _Vault(), _Tracker())
          .restore({'profile': <String, dynamic>{}, 'vault': <dynamic>[]});
      expect(await loadFollowed(), {'nta-jee-main', 'upsc-cse'});
    });

    test('a backup from before the tracker leaves applications alone', () async {
      final tracker = _Tracker()..apps = [app()];
      await BackupService(_Profile(), _Vault(), tracker)
          .restore({'profile': <String, dynamic>{}, 'vault': <dynamic>[]});
      expect(tracker.apps.single.id, 'a1');
    });
  });

}
