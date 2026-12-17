import 'package:examkit/features/vault/data/vault_doc.dart';
import 'package:examkit/features/vault/data/vault_repository.dart';
import 'package:examkit/l10n/gen/app_localizations.dart';
import 'package:examkit/l10n/labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the exam upload sources are image-only; the Hindi signature is optional', () {
    expect(DocType.values.where((t) => t.imageOnly).toSet(),
        {DocType.photo, DocType.signature, DocType.signatureHindi, DocType.leftThumb, DocType.declaration});
    expect(DocType.essentialUploads.toSet(),
        {DocType.photo, DocType.signature, DocType.leftThumb, DocType.declaration});
  });

  test('every group has documents and every document has one group', () {
    for (final g in DocGroup.values) {
      expect(DocType.inGroup(g), isNotEmpty, reason: g.name);
    }
    expect(DocGroup.values.expand(DocType.inGroup).length, DocType.values.length);
  });

  test('yearly-renewal note is only on income, NCL and EWS certificates', () {
    expect(DocType.values.where((t) => t.renewsYearly).toSet(), {
      DocType.income, DocType.nclCentral, DocType.nclState, DocType.ewsCentral, DocType.ewsState,
    });
  });

  test('VaultDoc keeps the PDF extension through JSON', () {
    final d = VaultDoc(type: DocType.caste, path: '/x/caste_1.enc', addedOn: DateTime(2026, 12, 10), ext: '.pdf');
    final back = VaultDoc.fromJson(d.toJson());
    expect(back.type, DocType.caste);
    expect(back.isPdf, isTrue);
    expect(VaultDoc.fromJson({'type': 'photo', 'path': 'a', 'addedOn': '2026-01-01T00:00:00.000'}).isPdf, isFalse);
  });

  test('every document has a distinct, non-empty label and hint in every language', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      final labels = DocType.values.map(l.docLabel).toList();
      expect(labels.toSet().length, labels.length, reason: '${locale.languageCode} has duplicate labels');
      for (final t in DocType.values) {
        expect(l.docHint(t).trim(), isNotEmpty, reason: '${locale.languageCode} ${t.name}');
      }
      for (final g in DocGroup.values) {
        expect(l.docGroupLabel(g).trim(), isNotEmpty);
      }
    }
  });

  test('financial year starts on 1 April', () {
    expect(financialYearStart(DateTime(2026, 12, 10)), DateTime(2026, 4, 1));
    expect(financialYearStart(DateTime(2027, 3, 31)), DateTime(2026, 4, 1));
    expect(financialYearStart(DateTime(2027, 4, 1)), DateTime(2027, 4, 1));
  });

  test('outdated only for yearly certificates issued before the financial year', () {
    final now = DateTime(2026, 12, 10);
    VaultDoc doc(DocType t, DateTime? issued) =>
        VaultDoc(type: t, path: 'x', addedOn: now, issuedOn: issued);
    expect(doc(DocType.ewsCentral, DateTime(2026, 3, 31)).isOutdated(now), isTrue);
    expect(doc(DocType.ewsCentral, DateTime(2026, 4, 1)).isOutdated(now), isFalse);
    expect(doc(DocType.ewsCentral, null).isOutdated(now), isFalse);
    expect(doc(DocType.caste, DateTime(2010, 1, 1)).isOutdated(now), isFalse);
  });

  test('issue date survives JSON and old entries without it still load', () {
    final d = VaultDoc(type: DocType.income, path: 'p', addedOn: DateTime(2026, 12, 10), issuedOn: DateTime(2026, 5, 4));
    expect(d.toJson()['issuedOn'], '2026-05-04');
    expect(VaultDoc.fromJson(d.toJson()).issuedOn, DateTime(2026, 5, 4));
    expect(VaultDoc.fromJson({'type': 'income', 'path': 'p', 'addedOn': '2026-01-01T00:00:00.000'}).issuedOn, isNull);
    expect(d.withIssuedOn(null).issuedOn, isNull);
  });

  group('several files per slot', () {
    final now = DateTime(2026, 12, 10);
    VaultDoc f(DocType t, String path, [DateTime? issued]) =>
        VaultDoc(type: t, path: path, addedOn: now, issuedOn: issued);

    test('primary is the first file; has and all see every file', () {
      final VaultFiles v = {
        DocType.photo: [f(DocType.photo, 'p')],
        DocType.class12: [f(DocType.class12, 'a'), f(DocType.class12, 'b')],
      };
      expect(v.primary(DocType.class12)!.path, 'a');
      expect(v.has(DocType.class12), isTrue);
      expect(v.has(DocType.class10), isFalse);
      expect(v.primary(DocType.class10), isNull);
      expect(v.all.map((d) => d.path), ['p', 'a', 'b']);
    });

    test('slot is outdated only when its newest dated file is', () {
      final old = f(DocType.ewsCentral, 'old', DateTime(2025, 6, 1));
      final fresh = f(DocType.ewsCentral, 'new', DateTime(2026, 6, 1));
      final undated = f(DocType.ewsCentral, 'x');
      expect(<DocType, List<VaultDoc>>{DocType.ewsCentral: [old]}.isOutdated(DocType.ewsCentral, now), isTrue);
      expect(<DocType, List<VaultDoc>>{DocType.ewsCentral: [old, fresh]}.isOutdated(DocType.ewsCentral, now), isFalse);
      expect(<DocType, List<VaultDoc>>{DocType.ewsCentral: [fresh, old]}.isOutdated(DocType.ewsCentral, now), isFalse);
      expect(<DocType, List<VaultDoc>>{DocType.ewsCentral: [undated]}.isOutdated(DocType.ewsCentral, now), isFalse);
      expect(<DocType, List<VaultDoc>>{DocType.caste: [f(DocType.caste, 'c', DateTime(2001))]}
          .isOutdated(DocType.caste, now), isFalse);
    });

    test('reordered moves one file and leaves bad moves alone', () {
      final a = f(DocType.class12, 'a'), b = f(DocType.class12, 'b'), c = f(DocType.class12, 'c');
      final VaultFiles v = {DocType.class12: [a, b, c], DocType.photo: [f(DocType.photo, 'p')]};
      List<String> order(VaultFiles x) => x[DocType.class12]!.map((d) => d.path).toList();
      expect(order(reordered(v, DocType.class12, 0, 2)), ['b', 'c', 'a']);
      expect(order(reordered(v, DocType.class12, 2, 0)), ['c', 'a', 'b']);
      expect(order(reordered(v, DocType.class12, 1, 0)), ['b', 'a', 'c']);
      expect(identical(reordered(v, DocType.class12, 1, 1), v), isTrue);
      expect(identical(reordered(v, DocType.class12, 0, 3), v), isTrue);
      expect(identical(reordered(v, DocType.class10, 0, 1), v), isTrue);
      expect(order(v), ['a', 'b', 'c'], reason: 'input is not changed');
      expect(reordered(v, DocType.class12, 0, 1)[DocType.photo], v[DocType.photo]);
    });
  });
}
