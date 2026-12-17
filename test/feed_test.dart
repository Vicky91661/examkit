import 'dart:convert';
import 'dart:io';

import 'package:examkit/features/autofill/data/portals.dart';
import 'package:examkit/features/feed/data/feed_repository.dart';
import 'package:examkit/features/feed/data/job.dart';
import 'package:examkit/features/feed/data/notice.dart';
import 'package:examkit/features/reminders/application_plan.dart';
import 'package:examkit/features/tracker/data/application.dart';
import 'package:flutter_test/flutter_test.dart';

Notice notice(
  String id, {
  String examId = 'upsc-cse',
  int year = 2027,
  required DateTime published,
  Map<KeyDate, DateTime> dates = const {},
  bool applyToTracker = true,
}) =>
    Notice(
      id: id,
      examId: examId,
      exam: 'UPSC CSE $year',
      year: year,
      kind: NoticeKind.notification,
      title: id,
      published: published,
      dates: dates,
      applyToTracker: applyToTracker,
      sourceUrl: 'https://upsc.gov.in/$id.pdf',
    );

Application app({String? examId = 'upsc-cse', int year = 2027, Map<KeyDate, DateTime> dates = const {}}) =>
    Application(
      id: 'a1',
      seq: 1,
      examId: examId,
      examName: 'UPSC CSE',
      year: year,
      createdOn: DateTime(2026, 12, 1),
      dates: dates,
    );

void main() {
  group('bundled feed', () {
    final feed = Feed.parse(File('assets/feed/feed.json').readAsStringSync());
    final portals = PortalCatalog.fromJson(
      jsonDecode(File('assets/portals/portals.json').readAsStringSync()) as Map<String, dynamic>,
    );
    final examIds = {
      for (final f in Directory('assets/specs').listSync().whereType<File>())
        if (f.path.endsWith('.json') && !f.path.endsWith('index.json'))
          (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['id'] as String,
    };

    test('parses, newest first', () {
      expect(feed.notices, isNotEmpty);
      for (var i = 1; i < feed.notices.length; i++) {
        expect(feed.notices[i - 1].published.isBefore(feed.notices[i].published), isFalse);
      }
    });

    test('every notice links to an official document', () {
      for (final n in feed.notices) {
        expect(portals.isTrusted(Uri.parse(n.sourceUrl)), isTrue, reason: '${n.id}: ${n.sourceUrl}');
      }
    });

    test('every exam id is in the catalog; only job notices may have none', () {
      for (final n in feed.notices) {
        if (n.examId == null) {
          expect(n.job, isNotNull, reason: '${n.id}: a notice without examId must be a job');
        } else {
          expect(examIds, contains(n.examId), reason: n.id);
        }
      }
    });

    test('dates are in order and nothing is published after the feed', () {
      for (final n in feed.notices) {
        expect(n.published.isAfter(feed.updated), isFalse, reason: n.id);
        final last = n.dates[KeyDate.lastDate];
        final exam = n.dates[KeyDate.examDate];
        if (last != null && exam != null) expect(last.isBefore(exam), isTrue, reason: n.id);
        final from = n.dates[KeyDate.correctionFrom];
        final till = n.dates[KeyDate.correctionTill];
        if (from != null && till != null) expect(from.isAfter(till), isFalse, reason: n.id);
        if (last != null && from != null) expect(from.isAfter(last), isTrue, reason: n.id);
      }
    });

    test('JEE Main session 2 stays out of the tracker', () {
      final official = officialDates(feed.notices, 'nta-jee-main', 2027);
      expect(official[KeyDate.examDate]!.date, DateTime(2027, 1, 20));
      expect(official[KeyDate.lastDate]!.date, DateTime(2026, 11, 22));
    });
  });

  group('parse', () {
    Map<String, dynamic> raw(String id, String url) => {
          'id': id,
          'exam': 'X',
          'year': 2027,
          'kind': 'notification',
          'title': 't',
          'published': '2026-12-01',
          'sourceUrl': url,
          'dates': {'lastDate': '2027-01-01', 'someNewDate': '2027-02-01'},
        };
    String feedJson(List<Map<String, dynamic>> notices) =>
        jsonEncode({'version': 2, 'updated': '2026-12-01', 'notices': notices});

    test('rejects plain http and duplicate ids', () {
      expect(() => Feed.parse(feedJson([raw('a', 'http://x.gov.in/a.pdf')])), throwsFormatException);
      expect(
        () => Feed.parse(feedJson([raw('a', 'https://x.gov.in/a.pdf'), raw('a', 'https://x.gov.in/b.pdf')])),
        throwsFormatException,
      );
    });

    test('applyHosts: exact website names only', () {
      String withHosts(Object hosts) =>
          jsonEncode({'version': 2, 'updated': '2026-12-01', 'notices': [raw('a', 'https://x.gov.in/a.pdf')], 'applyHosts': hosts});
      final f = Feed.parse(withHosts(['apps.cbexams.com']));
      expect(f.allowsApply(Uri.parse('https://apps.cbexams.com/Reg/Default.aspx')), isTrue);
      expect(f.allowsApply(Uri.parse('https://APPS.cbexams.com/x')), isTrue);
      // Not the parent, not a sub-site, not plain http.
      expect(f.allowsApply(Uri.parse('https://cbexams.com/')), isFalse);
      expect(f.allowsApply(Uri.parse('https://evil.apps.cbexams.com/')), isFalse);
      expect(f.allowsApply(Uri.parse('http://apps.cbexams.com/')), isFalse);
      expect(Feed.parse(feedJson([raw('a', 'https://x.gov.in/a.pdf')])).applyHosts, isEmpty);
      for (final bad in ['https://apps.cbexams.com', 'Apps.Cbexams.com', 'cbexams.com/x', 'localhost', '', 5]) {
        expect(() => Feed.parse(withHosts([bad])), throwsFormatException, reason: '$bad');
      }
    });

    test('unknown kinds and date names are tolerated', () {
      final n = Feed.parse(feedJson([
        {...raw('a', 'https://x.gov.in/a.pdf'), 'kind': 'somethingNew'},
      ])).notices.single;
      expect(n.kind, NoticeKind.other);
      expect(n.dates, {KeyDate.lastDate: DateTime(2027, 1, 1)});
      expect(n.applyToTracker, isTrue);
    });
  });

  group('official dates', () {
    final calendar = notice('cal', published: DateTime(2026, 5, 20), dates: {
      KeyDate.lastDate: DateTime(2027, 2, 2),
      KeyDate.examDate: DateTime(2027, 5, 23),
    });
    final notification = notice('notif', published: DateTime(2027, 1, 13), dates: {
      KeyDate.lastDate: DateTime(2027, 2, 3),
      KeyDate.correctionFrom: DateTime(2027, 2, 4),
    });
    final other = notice('other', examId: 'ssc-cgl', published: DateTime(2027, 1, 1), dates: {
      KeyDate.lastDate: DateTime(2027, 1, 9),
    });
    final reference = notice('ref', published: DateTime(2027, 2, 1), applyToTracker: false, dates: {
      KeyDate.examDate: DateTime(2027, 9, 1),
    });
    final all = [reference, other, notification, calendar];

    test('a later notice overrides the calendar; reference-only ones never count', () {
      final o = officialDates(all, 'upsc-cse', 2027);
      expect(o[KeyDate.lastDate]!.date, DateTime(2027, 2, 3));
      expect(o[KeyDate.lastDate]!.notice.id, 'notif');
      expect(o[KeyDate.examDate]!.date, DateTime(2027, 5, 23));
      expect(o[KeyDate.correctionFrom]!.date, DateTime(2027, 2, 4));
      expect(officialDates(all, 'upsc-cse', 2026), isEmpty);
    });

    test('differences: missing and changed dates, then applied', () {
      final a = app(dates: {KeyDate.lastDate: DateTime(2027, 2, 2), KeyDate.examDate: DateTime(2027, 5, 23)});
      final diffs = dateDiffs(a, all);
      expect({for (final d in diffs) d.kind: d.mine}, {
        KeyDate.lastDate: DateTime(2027, 2, 2),
        KeyDate.correctionFrom: null,
      });
      final updated = withOfficialDates(a, diffs);
      expect(updated.dates[KeyDate.lastDate], DateTime(2027, 2, 3));
      expect(updated.dates[KeyDate.correctionFrom], DateTime(2027, 2, 4));
      expect(dateDiffs(updated, all), isEmpty);
      expect(dateDiffs(app(examId: null), all), isEmpty);
    });

    test('current cycle: the earliest with a date still ahead', () {
      final old = notice('old', year: 2026, published: DateTime(2025, 5, 1), dates: {
        KeyDate.examDate: DateTime(2026, 5, 25),
      });
      expect(currentCycle([old, ...all], 'upsc-cse', DateTime(2026, 12, 10)), 2027);
      expect(currentCycle([old, ...all], 'upsc-cse', DateTime(2026, 3, 1)), 2026);
      expect(currentCycle(all, 'upsc-cse', DateTime(2027, 6, 1)), isNull);
      expect(currentCycle(all, 'nta-neet-ug', DateTime(2026, 12, 10)), isNull);
    });

    test('followed exams get reminders unless they are already tracked', () {
      final feed = Feed(version: 1, updated: DateTime(2027, 2, 1), notices: all);
      final followed = followedOfficialDates(feed, {'upsc-cse'});
      expect(followed.keys, [('upsc-cse', 2027)]);
      final now = DateTime(2027, 1, 20);
      final r = planFeedReminders(followed, const [], now);
      expect([for (final x in r) (x.kind, x.stage, x.at)], [
        (KeyDate.lastDate, DateStage.early, DateTime(2027, 1, 31, 9)),
        (KeyDate.lastDate, DateStage.onDay, DateTime(2027, 2, 3, 9)),
      ]);
      expect(r.every((x) => x.id >= FeedReminder.base), isTrue);
      expect(planFeedReminders(followed, [app()], now), isEmpty);
    });
  });

  test('new: unseen and published in the last 30 days', () {
    final n = notice('n', published: DateTime(2026, 12, 1));
    expect(n.isNew({}, DateTime(2026, 12, 10)), isTrue);
    expect(n.isNew({'n'}, DateTime(2026, 12, 10)), isFalse);
    expect(n.isNew({}, DateTime(2027, 1, 5)), isFalse);
  });

  test('applications in progress are followed; finished ones are not', () {
    final done = app().copyWith(status: AppStatus.result);
    expect(effectiveFollowing({'ssc-cgl'}, [app(), app(examId: null)]), {'ssc-cgl', 'upsc-cse'});
    expect(effectiveFollowing(const {}, [done]), isEmpty);
  });

  group('updates and new job fields', () {
    Map<String, dynamic> n(String id, String published, Map<String, String> dates, {String? updates, Map<String, dynamic>? job}) => {
      'id': id,
      'exam': 'Board 2027',
      'year': 2027,
      'kind': updates == null ? 'notification' : 'dates',
      'title': 'T-$id',
      'published': published,
      'sourceUrl': 'https://board.gov.in/$id.pdf',
      'dates': dates,
      'updates': ?updates,
      'job': ?job,
    };
    String feed(List<Map<String, dynamic>> notices) => jsonEncode({'version': 1, 'updated': '2027-01-20', 'notices': notices});

    test('a later notice extends the original and both say so', () {
      final f = Feed.parse(feed([
        n('advt', '2027-01-01', {'lastDate': '2027-01-31', 'examDate': '2027-03-01'},
            job: {'org': 'Board', 'goals': ['police'], 'advtNo': '12/2027', 'type': 'contract', 'pay': 'Level 3'}),
        n('ext-1', '2027-01-25', {'lastDate': '2027-02-10'}, updates: 'advt'),
        n('ext-2', '2027-02-05', {'lastDate': '2027-02-20'}, updates: 'advt'),
      ]));
      final advt = f.notices.firstWhere((x) => x.id == 'advt');
      expect(advt.dates[KeyDate.lastDate], DateTime(2027, 2, 20));
      expect(advt.dates[KeyDate.examDate], DateTime(2027, 3, 1));
      expect([for (final u in advt.updatedBy) u.id], ['ext-1', 'ext-2']);
      expect(f.notices.firstWhere((x) => x.id == 'ext-1').updatesTitle, 'T-advt');
      expect(advt.job!.advtNo, '12/2027');
      expect(advt.job!.type, JobType.contract);
      expect(advt.job!.pay, 'Level 3');
    });

    test('an update whose original is gone stands alone; unknown job type is ignored', () {
      final f = Feed.parse(feed([
        n('ext', '2027-01-25', {'lastDate': '2027-02-10'}, updates: 'missing'),
        n('j', '2027-01-01', {'lastDate': '2027-01-31'}, job: {'org': 'B', 'goals': ['police'], 'type': 'gig'}),
      ]));
      expect(f.notices.firstWhere((x) => x.id == 'ext').updatesTitle, isNull);
      expect(f.notices.firstWhere((x) => x.id == 'j').job!.type, isNull);
    });
  });
}
