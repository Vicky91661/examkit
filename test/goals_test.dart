import 'dart:convert';
import 'dart:io';

import 'package:examkit/features/account/data/account_service.dart';
import 'package:examkit/features/feed/data/feed_repository.dart';
import 'package:examkit/features/feed/data/job.dart';
import 'package:examkit/features/feed/data/notice.dart';
import 'package:examkit/features/goals/data/goals.dart';
import 'package:examkit/features/goals/presentation/goals_screen.dart';
import 'package:examkit/features/onboarding/welcome_screen.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Notice _job(String id, List<String> goals) => Notice(
      id: id,
      exam: id,
      year: 2026,
      kind: NoticeKind.notification,
      title: id,
      published: DateTime(2026, 12, 1),
      sourceUrl: 'https://example.gov.in/$id.pdf',
      job: JobInfo(org: 'Board', goals: goals),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('goals', () {
    test('ids are unique and found again', () {
      expect({for (final g in Goal.values) g.id}.length, Goal.values.length);
      for (final g in Goal.values) {
        expect(Goal.byId(g.id), g);
      }
      expect(Goal.byId('no-such-goal'), isNull);
    });

    test('jobs are kept for matching goals; no goals keeps all', () {
      final jobs = [_job('a', ['police']), _job('b', ['banking', 'state-jobs']), _job('c', ['from-the-future'])];
      expect(forGoals(jobs, {}).map((n) => n.id), ['a', 'b', 'c']);
      expect(forGoals(jobs, {Goal.police}).map((n) => n.id), ['a']);
      expect(forGoals(jobs, {Goal.stateJobs, Goal.police}).map((n) => n.id), ['a', 'b']);
      expect(goalsOf(jobs[2]), isEmpty); // unknown ids are ignored, not an error
    });

    test('goals follow their catalog exams', () {
      expect(goalExamIds({Goal.jee, Goal.banking}), {'nta-jee-main', 'ibps-po', 'ibps-clerk', 'sbi-po', 'sbi-clerk'});
    });

    group('state exams follow the student\'s own state', () {
      const states = {'bpsc-cce': 'Bihar', 'rpsc-ras': 'Rajasthan', 'br-police-si': 'Bihar', 'up-police-si': 'Uttar Pradesh'};

      test('only the home state\'s exams, plus every all-India one', () {
        final ids = goalExamIds({Goal.statePsc, Goal.police}, examStates: states, homeState: 'bihar ');
        expect(ids, containsAll(['bpsc-cce', 'br-police-si', 'ssc-gd', 'ssc-cpo-si']));
        expect(ids, isNot(contains('rpsc-ras')));
        expect(ids, isNot(contains('up-police-si')));
      });

      test('no state in the profile follows every exam', () {
        expect(goalExamIds({Goal.police}, examStates: states), containsAll(['br-police-si', 'up-police-si', 'ssc-gd']));
      });

      test('an exam whose state is not known yet is followed', () {
        expect(goalExamIds({Goal.statePsc}, homeState: 'Bihar'), containsAll(['bpsc-cce', 'rpsc-ras']));
      });

      test('home state: domicile first, then address state', () {
        expect(homeStateOf({'domicileState': 'Bihar', 'state': 'Delhi'}), 'Bihar');
        expect(homeStateOf({'state': ' Delhi '}), 'Delhi');
        expect(homeStateOf(const {}), '');
      });
    });

    test('every goal exam is in the catalog', () {
      final catalog = {
        for (final f in (jsonDecode(File('assets/specs/index.json').readAsStringSync())['exams'] as List))
          (jsonDecode(File('assets/specs/$f').readAsStringSync()) as Map)['id'],
      };
      for (final g in Goal.values) {
        expect(catalog, containsAll(g.examIds), reason: g.id);
      }
    });

    test('not asked yet is null; saved goals load back', () async {
      expect(await loadGoals(), isNull);
      await saveGoals({Goal.neet, Goal.upsc});
      expect(await loadGoals(), {Goal.neet, Goal.upsc});
      await saveGoals(const {});
      expect(await loadGoals(), isEmpty); // answered with "skip": not asked again
    });

    test('every bundled job is tagged with a known goal', () {
      final feed = Feed.parse(File('assets/feed/feed.json').readAsStringSync());
      for (final n in feed.notices.where((n) => n.job != null)) {
        expect(goalsOf(n), isNotEmpty, reason: n.id);
      }
    });
  });

  group('screens', () {
    Future<GoRouter> pump(WidgetTester tester, String start) async {
      final router = GoRouter(initialLocation: '/', routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('home')),
          routes: [
            GoRoute(path: 'welcome', builder: (_, _) => const WelcomeScreen()),
            GoRoute(path: 'goals', builder: (_, _) => const GoalsScreen()),
          ],
        ),
      ]);
      await tester.pumpWidget(ProviderScope(
        overrides: [authUserProvider.overrideWith((ref) => Stream.value(null))],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ));
      router.push(start);
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('welcome warns about skipping, and skip goes on to the app', (tester) async {
      await pump(tester, '/welcome');
      expect(find.text('Welcome to ExamKit'), findsOneWidget);
      expect(find.textContaining('if you uninstall the app'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      // The button is below the feature list: scroll to it first.
      await tester.ensureVisible(find.text('Skip for now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip for now'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('goals: pick, continue, saved', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await pump(tester, '/goals');
      expect(find.text('What are you preparing for?'), findsOneWidget);
      final cont = find.widgetWithText(FilledButton, 'Pick at least one');
      expect(tester.widget<FilledButton>(cont).onPressed, isNull);
      await tester.tap(find.text('Police (Constable, SI)'));
      await tester.tap(find.text('Banking (IBPS, SBI, RBI)'));
      await tester.pump();
      await tester.tap(find.text('Continue (2 selected)'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(await loadGoals(), {Goal.police, Goal.banking});
    });
  });

  test('following includes the exams of the goals', () async {
    SharedPreferences.setMockInitialValues({'goals': ['jee']});
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await c.read(goalsProvider.future);
    expect(c.read(followingProvider), contains('nta-jee-main'));
  });
}
