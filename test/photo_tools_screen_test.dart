import 'dart:typed_data';

import 'package:examkit/core/pdf/photo_sheet.dart';
import 'package:examkit/features/profile/data/profile_repository.dart';
import 'package:examkit/features/tools/presentation/photo_maker_screen.dart';
import 'package:examkit/features/tools/presentation/photo_sheet_screen.dart';
import 'package:examkit/features/vault/data/vault_repository.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

class _MemProfile extends ProfileRepository {
  @override
  Future<Map<String, String>> load() async => {};
  @override
  Future<void> save(Map<String, String> v) async {}
}

Widget _app(Widget home) => ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(_MemProfile()),
        vaultBytesProvider.overrideWith((ref, type) async => null),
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
    );

void main() {
  testWidgets('photo maker opens on the pick step', (tester) async {
    await tester.pumpWidget(_app(const PhotoMakerScreen()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Passport & stamp photo maker'), findsOneWidget);
    expect(find.text('Pick photo'), findsOneWidget);
  });

  testWidgets('a photo from the maker prints uncropped, at its own height', (tester) async {
    // 35 mm wide, 45 mm photo + a signature panel: about 59 mm tall.
    final made = Uint8List.fromList(img.encodeJpg(img.Image(width: 413, height: 698)));
    await tester.pumpWidget(_app(PhotoSheetScreen(args: PhotoPrintArgs(made, size: PhotoSize.passport))));
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    // A plain passport photo fits 30 on A4; the taller one fits fewer.
    final tall = sheetGridMm(SheetPaper.a4, 35, 35 * 698 / 413);
    final fit = tall.cols * tall.rows;
    expect(fit, lessThan(30));
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.textContaining('of $fit'), 200, scrollable: list);
    expect(find.textContaining('of $fit'), findsOneWidget);
    const note = 'Already made to size: printed as it is, without cropping.';
    await tester.scrollUntilVisible(find.text(note), 200, scrollable: list);
    expect(find.text(note), findsOneWidget);
  });
}
