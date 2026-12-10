import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:examkit/features/autofill/data/portals.dart';
import 'package:examkit/features/autofill/presentation/portal_list_screen.dart';

void main() {
  final catalog =
      PortalCatalog.fromJson(jsonDecode(File('assets/portals/portals.json').readAsStringSync()) as Map<String, dynamic>);
  final index = jsonDecode(File('assets/specs/index.json').readAsStringSync());
  final examIds = <String>{
    for (final f in (index as Map<String, dynamic>)['exams'] as List<dynamic>)
      (jsonDecode(File('assets/specs/$f').readAsStringSync()) as Map<String, dynamic>)['id'] as String,
  };

  test('every portal opens over https on a trusted host', () {
    expect(catalog.portals, isNotEmpty);
    for (final p in catalog.portals) {
      expect(catalog.isTrusted(Uri.parse(p.url)), isTrue, reason: p.url);
    }
  });

  test('portal ids are unique and linked exams exist', () {
    expect(catalog.portals.map((p) => p.id).toSet().length, catalog.portals.length);
    for (final p in catalog.portals) {
      for (final e in p.exams) {
        expect(examIds, contains(e), reason: '${p.id} → $e');
      }
    }
  });

  test('isTrusted rejects look-alikes and plain http', () {
    bool t(String u) => catalog.isTrusted(Uri.parse(u));
    expect(t('https://ssc.gov.in/login'), isTrue);
    expect(t('https://upsconline.gov.in/'), isTrue);
    expect(t('https://www.ibps.in/'), isTrue);
    expect(t('https://ibps.in/'), isTrue);
    expect(t('http://ssc.gov.in/'), isFalse);
    expect(t('https://ssc.gov.in.evil.com/'), isFalse);
    expect(t('https://fakegov.in/'), isFalse);
    expect(t('https://notibps.in/'), isFalse);
    expect(t('https://sbi.bank.in.example.org/'), isFalse);
    expect(catalog.isTrusted(null), isFalse);
  });

  test('forExam finds the portal for an exam', () {
    final withExam = catalog.portals.firstWhere((p) => p.exams.isNotEmpty);
    expect(catalog.forExam(withExam.exams.first)?.id, withExam.id);
    expect(catalog.forExam('no-such-exam'), isNull);
  });

  test('browse location keeps the url intact', () {
    final loc = Uri.parse(browseLocation('https://ssc.gov.in/a?b=1&c=2', 'SSC', examId: 'ssc-cgl'));
    expect(loc.path, '/browse');
    expect(loc.queryParameters['url'], 'https://ssc.gov.in/a?b=1&c=2');
    expect(loc.queryParameters['exam'], 'ssc-cgl');
    expect(Uri.parse(browseLocation('https://ssc.gov.in/', 'SSC')).queryParameters.containsKey('exam'), isFalse);
  });
}
