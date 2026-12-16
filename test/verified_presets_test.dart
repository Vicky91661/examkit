import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Milestone 5 rule: a preset may only claim `verified: true` when it names the
/// official document it was checked against and the date of that check.
void main() {
  final index = jsonDecode(File('assets/specs/index.json').readAsStringSync())
      as Map<String, dynamic>;
  for (final f in (index['exams'] as List).cast<String>()) {
    final j = jsonDecode(File('assets/specs/$f').readAsStringSync())
        as Map<String, dynamic>;
    test('$f: verified presets cite an official source and a check date', () {
      if (j['verified'] != true) return;
      expect(DateTime.tryParse(j['lastVerified'] as String), isNotNull);
      final url = Uri.parse(j['sourceUrl'] as String);
      expect(url.scheme, 'https');
      // Official hosts only: government domains, or the recruiting body's own site.
      expect(
          RegExp(r'(\.gov\.in|\.nic\.in|^www\.ibps\.in|^sbi\.bank\.in|^slprbassam\.in|^ukssscrecruitment\.in|^apply\.tnpscexams\.in|^bseodisha\.ac\.in|^bseh\.org\.in)$').hasMatch(url.host),
          isTrue,
          reason: url.host);
      final notes = (j['notes'] as List).cast<String>();
      expect(notes.any((n) => n.contains('approximate')), isFalse,
          reason: 'drop the "approximate" disclaimer once verified');
    });
  }
}
