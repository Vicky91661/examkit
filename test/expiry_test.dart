import 'package:examkit/features/reminders/expiry_plan.dart';
import 'package:examkit/features/vault/data/vault_doc.dart';
import 'package:examkit/features/vault/data/vault_repository.dart';
import 'package:flutter_test/flutter_test.dart';

VaultDoc doc(DocType t, {DateTime? issued, DateTime? until, String path = 'p'}) =>
    VaultDoc(type: t, path: path, addedOn: DateTime(2026, 1, 1), issuedOn: issued, validUntil: until);

void main() {
  group('expiresOn', () {
    test('EWS/NCL/income: 31 March ending the financial year of issue', () {
      expect(doc(DocType.ewsCentral, issued: DateTime(2026, 5, 4)).expiresOn, DateTime(2027, 3, 31));
      expect(doc(DocType.nclState, issued: DateTime(2026, 2, 1)).expiresOn, DateTime(2026, 3, 31));
      expect(doc(DocType.income, issued: DateTime(2026, 4, 1)).expiresOn, DateTime(2027, 3, 31));
      expect(doc(DocType.income).expiresOn, isNull);
    });

    test('a printed valid-till date wins, for any certificate', () {
      expect(doc(DocType.ewsState, issued: DateTime(2026, 5, 4), until: DateTime(2026, 11, 3)).expiresOn,
          DateTime(2026, 11, 3));
      expect(doc(DocType.caste, until: DateTime(2030, 1, 1)).expiresOn, DateTime(2030, 1, 1));
      expect(doc(DocType.caste, issued: DateTime(2010, 1, 1)).expiresOn, isNull);
    });

    test('lapses the day after; "soon" means within 30 days', () {
      final d = doc(DocType.ewsCentral, issued: DateTime(2026, 5, 4)); // till 31 Mar 2027
      expect(d.isOutdated(DateTime(2027, 3, 31, 23, 59)), isFalse);
      expect(d.isOutdated(DateTime(2027, 4, 1)), isTrue);
      expect(d.expiresSoon(DateTime(2027, 3, 1)), isTrue);
      expect(d.expiresSoon(DateTime(2027, 2, 28)), isFalse);
      expect(d.expiresSoon(DateTime(2027, 4, 2)), isFalse, reason: 'already lapsed, not "soon"');
    });

    test('a slot counts its newest certificate', () {
      final old = doc(DocType.ewsCentral, issued: DateTime(2025, 6, 1), path: 'a');
      final fresh = doc(DocType.ewsCentral, issued: DateTime(2026, 6, 1), path: 'b');
      final files = <DocType, List<VaultDoc>>{DocType.ewsCentral: [fresh, old]};
      expect(files.expiresOn(DocType.ewsCentral), DateTime(2027, 3, 31));
      expect(files.isOutdated(DocType.ewsCentral, DateTime(2026, 12, 10)), isFalse);
      expect(<DocType, List<VaultDoc>>{DocType.ewsCentral: [old]}.isOutdated(DocType.ewsCentral, DateTime(2026, 12, 10)),
          isTrue);
      expect(files.expiresSoon(DocType.ewsCentral, DateTime(2027, 3, 10)), isTrue);
    });

    test('validUntil survives JSON and can be cleared', () {
      final d = doc(DocType.nclState, until: DateTime(2027, 3, 31));
      expect(d.toJson()['validUntil'], '2027-03-31');
      expect(VaultDoc.fromJson(d.toJson()).validUntil, DateTime(2027, 3, 31));
      expect(d.withValidUntil(null).validUntil, isNull);
      expect(d.withIssuedOn(DateTime(2026, 5, 1)).validUntil, DateTime(2027, 3, 31));
    });
  });

  group('planReminders', () {
    test('30 days, 7 days before and the day after, at 10:00', () {
      final files = {DocType.ewsCentral: [doc(DocType.ewsCentral, issued: DateTime(2026, 5, 4))]};
      final plan = planReminders(files, DateTime(2026, 12, 10));
      expect(plan.map((r) => (r.kind, r.at)), [
        (ReminderKind.monthBefore, DateTime(2027, 3, 1, 10)),
        (ReminderKind.weekBefore, DateTime(2027, 3, 24, 10)),
        (ReminderKind.expired, DateTime(2027, 4, 1, 10)),
      ]);
    });

    test('past reminders are dropped; undated slots get none', () {
      final files = {
        DocType.ewsCentral: [doc(DocType.ewsCentral, issued: DateTime(2026, 5, 4))],
        DocType.caste: [doc(DocType.caste, issued: DateTime(2020, 1, 1))],
        DocType.income: [doc(DocType.income)],
      };
      final plan = planReminders(files, DateTime(2027, 3, 26));
      expect(plan.map((r) => r.kind), [ReminderKind.expired]);
      expect(planReminders(files, DateTime(2027, 4, 2)), isEmpty);
    });

    test('ids are unique and stable', () {
      final ids = allReminderIds.toList();
      expect(ids.toSet().length, ids.length);
      expect(PlannedReminder.idFor(DocType.income, ReminderKind.expired),
          PlannedReminder.idFor(DocType.income, ReminderKind.expired));
    });
  });
}
