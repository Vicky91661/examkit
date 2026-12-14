import 'dart:typed_data';

import 'package:examkit/features/tools/presentation/resize_screen.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  // A picked photo must show up: its size is read in a background isolate,
  // and that must not drag the screen's State along (which can't be sent).
  testWidgets('a picked photo is shown with its size', (tester) async {
    final png = Uint8List.fromList(img.encodePng(img.Image(width: 30, height: 40)));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: ResizeScreen(initial: png),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('30×40'), findsOneWidget);
  });
}
