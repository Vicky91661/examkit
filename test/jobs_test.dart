import 'dart:convert';
import 'dart:io';

import 'package:examkit/features/autofill/data/portals.dart';
import 'package:examkit/features/eligibility/age_rules.dart';
import 'package:examkit/features/feed/data/feed_repository.dart';
import 'package:examkit/features/feed/data/job.dart';
import 'package:examkit/features/feed/data/notice.dart';
import 'package:examkit/features/feed/presentation/jobs_screen.dart';
import 'package:examkit/features/profile/data/profile_repository.dart';
import 'package:examkit/features/tracker/data/application.dart';
import 'package:examkit/features/tracker/data/tracker_repository.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Notice job(
  String id, {
  DateTime? from,
  DateTime? last,
  String? qualification,
  AgeRule? age,
  String? state,
  String? examId,
  String? applyUrl = 'https://jobs.example.gov.in/apply',
}) =>
    Notice(
      id: id,
      examId: examId,
      exam: 'Job $id',
      year: 2026,
      kind: NoticeKind.notification,
      title: 'Applications open: $id',
      published: DateTime(2026, 12, 1),
      sourceUrl: 'https://jobs.example.gov.in/$id.pdf',
      dates: {KeyDate.lastDate: ?last},
      job: JobInfo(
        org: 'Board $id',
        posts: 100,
        applyFrom: from,
        applyUrl: applyUrl,
        qualification: qualification,
        age: age,
        state: state,
      ),
    );

final now = DateTime(2026, 12, 10, 15);

final rule = AgeRule(
  cutoff: DateTime(2026, 7, 1),
  bornNotBefore: DateTime(1998, 7, 2),
  bornNotAfter: DateTime(2005, 7, 1),
  relaxation: const {'SC': 5},
);

void main() {
  group('status', () {
    test('upcoming before the opening day, open through the last day, then closed', () {
      final n = job('a', from: DateTime(2026, 12, 12), last: DateTime(2026, 12, 20));
      expect(jobStatus(n, now), JobStatus.upcoming);
      expect(jobStatus(n, DateTime(2026, 12, 12)), JobStatus.open);
      expect(jobStatus(n, DateTime(2026, 12, 20, 23)), JobStatus.open);
      expect(jobStatus(n, DateTime(2026, 12, 21)), JobStatus.closed);
      expect(daysLeft(n, DateTime(2026, 12, 20, 9)), 0);
      expect(daysLeft(n, now), 10);
    });

    test('current jobs: open by nearest deadline, then upcoming; closed left out', () {
      final list = currentJobs([
        job('later', last: DateTime(2026, 12, 31)),
        job('closed', last: DateTime(2026, 12, 1)),
        job('soon', last: DateTime(2026, 12, 12)),
        job('upcoming', from: DateTime(2027, 1, 5), last: DateTime(2027, 2, 3)),
        Notice(
            id: 'not-a-job',
            exam: 'x',
            year: 2026,
            kind: NoticeKind.result,
            title: 'x',
            published: DateTime(2026, 12, 1),
            sourceUrl: 'https://x.gov.in/'),
      ], now);
      expect(list.map((n) => n.id), ['soon', 'later', 'upcoming']);
    });
  });

  group('eligibility hint', () {
    test('age from the rule, with category relaxation', () {
      final n = job('a', age: rule);
      expect(jobFit(n, {'dob': '2002-08-15'}), Fit.likely);
      expect(jobFit(n, {'dob': '2006-01-01'}), Fit.tooYoung);
      expect(jobFit(n, {'dob': '1995-01-01'}), Fit.tooOld);
      expect(jobFit(n, {'dob': '1995-01-01', 'category': 'SC'}), Fit.likely);
      expect(jobFit(n, const {}), Fit.needDob);
    });

    test("a preset's age rule wins over the job's", () {
      final n = job('a', age: rule);
      final strict = AgeRule(
          cutoff: DateTime(2026, 7, 1), bornNotBefore: DateTime(2004, 1, 1), bornNotAfter: DateTime(2008, 1, 1));
      expect(jobFit(n, {'dob': '2002-08-15'}, presetAge: strict), Fit.tooOld);
    });

    test('qualification against the highest level filled', () {
      final n = job('a', qualification: 'ug');
      expect(jobFit(n, {'c10Board': 'CBSE', 'c12Board': 'CBSE'}), Fit.qualification);
      expect(jobFit(n, {'c12Board': 'CBSE', 'ugDegree': 'B.A.'}), Fit.likely);
      // Nothing filled: can't say no.
      expect(jobFit(n, const {}), Fit.likely);
      expect(highestLevel({'pgPercent': '70'}), 'pg');
      expect(highestLevel(const {}), isNull);
    });

    test('nothing to check', () => expect(jobFit(job('a'), const {}), Fit.unknown));
  });

  test('apply checklist lists empty core fields', () {
    expect(missingForApply({'fullName': 'A', 'dob': '2002-01-01'}), isNot(contains('fullName')));
    expect(missingForApply(const {}), containsAll(['fullName', 'dob', 'mobile', 'c10Board']));
  });

  group('feed', () {
    test('job blocks parse; a non-HTTPS apply link or unknown level is refused', () {
      Map<String, dynamic> n(Map<String, dynamic> jobJson) => {
            'id': 'x',
            'exam': 'X',
            'year': 2026,
            'kind': 'notification',
            'title': 'X',
            'published': '2026-12-01',
            'sourceUrl': 'https://x.gov.in/x.pdf',
            'job': jobJson,
          };
      final ok = Notice.fromJson(n({'org': 'B', 'posts': 5, 'applyFrom': '2026-12-05', 'applyUrl': 'https://x.gov.in/', 'otr': true}));
      expect(ok.job!.posts, 5);
      expect(ok.job!.otr, isTrue);
      expect(() => Notice.fromJson(n({'org': 'B', 'applyUrl': 'http://x.gov.in/'})), throwsFormatException);
      expect(() => Notice.fromJson(n({'org': 'B', 'qualification': 'phd'})), throwsFormatException);
    });

    test('every bundled job applies on a trusted official host or a listed application site', () {
      final feed = Feed.parse(File('assets/feed/feed.json').readAsStringSync());
      final catalog = PortalCatalog.fromJson(
          jsonDecode(File('assets/portals/portals.json').readAsStringSync()) as Map<String, dynamic>);
      final jobs = [for (final n in feed.notices) if (n.job != null) n];
      expect(jobs, isNotEmpty);
      for (final n in jobs) {
        final u = Uri.parse(n.job!.applyUrl!);
        expect(catalog.isTrusted(u) || feed.allowsApply(u), isTrue, reason: n.id);
        expect(n.dates[KeyDate.lastDate], isNotNull, reason: n.id);
      }
    });
  });

  testWidgets('jobs list shows status and fit; Apply only for open jobs on official hosts', (tester) async {
    final feed = Feed(version: 1, updated: DateTime.now(), notices: [
      job('open', last: DateTime.now().add(const Duration(days: 10)), age: rule),
      job('lookalike', last: DateTime.now().add(const Duration(days: 10)), applyUrl: 'https://apply-gov.example.com/'),
      job('next', from: DateTime.now().add(const Duration(days: 20)), last: DateTime.now().add(const Duration(days: 40))),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        feedRepositoryProvider.overrideWithValue(_FixedFeed(feed)),
        trackerRepositoryProvider.overrideWithValue(_MemTracker()),
        profileRepositoryProvider.overrideWithValue(_MemProfile({'dob': '2002-08-15'})),
        portalCatalogProvider.overrideWith((ref) async => const PortalCatalog([], ['.gov.in'])),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: JobsScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Open now (2)'), findsOneWidget);
    expect(find.text('Job open'), findsOneWidget);
    expect(find.text('Open · 10 days left'), findsNWidgets(2));
    expect(find.text('Likely eligible'), findsOneWidget);
    // The look-alike host gets no Apply button.
    expect(find.text('Apply'), findsOneWidget);

    await tester.tap(find.text('Upcoming'));
    await tester.pumpAndSettle();
    expect(find.text('Job next'), findsOneWidget);
    expect(find.textContaining('Opens '), findsOneWidget);
  });

  testWidgets('Apply on an application site listed in the feed: shown, without autofill', (tester) async {
    final feed = Feed(
      version: 1,
      updated: DateTime.now(),
      applyHosts: const {'apps.example.com'},
      notices: [
        job('listed', last: DateTime.now().add(const Duration(days: 10)), applyUrl: 'https://apps.example.com/Reg/Default.aspx'),
        job('other', last: DateTime.now().add(const Duration(days: 10)), applyUrl: 'https://other.example.com/'),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        feedRepositoryProvider.overrideWithValue(_FixedFeed(feed)),
        trackerRepositoryProvider.overrideWithValue(_MemTracker()),
        profileRepositoryProvider.overrideWithValue(_MemProfile({'dob': '2002-08-15'})),
        portalCatalogProvider.overrideWith((ref) async => const PortalCatalog([], ['.gov.in'])),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: JobsScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    // Only the listed site gets Apply.
    expect(find.text('Apply'), findsOneWidget);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.textContaining("ExamKit can't fill in this website's form"), findsOneWidget);
  });

  trackTests();
}

void trackTests() {
  testWidgets('after the form: Applied with the notice dates, once per cycle', (tester) async {
    final n = job('t', last: DateTime(2027, 1, 4));
    final tracker = _MemTracker();
    late WidgetRef r;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        feedRepositoryProvider.overrideWithValue(_FixedFeed(Feed(version: 1, updated: DateTime.now(), notices: [n]))),
        trackerRepositoryProvider.overrideWithValue(tracker),
      ],
      child: Consumer(builder: (_, ref, _) {
        r = ref;
        return const SizedBox();
      }),
    ));
    await tester.runAsync(() async {
      await trackJob(r, n, submitted: false);
      await trackJob(r, n, submitted: true);
    });
    expect(tracker.apps, hasLength(1));
    expect(tracker.apps.single.status, AppStatus.applied);
    expect(tracker.apps.single.dates[KeyDate.lastDate], DateTime(2027, 1, 4));
    expect(tracker.apps.single.examName, 'Job t');
  });
}

class _FixedFeed extends FeedRepository {
  _FixedFeed(this.feed) : super(rootBundle);
  final Feed feed;
  @override
  Future<Feed> load() async => feed;
  @override
  Future<FeedUpdate?> refreshIfDue() async => null;
  @override
  Future<FeedUpdate> refresh() async => FeedUpdate.upToDate;
}

class _MemTracker extends TrackerRepository {
  List<Application> apps = [];
  @override
  Future<List<Application>> load() async => apps;
  @override
  Future<List<Application>> save(List<Application> current, Application app) async {
    apps = [for (final a in current) a.id == app.id ? app : a];
    if (!apps.any((a) => a.id == app.id)) apps.add(app);
    return apps;
  }
}

class _MemProfile extends ProfileRepository {
  _MemProfile(this.values);
  Map<String, String> values;
  @override
  Future<Map<String, String>> load() async => values;
  @override
  Future<void> save(Map<String, String> v) async => values = v;
}
