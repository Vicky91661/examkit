import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:examkit/core/pdf/photo_sheet.dart';
import 'package:examkit/features/eligibility/age_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  group('age', () {
    test('completed years, months, days', () {
      expect(ageOn(DateTime(2004, 3, 9), DateTime(2026, 8, 1)), (years: 22, months: 4, days: 23));
      expect(ageOn(DateTime(2004, 8, 1), DateTime(2026, 8, 1)), (years: 22, months: 0, days: 0));
      expect(ageOn(DateTime(2004, 8, 2), DateTime(2026, 8, 1)), (years: 21, months: 11, days: 30));
    });

    // IBPS PO 2025: 20–30 years on 01.08.2025 = born 02.08.1995 to 01.08.2005.
    final ibps = AgeRule.fromAges(cutoff: DateTime(2025, 8, 1), minAge: 20, maxAge: 30);

    test('age range turns into the notification\'s birth-date window', () {
      expect(ibps.bornNotBefore, DateTime(1995, 8, 2));
      expect(ibps.bornNotAfter, DateTime(2005, 8, 1));
    });

    test('edges are inclusive', () {
      expect(checkAge(DateTime(1995, 8, 2), ibps).verdict, AgeVerdict.eligible);
      expect(checkAge(DateTime(2005, 8, 1), ibps).verdict, AgeVerdict.eligible);
      expect(checkAge(DateTime(1995, 8, 1), ibps).verdict, AgeVerdict.tooOld);
      expect(checkAge(DateTime(2005, 8, 2), ibps).verdict, AgeVerdict.tooYoung);
    });

    test('category and PwD relaxation extend the upper limit only', () {
      final dob = DateTime(1992, 1, 1); // 33 on the cutoff
      expect(checkAge(dob, ibps).verdict, AgeVerdict.tooOld);
      expect(checkAge(dob, ibps, category: 'OBC (NCL)').verdict, AgeVerdict.tooOld);
      final sc = checkAge(dob, ibps, category: 'SC');
      expect(sc.verdict, AgeVerdict.eligible);
      expect(sc.relaxationYears, 5);
      expect(sc.earliestDob, DateTime(1990, 8, 2));
      final obcPwd = checkAge(DateTime(1983, 1, 1), ibps, category: 'OBC (NCL)', pwd: true);
      expect(obcPwd.relaxationYears, 13);
      expect(obcPwd.verdict, AgeVerdict.eligible);
      expect(checkAge(DateTime(2006, 1, 1), ibps, category: 'SC').verdict, AgeVerdict.tooYoung);
      expect(checkAge(dob, ibps, category: 'EWS').relaxationYears, 0);
    });

    test('no upper limit, e.g. NEET minimum age only', () {
      final neet = AgeRule.fromJson({'cutoff': '2027-12-31', 'bornNotAfter': '2010-12-31'});
      expect(checkAge(DateTime(1990, 1, 1), neet).verdict, AgeVerdict.eligible);
      expect(checkAge(DateTime(2011, 1, 1), neet).verdict, AgeVerdict.tooYoung);
    });

    test('women-specific limits and domicile (Bihar SI 09/2026)', () {
      final rule = AgeRule.fromJson({
        'cutoff': '2025-08-01', 'bornNotBefore': '1988-08-02', 'bornNotAfter': '2005-08-01',
        'domicile': 'Bihar',
        'relaxation': {'General (UR)|F': 3, 'OBC (NCL)': 3, 'SC': 5, 'ST': 5},
      });
      expect(rule.dependsOnGender, isTrue);
      final dob = DateTime(1986, 1, 1); // 39 on the cutoff
      expect(checkAge(dob, rule, category: 'General (UR)').verdict, AgeVerdict.tooOld);
      expect(checkAge(dob, rule, category: 'General (UR)', female: true).verdict, AgeVerdict.eligible);
      expect(checkAge(dob, rule, category: 'OBC (NCL)').verdict, AgeVerdict.eligible);
      // Women's key falls back to the plain category key.
      expect(checkAge(dob, rule, category: 'OBC (NCL)', female: true).relaxationYears, 3);
      // Candidates from other states get no relaxation at all.
      expect(checkAge(dob, rule, category: 'OBC (NCL)', domiciled: false).verdict, AgeVerdict.tooOld);
      expect(checkAge(dob, rule, category: 'General (UR)', female: true, domiciled: false).verdict,
          AgeVerdict.tooOld);
      expect(checkAge(DateTime(1984, 1, 1), rule, category: 'SC').verdict, AgeVerdict.eligible);
      expect(checkAge(DateTime(1982, 1, 1), rule, category: 'SC').verdict, AgeVerdict.tooOld);
    });

    test('total relaxation cap (MPPSC: never above 45)', () {
      final rule = AgeRule.fromJson({
        'cutoff': '2026-01-01', 'bornNotBefore': '1986-01-02', 'bornNotAfter': '2005-01-01',
        'relaxation': {'SC': 5}, 'pwd': 5, 'maxRelax': 5,
      });
      expect(checkAge(DateTime(1990), rule, category: 'SC', pwd: true).relaxationYears, 5);
    });

    test('29 February birthdays', () {
      final r = AgeRule.fromAges(cutoff: DateTime(2027, 2, 28), minAge: 21);
      expect(r.bornNotAfter, DateTime(2006, 2, 28));
      expect(checkAge(DateTime(2004, 2, 29), r).verdict, AgeVerdict.eligible);
    });
  });

  test('preset age rules parse and are a sensible window', () {
    var withAge = 0;
    for (final f in Directory('assets/specs').listSync().whereType<File>()) {
      if (f.path.endsWith('index.json')) continue;
      final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      if (j['age'] == null) continue;
      withAge++;
      final r = AgeRule.fromJson(j['age'] as Map<String, dynamic>);
      expect(r.label, isNotNull, reason: f.path);
      expect(r.bornNotBefore ?? r.bornNotAfter, isNotNull, reason: f.path);
      if (r.bornNotBefore != null) {
        if (r.bornNotAfter != null) {
          expect(r.bornNotBefore!.isBefore(r.bornNotAfter!), isTrue, reason: f.path);
        }
        final maxAge = ageOn(r.bornNotBefore!, r.cutoff).years;
        // Agniveer: the oldest eligible applicant is 20–21.
        expect(maxAge, inInclusiveRange(20, 46), reason: f.path);
      }
      if (r.bornNotAfter != null) {
        final minAge = ageOn(r.bornNotAfter!, r.cutoff).years;
        expect(minAge, inInclusiveRange(16, 30), reason: f.path);
      }
    }
    expect(withAge, greaterThanOrEqualTo(5));
  });

  group('photo sheet', () {
    test('grid fits the paper and picks the better orientation', () {
      expect(sheetGrid(SheetPaper.a4, PhotoSize.passport), (cols: 5, rows: 6, landscape: false));
      final small = sheetGrid(SheetPaper.photo4x6, PhotoSize.passport);
      expect(small.cols * small.rows, 6);
      for (final paper in SheetPaper.values) {
        for (final size in PhotoSize.values) {
          final g = sheetGrid(paper, size);
          final pw = g.landscape ? paper.heightMm : paper.widthMm;
          final ph = g.landscape ? paper.widthMm : paper.heightMm;
          expect(2 * paper.marginMm + g.cols * size.widthMm + (g.cols - 1) * 3, lessThanOrEqualTo(pw));
          expect(2 * paper.marginMm + g.rows * size.heightMm + (g.rows - 1) * 3, lessThanOrEqualTo(ph));
          expect(g.cols * g.rows, greaterThan(0));
        }
      }
    });

    test('print photo is the exact 300 dpi size, with and without a name strip', () async {
      final src = Uint8List.fromList(img.encodeJpg(img.Image(width: 1200, height: 1600)));
      for (final strip in [false, true]) {
        final out = img.decodeJpg(await preparePrintPhoto(src, PhotoSize.passport,
            name: strip ? 'Asha Kumari' : null, date: strip ? '10/12/2026' : null))!;
        expect((out.width, out.height), (413, 531));
      }
    });

    test('sheet PDF is produced', () async {
      final src = Uint8List.fromList(img.encodeJpg(img.Image(width: 413, height: 531)));
      final pdf = await photoSheetPdf(src, PhotoSize.passport, SheetPaper.a4);
      expect(String.fromCharCodes(pdf.sublist(0, 5)), '%PDF-');
      // A few copies, or more than fit (clamped), still make one page.
      for (final count in [1, 6, 99]) {
        final few = await photoSheetPdf(src, PhotoSize.passport, SheetPaper.a4, count: count);
        expect(String.fromCharCodes(few.sublist(0, 5)), '%PDF-');
      }
    });
  });
}
