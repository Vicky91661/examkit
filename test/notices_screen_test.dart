import 'package:examkit/features/feed/data/feed_repository.dart';
import 'package:examkit/features/feed/data/notice.dart';
import 'package:examkit/features/feed/presentation/notices_screen.dart';
import 'package:examkit/features/tracker/data/application.dart';
import 'package:examkit/features/tracker/data/tracker_repository.dart';
import 'package:examkit/features/tracker/presentation/application_screen.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

Notice _notice(String id, String examId, String exam, {Map<KeyDate, DateTime> dates = const {}}) => Notice(
      id: id,
      examId: examId,
      exam: exam,
      year: 2027,
      kind: NoticeKind.notification,
      title: 'Title $id',
      published: DateTime.now().subtract(const Duration(days: 2)),
      dates: dates,
      sourceUrl: 'https://example.gov.in/$id.pdf',
    );

void main() {
  late _MemTracker tracker;
  final feed = Feed(version: 1, updated: DateTime.now(), notices: [
    _notice('cse', 'upsc-cse', 'UPSC CSE 2027', dates: {
      KeyDate.lastDate: DateTime(2027, 2, 2),
      KeyDate.examDate: DateTime(2027, 5, 23),
    }),
    _notice('neet', 'nta-neet-ug', 'NEET UG 2027'),
  ]);

  Future<ProviderContainer> pump(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        trackerRepositoryProvider.overrideWithValue(tracker),
        feedRepositoryProvider.overrideWithValue(_FixedFeed(feed)),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: home,
      ),
    ));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byWidget(home)));
  }

  setUp(() {
    tracker = _MemTracker();
    SharedPreferences.setMockInitialValues({'followedExams': ['upsc-cse']});
  });

  testWidgets('following tab shows followed exams, marked new, then seen', (tester) async {
    final c = await pump(tester, const NoticesScreen());
    expect(find.text('UPSC CSE 2027'), findsOneWidget);
    expect(find.text('NEET UG 2027'), findsNothing);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('2 Feb 2027'), findsOneWidget);
    expect(c.read(seenProvider).value, {'cse'});
    expect(c.read(newNoticesProvider), isEmpty);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('NEET UG 2027'), findsOneWidget);
  });

  testWidgets('application takes the official dates in one tap', (tester) async {
    tracker.apps = [
      Application(
        id: 'a1',
        seq: 1,
        examId: 'upsc-cse',
        examName: 'UPSC CSE',
        year: 2027,
        createdOn: DateTime(2026, 12, 1),
        dates: {KeyDate.lastDate: DateTime(2027, 2, 1)},
      ),
    ];
    await pump(tester, const ApplicationScreen(id: 'a1'));
    expect(find.text('Official dates'), findsOneWidget);
    expect(find.textContaining('yours: 1 Feb 2027'), findsOneWidget);

    await tester.ensureVisible(find.text('Use official dates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use official dates'));
    await tester.pumpAndSettle();
    expect(tracker.apps.single.dates, {
      KeyDate.lastDate: DateTime(2027, 2, 2),
      KeyDate.examDate: DateTime(2027, 5, 23),
    });
    expect(find.text('Official dates'), findsNothing);
  });
}
