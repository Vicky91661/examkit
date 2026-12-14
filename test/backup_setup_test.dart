import 'dart:typed_data';

import 'package:examkit/features/account/data/account_service.dart';
import 'package:examkit/features/account/data/cloud_backup.dart';
import 'package:examkit/features/onboarding/backup_setup_screen.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store implements CloudStore {
  _Store({this.at});
  DateTime? at;
  @override
  Future<void> put(String uid, Uint8List bytes) async => at = DateTime.now();
  @override
  Future<Uint8List?> get(String uid) async => null;
  @override
  Future<DateTime?> updatedAt(String uid) async => at;
  @override
  Future<void> delete(String uid) async => at = null;
}

Future<void> _pump(WidgetTester tester, _Store store) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(initialLocation: '/setup', routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('home'))),
    GoRoute(path: '/setup', builder: (_, _) => const BackupSetupScreen()),
    GoRoute(path: '/goals', builder: (_, _) => const Scaffold(body: Text('goals'))),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      currentUidProvider.overrideWithValue('u1'),
      cloudStoreProvider.overrideWithValue(store),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('new account: asks for a passphrase twice and checks it', (tester) async {
    await _pump(tester, _Store());
    expect(find.text('Keep your data safe'), findsOneWidget);
    expect(find.text('Turn on cloud backup'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'short');
    await tester.tap(find.text('Turn on cloud backup'));
    await tester.pump();
    expect(find.textContaining('at least 8'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'long enough 1');
    await tester.enterText(find.byType(TextField).at(1), 'long enough 2');
    await tester.tap(find.text('Turn on cloud backup'));
    await tester.pump();
    expect(find.textContaining('do not match'), findsOneWidget);
  });

  testWidgets('skipping takes a second tap that says what is lost', (tester) async {
    await _pump(tester, _Store());
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Skip backup?'), findsOneWidget);

    // Changing their mind keeps them on the screen.
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Turn on cloud backup')));
    await tester.pumpAndSettle();
    expect(find.text('Keep your data safe'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip anyway'));
    await tester.pumpAndSettle();
    expect(find.text('goals'), findsOneWidget); // goals were never set
  });

  testWidgets('account with a backup: offers to restore it instead', (tester) async {
    await _pump(tester, _Store(at: DateTime(2026, 12, 1, 9, 30)));
    expect(find.text('Backup found'), findsOneWidget);
    expect(find.textContaining('1 Dec 2026'), findsOneWidget);
    expect(find.text('Restore'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
