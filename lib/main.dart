import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import 'app/router.dart';
import 'core/security/app_lock.dart';
import 'core/storage/app_files.dart';
import 'features/account/data/account_service.dart';
import 'features/account/presentation/cloud_sync.dart';
import 'features/exams/data/exam_repository.dart';
import 'features/reminders/reminder_service.dart';
import 'features/vault/data/vault_repository.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await pdfrxFlutterInitialize();
  final firebaseReady = await initFirebase();
  final container = ProviderContainer(
    overrides: [firebaseReadyProvider.overrideWithValue(firebaseReady)],
  );
  unawaited(AppFiles.cleanOldExports());
  unawaited(VaultRepository.clearTemp());
  unawaited(container.read(examRepositoryProvider).refreshIfDue());
  runApp(UncontrolledProviderScope(container: container, child: const ExamKitApp()));
}

class ExamKitApp extends ConsumerWidget {
  const ExamKitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ThemeData theme(Brightness b) => ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F5BD3), brightness: b),
          useMaterial3: true,
          cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(vertical: 4)),
        );
    return MaterialApp.router(
      title: 'ExamKit',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      routerConfig: appRouter,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => AppLockGate(child: CloudSync(child: ReminderSync(child: child!))),
    );
  }
}
