import 'dart:convert';

import 'package:examkit/features/autofill/data/portals.dart';
import 'package:examkit/features/feed/data/notice.dart';
import 'package:examkit/features/tracker/data/application.dart';
import 'package:examkit/features/tracker/data/continue_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const catalog = PortalCatalog([
    Portal(id: 'upsc', name: 'UPSC Online', url: 'https://upsconline.gov.in/', exams: ['upsc-cse']),
  ], ['.gov.in']);

  Map<String, dynamic> notice(String id, String applyUrl, {String published = '2026-12-01', int year = 2027}) => {
        'id': id,
        'examId': 'upsc-cse',
        'exam': 'UPSC CSE $year',
        'year': year,
        'kind': 'notification',
        'title': 't',
        'published': published,
        'sourceUrl': 'https://upsc.gov.in/$id.pdf',
        'job': {'org': 'UPSC', 'applyUrl': applyUrl},
      };
  Feed feed(List<Map<String, dynamic>> notices, {List<String> hosts = const []}) => Feed.parse(
      jsonEncode({'version': 2, 'updated': '2026-12-01', 'notices': notices, 'applyHosts': hosts}));

  Application app({String? examId = 'upsc-cse', int year = 2027}) =>
      Application(id: 'a', seq: 1, examId: examId, examName: 'UPSC CSE', year: year, createdOn: DateTime(2026, 12, 1));

  test('the newest apply page for this exam and year wins', () {
    final f = feed([
      notice('old', 'https://old.upsc.gov.in/'),
      notice('new', 'https://new.upsc.gov.in/', published: '2026-12-05'),
      notice('other-year', 'https://y.upsc.gov.in/', published: '2026-12-09', year: 2026),
    ]);
    final link = continueLink(app(), f, catalog)!;
    expect(link.url, 'https://new.upsc.gov.in/');
    expect(link.canFill, isTrue);
  });

  test('a site allowed only by the feed opens but is not filled', () {
    final f = feed([notice('n', 'https://apps.cbexams.com/reg')], hosts: ['apps.cbexams.com']);
    final link = continueLink(app(), f, catalog)!;
    expect(link.url, 'https://apps.cbexams.com/reg');
    expect(link.canFill, isFalse);
  });

  test('an unknown site falls back to the official portal, then to nothing', () {
    final f = feed([notice('n', 'https://apps.cbexams.com/reg')]);
    expect(continueLink(app(), f, catalog)!.url, 'https://upsconline.gov.in/');
    expect(continueLink(app(), null, catalog)!.canFill, isTrue);
    expect(continueLink(app(examId: null), f, catalog), isNull);
  });
}
