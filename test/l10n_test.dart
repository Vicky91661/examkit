import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:examkit/core/imaging/face_check.dart';
import 'package:examkit/core/imaging/image_pipeline.dart';
import 'package:examkit/features/profile/data/profile_repository.dart';
import 'package:examkit/features/profile/data/profile_schema.dart';
import 'package:examkit/l10n/l10n.dart';
import 'package:examkit/l10n/labels.dart';

void main() {
  test('all six languages load, with plurals and placeholders filled', () async {
    expect(AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
        appLanguages.keys.toSet());
    for (final locale in AppLocalizations.supportedLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      expect(l.pagesCount(1), contains('1'), reason: locale.toString());
      expect(l.pagesCount(5), contains('5'), reason: locale.toString());
      expect(l.addDocInVault('X'), contains('X'), reason: locale.toString());
      expect(l.tooManyTries(30), contains('30'), reason: locale.toString());
    }
  });

  test('every profile field and section has a translation', () async {
    final hi = await AppLocalizations.delegate.load(const Locale('hi'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    for (final s in profileSections) {
      expect(hi.sectionTitle(s), isNot(s.title), reason: s.id);
      for (final f in s.fields) {
        expect(en.fieldLabel(f), f.label, reason: f.key);
        expect(hi.fieldLabel(f), isNot(f.label), reason: f.key);
      }
    }
  });

  test('codes map to text', () async {
    final hi = await AppLocalizations.delegate.load(const Locale('hi'));
    for (final p in PhotoProblem.values) {
      expect(hi.photoProblem(p), isNotEmpty);
    }
    expect(hi.error(const SpecUnreachable(50)), contains('50'));
    expect(hi.option('Male'), 'पुरुष');
    expect(hi.option('OBC (NCL)'), 'OBC (NCL)');
  });

  test('form values stay English whatever the app language', () {
    Intl.defaultLocale = 'hi';
    addTearDown(() => Intl.defaultLocale = null);
    expect(applyTransform('2004-03-09', 'date:dd MMM yyyy'), '09 Mar 2004');
  });
}
