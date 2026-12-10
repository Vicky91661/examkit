import 'package:examkit/features/autofill/data/form_fill.dart';
import 'package:examkit/features/autofill/data/saved_answers.dart';
import 'package:examkit/features/profile/data/profile_repository.dart';
import 'package:examkit/features/profile/presentation/saved_answers_screen.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemProfile extends ProfileRepository {
  _MemProfile(this.values);
  Map<String, String> values;
  @override
  Future<Map<String, String>> load() async => values;
  @override
  Future<void> save(Map<String, String> v) async => values = v;
}

void main() {
  testWidgets('saved answers can be corrected and deleted; the profile stays', (tester) async {
    FormFieldInfo f(String label) => FormFieldInfo(ref: label, tag: 'input', label: label);
    final repo = _MemProfile(remember({'fullName': 'Asha Verma'}, [
      Learned(f("Father's occupation"), 'Farmer'),
      Learned(f('Preferred exam city'), 'Patna'),
    ], DateTime(2026, 12, 10)));
    await tester.pumpWidget(ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(
        locale: Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: SavedAnswersScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Farmer'), findsOneWidget);
    expect(find.text('Patna'), findsOneWidget);

    await tester.tap(find.text('Farmer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Teacher');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(savedAnswers(repo.values)["fathers occupation"]!.value, 'Teacher');

    await tester.tap(find.byTooltip('Delete').last);
    await tester.pumpAndSettle();
    expect(savedAnswers(repo.values).keys, ['fathers occupation']);
    expect(repo.values['fullName'], 'Asha Verma');
  });
}
