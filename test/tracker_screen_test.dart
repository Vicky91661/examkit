import 'package:examkit/features/tracker/data/application.dart';
import 'package:examkit/features/tracker/data/tracker_repository.dart';
import 'package:examkit/features/tracker/presentation/application_screen.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps applications in memory instead of the encrypted file.
class _MemTracker extends TrackerRepository {
  List<Application> apps = [];
  int writes = 0;

  @override
  Future<List<Application>> load() async => apps;

  @override
  Future<List<Application>> save(List<Application> current, Application app) async {
    writes++;
    final i = current.indexWhere((a) => a.id == app.id);
    apps = [...current];
    if (i < 0) {
      apps.add(app);
    } else {
      apps[i] = app;
    }
    return apps;
  }
}

void main() {
  late _MemTracker repo;

  Future<void> pump(WidgetTester tester, {bool viaButton = false}) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [trackerRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: viaButton
            ? Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const ApplicationScreen(id: 'a1'))),
                  child: const Text('open'),
                ),
              )
            : const ApplicationScreen(id: 'a1'),
      ),
    ));
    await tester.pumpAndSettle();
    if (viaButton) {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }
  }

  Future<void> scrollTo(WidgetTester tester, Finder f) =>
      tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);

  setUp(() {
    repo = _MemTracker()
      ..apps = [
        Application(
          id: 'a1',
          seq: 1,
          examName: 'Typed Exam',
          year: DateTime.now().year,
          createdOn: DateTime(2026, 12, 1),
        ),
      ];
  });

  testWidgets('an unsubmitted form says so and can be marked submitted', (tester) async {
    await pump(tester);
    expect(find.text('Form not submitted yet'), findsOneWidget);
    await tester.tap(find.text("I've submitted it"));
    await tester.pumpAndSettle();
    expect(repo.apps.single.status, AppStatus.applied);
    expect(find.text('Form not submitted yet'), findsNothing);
  });

  testWidgets('status, fee and typed numbers are saved', (tester) async {
    await pump(tester);
    expect(find.text('Typed Exam'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Applied'));
    await tester.pumpAndSettle();
    expect(repo.apps.single.status, AppStatus.applied);

    await tester.enterText(find.widgetWithText(TextField, 'Application number'), 'APP-42');
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.apps.single.applicationNo, '', reason: 'typing is saved after a pause');
    await tester.pump(const Duration(milliseconds: 700));
    expect(repo.apps.single.applicationNo, 'APP-42');

    await scrollTo(tester, find.widgetWithText(SwitchListTile, 'Fee paid'));
    await tester.ensureVisible(find.widgetWithText(SwitchListTile, 'Fee paid'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Fee paid'));
    await tester.pumpAndSettle();
    expect(repo.apps.single.feePaid, isTrue);
    expect(find.widgetWithText(TextField, 'Transaction / reference ID'), findsOneWidget);
  });

  testWidgets('leaving right after typing still saves', (tester) async {
    await pump(tester, viaButton: true);
    await scrollTo(tester, find.widgetWithText(TextField, 'Password hint'));
    await tester.enterText(find.widgetWithText(TextField, 'Password hint'), 'pet name');
    // Go back before the save delay runs out.
    Navigator.of(tester.element(find.byType(ApplicationScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(repo.apps.single.passwordHint, 'pet name');
  });

  testWidgets('a deleted application shows a message, not a crash', (tester) async {
    repo.apps = [];
    await pump(tester);
    expect(find.text('This application was deleted.'), findsOneWidget);
  });
}
