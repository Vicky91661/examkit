/// Reads Master Profile values out of OCR text from an Aadhaar card or a
/// Class 10/12 marksheet. Pure Dart: the input is the recognised text as
/// rows (top to bottom, a row's pieces joined left to right), the output is
/// suggestions the student confirms one by one. When a value isn't clearly
/// there, nothing is suggested.
library;

import '../../profile/data/boards.dart';

/// An Aadhaar photo may show the front, the back or both (e-Aadhaar).
enum OcrDocKind { aadhaar, class10, class12 }

class OcrSuggestion {
  const OcrSuggestion(this.key, this.value);

  /// Master Profile key.
  final String key;
  final String value;

  @override
  String toString() => '$key=$value';
}

List<OcrSuggestion> parseDocument(OcrDocKind kind, List<String> rows) => switch (kind) {
      OcrDocKind.aadhaar => _merge([...parseAadhaarFront(rows), ...parseAadhaarBack(rows)]),
      OcrDocKind.class10 => parseMarksheet(rows, class12: false),
      OcrDocKind.class12 => parseMarksheet(rows, class12: true),
    };

/// First value per key wins.
List<OcrSuggestion> _merge(List<OcrSuggestion> all) {
  final seen = <String>{};
  return [for (final s in all) if (seen.add(s.key)) s];
}

// ---------------------------------------------------------------- rows

/// A recognised line and its box, as ML Kit gives it.
class OcrLine {
  const OcrLine(this.text, this.left, this.top, this.right, this.bottom);
  final String text;
  final double left, top, right, bottom;
  double get height => bottom - top;
}

/// Joins lines that sit on the same printed row, so a label in one column
/// and its value in another ("Name of Candidate" … "RAHUL KUMAR") read as
/// one row. Rows come top to bottom, pieces left to right.
List<String> rowsFromLines(List<OcrLine> lines) {
  final sorted = [...lines.where((l) => l.text.trim().isNotEmpty)]
    ..sort((a, b) => (a.top + a.bottom).compareTo(b.top + b.bottom));
  final rows = <List<OcrLine>>[];
  for (final line in sorted) {
    final row = rows.isEmpty ? null : rows.last;
    if (row != null && _sameRow(row, line)) {
      row.add(line);
    } else {
      rows.add([line]);
    }
  }
  return [
    for (final r in rows) (r..sort((a, b) => a.left.compareTo(b.left))).map((l) => l.text.trim()).join('  '),
  ];
}

bool _sameRow(List<OcrLine> row, OcrLine line) {
  final top = row.map((l) => l.top).reduce((a, b) => a > b ? a : b);
  final bottom = row.map((l) => l.bottom).reduce((a, b) => a < b ? a : b);
  final overlap = (bottom < line.bottom ? bottom : line.bottom) - (top > line.top ? top : line.top);
  final h = row.first.height < line.height ? row.first.height : line.height;
  return h > 0 && overlap > h * 0.5;
}

// ---------------------------------------------------------------- shared

final _devanagari = RegExp(r'[ऀ-ॿ]');
final _latinLetters = RegExp(r'[A-Za-z]');

String _clean(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

/// "RAHUL KUMAR" → "Rahul Kumar"; mixed case is kept as printed.
String titleCase(String s) {
  final t = _clean(s);
  if (t != t.toUpperCase()) return t;
  return t
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0] + w.substring(1).toLowerCase())
      .join(' ')
      .replaceAllMapped(RegExp(r'([.\-])([a-z])'), (m) => '${m[1]}${m[2]!.toUpperCase()}');
}

/// A plausible personal name: letters, spaces, dots; 2–5 words.
bool _looksLikeName(String s) {
  final t = _clean(s);
  if (t.length < 3 || t.length > 60) return false;
  if (!RegExp(r"^[A-Za-z][A-Za-z .']*$").hasMatch(t)) return false;
  final words = t.split(' ').where((w) => w.isNotEmpty).length;
  return words >= 1 && words <= 5;
}

/// dd/mm/yyyy, dd-mm-yyyy or dd.mm.yyyy → yyyy-MM-dd, if a real date.
String? _isoDate(String s) {
  final m = RegExp(r'\b(\d{1,2})\s*[/\-.]\s*(\d{1,2})\s*[/\-.]\s*((?:19|20)\d{2})\b').firstMatch(s);
  if (m == null) return null;
  final d = int.parse(m[1]!), mo = int.parse(m[2]!), y = int.parse(m[3]!);
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
  final dt = DateTime(y, mo, d);
  if (dt.month != mo || dt.day != d) return null;
  return '${y.toString().padLeft(4, '0')}-${mo.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
}

/// The text after [label] on its row (past ":" or "-"), or the next row's
/// text when the label stands alone.
String? _valueAfter(List<String> rows, RegExp label) {
  for (var i = 0; i < rows.length; i++) {
    final m = label.firstMatch(rows[i]);
    if (m == null) continue;
    var rest = rows[i].substring(m.end).replaceFirst(RegExp(r'^\s*[:\-–.]*\s*'), '');
    // Another label later on the row ends this value.
    rest = rest.split(RegExp(r"\s{2,}(?=[A-Z][a-z]+(?:'s)?\s+[A-Z]?[a-z]*\s*:)")).first;
    rest = _clean(rest);
    if (rest.isNotEmpty) return rest;
    if (i + 1 < rows.length) return _clean(rows[i + 1]);
  }
  return null;
}

// ---------------------------------------------------------------- Aadhaar

/// Verhoeff check used by UIDAI: rejects misread Aadhaar numbers.
bool verhoeffValid(String digits) {
  const d = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
    [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
    [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
    [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
    [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
    [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
    [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
    [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
    [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
  ];
  const p = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
    [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
    [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
    [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
    [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
    [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
    [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
  ];
  var c = 0;
  final rev = digits.split('').reversed.toList();
  for (var i = 0; i < rev.length; i++) {
    c = d[c][p[i % 8][int.parse(rev[i])]];
  }
  return c == 0;
}

/// Last 4 digits of the Aadhaar number: from a full number that passes the
/// checksum, or from a masked one ("XXXX XXXX 1234"). The 16-digit VID is
/// skipped. Only these 4 digits are ever kept.
String? aadhaarLast4(List<String> rows) {
  for (final r in rows) {
    if (RegExp(r'\bVID\b', caseSensitive: false).hasMatch(r)) continue;
    for (final m in RegExp(r'(?<![\dXx*])([\dXx*]{4})\s?([\dXx*]{4})\s?(\d{4})(?![\dXx*])').allMatches(r)) {
      final all = '${m[1]}${m[2]}${m[3]}';
      final masked = RegExp(r'[Xx*]').hasMatch(all);
      if (masked) {
        if (RegExp(r'^[Xx*]{8}$').hasMatch('${m[1]}${m[2]}')) return m[3];
        continue;
      }
      if (all[0] == '0' || all[0] == '1') continue;
      if (verhoeffValid(all)) return m[3];
    }
  }
  return null;
}

/// Hides Aadhaar numbers (and 16-digit VIDs) in text shown on screen,
/// keeping the last 4 digits: "2345 6789 0124" → "XXXX XXXX 0124".
String maskIdNumbers(String text) => text
    .replaceAllMapped(RegExp(r'(?<!\d)\d{4}\s?\d{4}\s?\d{4}\s?(\d{4})(?!\d)'), (m) => 'XXXX XXXX XXXX ${m[1]}')
    .replaceAllMapped(RegExp(r'(?<!\d)\d{4}\s?\d{4}\s?(\d{4})(?!\d)'), (m) => 'XXXX XXXX ${m[1]}');

List<OcrSuggestion> parseAadhaarFront(List<String> rows) {
  final out = <OcrSuggestion>[];
  final dobRe = RegExp(r'(DOB|D\.O\.B|Date of Birth|जन्म तिथि|Year of Birth|YOB|जन्म वर्ष)', caseSensitive: false);
  final dobRow = rows.indexWhere(dobRe.hasMatch);

  // English name: the closest name-like Latin row above the DOB row.
  int? nameRow;
  if (dobRow > 0) {
    for (var i = dobRow - 1; i >= 0 && i >= dobRow - 3; i--) {
      final t = rows[i];
      if (_devanagari.hasMatch(t) || !_latinLetters.hasMatch(t)) continue;
      if (RegExp(r'government|india|aadhaar|unique|authority', caseSensitive: false).hasMatch(t)) continue;
      if (_looksLikeName(t)) {
        nameRow = i;
        break;
      }
    }
  }
  if (nameRow != null) {
    out.add(OcrSuggestion('fullName', titleCase(rows[nameRow])));
    // Hindi name: a Devanagari-only row just above.
    for (var i = nameRow - 1; i >= 0 && i >= nameRow - 2; i--) {
      final t = _clean(rows[i]);
      if (_devanagari.hasMatch(t) &&
          !_latinLetters.hasMatch(t) &&
          !t.contains('सरकार') &&
          !RegExp(r'\d').hasMatch(t) &&
          t.split(' ').length <= 5) {
        out.add(OcrSuggestion('nameHindi', t));
        break;
      }
    }
  }

  if (dobRow >= 0) {
    final iso = _isoDate(rows[dobRow]) ?? (dobRow + 1 < rows.length ? _isoDate(rows[dobRow + 1]) : null);
    if (iso != null) out.add(OcrSuggestion('dob', iso));
  }

  final all = rows.join(' \n ');
  if (RegExp(r'\b(FEMALE)\b|महिला', caseSensitive: false).hasMatch(all)) {
    out.add(const OcrSuggestion('gender', 'Female'));
  } else if (RegExp(r'\bTRANSGENDER\b|ट्रांसजेंडर', caseSensitive: false).hasMatch(all)) {
    out.add(const OcrSuggestion('gender', 'Transgender'));
  } else if (RegExp(r'\bMALE\b|पुरुष', caseSensitive: false).hasMatch(all)) {
    out.add(const OcrSuggestion('gender', 'Male'));
  }

  final last4 = aadhaarLast4(rows);
  if (last4 != null) out.add(OcrSuggestion('aadhaarLast4', last4));
  return out;
}

const indianStates = [
  'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar', 'Chhattisgarh', 'Goa', 'Gujarat', 'Haryana',
  'Himachal Pradesh', 'Jharkhand', 'Karnataka', 'Kerala', 'Madhya Pradesh', 'Maharashtra', 'Manipur',
  'Meghalaya', 'Mizoram', 'Nagaland', 'Odisha', 'Punjab', 'Rajasthan', 'Sikkim', 'Tamil Nadu', 'Telangana',
  'Tripura', 'Uttar Pradesh', 'Uttarakhand', 'West Bengal', 'Andaman and Nicobar Islands', 'Chandigarh',
  'Dadra and Nagar Haveli and Daman and Diu', 'Delhi', 'Jammu and Kashmir', 'Ladakh', 'Lakshadweep',
  'Puducherry',
];

String? _stateIn(String text) {
  final low = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  String? best;
  var bestAt = -1;
  for (final s in indianStates) {
    // Longest names first matters only for "Pradesh" pairs; position decides.
    final at = low.lastIndexOf(s.toLowerCase());
    if (at > bestAt || (at == bestAt && at >= 0 && s.length > best!.length)) {
      best = s;
      bestAt = at;
    }
  }
  if (bestAt < 0) {
    if (low.contains('orissa')) return 'Odisha';
    if (low.contains('pondicherry')) return 'Puducherry';
    return null;
  }
  return best;
}

/// Address side: father (S/O, D/O), address lines, district, state, PIN.
List<OcrSuggestion> parseAadhaarBack(List<String> rows) {
  final out = <OcrSuggestion>[];
  final start = rows.indexWhere((r) => RegExp(r'\bAddress\b', caseSensitive: false).hasMatch(r));
  if (start < 0) return out;
  final block = <String>[];
  String? pin;
  for (var i = start; i < rows.length && i < start + 8; i++) {
    var r = rows[i];
    if (i == start) r = r.substring(RegExp(r'\bAddress\b', caseSensitive: false).firstMatch(r)!.end);
    if (_devanagari.hasMatch(r)) continue;
    final pinMatch = RegExp(r'(?<!\d)([1-9]\d{5})(?!\d)').firstMatch(r.replaceAll(RegExp(r'(?<=\d)\s(?=\d{3}\b)'), ''));
    block.add(r);
    if (pinMatch != null) {
      pin = pinMatch[1];
      break;
    }
  }
  var text = _clean(block.join(', ')).replaceFirst(RegExp(r'^[:\s,]+'), '');
  if (text.isEmpty) return out;

  final rel = RegExp(r'\b(S|D|W|C)\s*/\s*O\s*[:\-]?\s*([A-Za-z .]+?)\s*,').firstMatch(text);
  if (rel != null) {
    final who = rel[1]!.toUpperCase();
    if ((who == 'S' || who == 'D') && _looksLikeName(rel[2]!)) {
      out.add(OcrSuggestion('fatherName', titleCase(rel[2]!)));
    }
    text = text.replaceRange(rel.start, rel.end, '').trim();
  }

  final state = _stateIn(text);
  if (state != null) out.add(OcrSuggestion('state', state));
  if (pin != null) out.add(OcrSuggestion('pin', pin));

  final dist = RegExp(r'\b(?:District|Dist)\b\.?\s*[:\-]?\s*([A-Za-z .]+?)\s*(?:,|$)', caseSensitive: false)
      .firstMatch(text);
  if (dist != null) out.add(OcrSuggestion('district', titleCase(dist[1]!)));
  final vtc = RegExp(r'\bVTC\b\s*[:\-]?\s*([A-Za-z .]+?)\s*(?:,|$)', caseSensitive: false).firstMatch(text);
  if (vtc != null) out.add(OcrSuggestion('city', titleCase(vtc[1]!)));

  // What's left before district/state/PIN is the street address.
  final parts = [
    for (final p in text.split(','))
      if (_clean(p).isNotEmpty &&
          !RegExp(r'\b(District|Dist|VTC|State|PIN|Sub District)\b', caseSensitive: false).hasMatch(p) &&
          (state == null || !p.toLowerCase().contains(state.toLowerCase())) &&
          !RegExp(r'\d{6}').hasMatch(p.replaceAll(' ', '')) &&
          !RegExp(r'^\s*(PO|Post Office)\s*[:\-]', caseSensitive: false).hasMatch(p))
        _clean(p),
  ];
  if (parts.isNotEmpty) {
    final half = (parts.length + 1) ~/ 2;
    out.add(OcrSuggestion('addrLine1', parts.take(half).join(', ')));
    if (parts.length > half) out.add(OcrSuggestion('addrLine2', parts.skip(half).join(', ')));
  }
  return out;
}

// ---------------------------------------------------------------- marksheets

/// The board named on a marksheet (full names only: short forms like
/// "isc" also occur inside other words there).
String? boardIn(String text) => boardOf(text, fullNamesOnly: true)?.name;

String _fmtNum(double v) {
  final s = v.toStringAsFixed(2);
  return s.endsWith('.00') ? s.substring(0, s.length - 3) : (s.endsWith('0') ? s.substring(0, s.length - 1) : s);
}

/// "Percentage 82.4", "CGPA 9.2", or a total like "412 / 500" (→ 82.4).
String? marksIn(List<String> rows) {
  final all = rows.join('\n');
  final pct = RegExp(r'(?:percentage|percent|प्रतिशत)\b[^\d\n]{0,15}(\d{1,3}(?:\.\d{1,2})?)', caseSensitive: false)
      .firstMatch(all);
  if (pct != null) {
    final v = double.parse(pct[1]!);
    if (v > 0 && v <= 100) return _fmtNum(v);
  }
  final cgpa = RegExp(r'\bC\.?G\.?P\.?A\.?\b[^\d\n]{0,12}(\d{1,2}\.\d{1,2})', caseSensitive: false).firstMatch(all);
  if (cgpa != null) {
    final v = double.parse(cgpa[1]!);
    if (v > 0 && v <= 10) return '${_fmtNum(v)} CGPA';
  }
  for (final r in rows) {
    if (!RegExp(r'\b(grand total|total marks|total|aggregate|कुल)', caseSensitive: false).hasMatch(r)) continue;
    final m = RegExp(r'(\d{2,4})\s*(?:/|out of)\s*(\d{3,4})\b', caseSensitive: false).firstMatch(r);
    if (m == null) continue;
    final got = double.parse(m[1]!), max = double.parse(m[2]!);
    if (got > 0 && got <= max && max >= 100 && max <= 1500) return _fmtNum(got * 100 / max);
  }
  return null;
}

const _months = 'jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec';

String? passingYearIn(List<String> rows, {String? dob}) {
  final all = rows.join('\n');
  for (final re in [
    RegExp(r'(?:examination|exam|year of passing|passing year|session|परीक्षा)[^\d\n]{0,25}((?:19|20)\d{2})(?!\s*-\s*\d)',
        caseSensitive: false),
    RegExp('(?:$_months)[a-z]*[ ,\\-]*((?:19|20)\\d{2})', caseSensitive: false),
    RegExp(r'(?:session|सत्र)[^\d\n]{0,10}(?:19|20)\d{2}\s*[-–]\s*((?:19|20)?\d{2})\b', caseSensitive: false),
  ]) {
    final m = re.firstMatch(all);
    if (m == null) continue;
    var y = m[1]!;
    if (y.length == 2) y = '20$y';
    if (dob != null && dob.startsWith(y)) continue;
    final n = int.parse(y);
    if (n >= 1970 && n <= DateTime.now().year + 1) return y;
  }
  return null;
}

String? streamIn(String text) {
  final low = text.toLowerCase();
  final labelled = RegExp(r'(?:stream|faculty|संकाय)\s*[:\-]?\s*([a-z]+)', caseSensitive: false).firstMatch(text);
  final word = labelled?[1]?.toLowerCase();
  if (word != null) {
    if (word.startsWith('sci')) return 'Science';
    if (word.startsWith('com')) return 'Commerce';
    if (word.startsWith('art') || word.startsWith('hum')) return 'Arts';
  }
  if (low.contains('physics') && low.contains('chemistry')) return 'Science';
  if (low.contains('accountancy') || low.contains('business studies')) return 'Commerce';
  if (RegExp(r'\bI\.\s?Sc\b').hasMatch(text)) return 'Science';
  if (RegExp(r'\bI\.\s?Com\b').hasMatch(text)) return 'Commerce';
  if (low.contains('history') && low.contains('political science')) return 'Arts';
  return null;
}

String? rollNumberIn(List<String> rows) {
  for (final r in rows) {
    final m = RegExp(r'(?:roll\s*(?:no|number|num)\b\.?|अनुक्रमांक|रोल\s*नंबर)\s*[:\-]?\s*([A-Z0-9][A-Z0-9/\-]{3,})',
            caseSensitive: false)
        .firstMatch(r);
    if (m != null && RegExp(r'\d').hasMatch(m[1]!)) return m[1]!.toUpperCase();
  }
  // "Roll No." alone on its row, value on the next.
  for (var i = 0; i + 1 < rows.length; i++) {
    if (RegExp(r'roll\s*(no|number)\b\.?\s*:?\s*$', caseSensitive: false).hasMatch(rows[i])) {
      final m = RegExp(r'^\s*([A-Z0-9][A-Z0-9/\-]{3,})\b').firstMatch(rows[i + 1]);
      if (m != null && RegExp(r'\d').hasMatch(m[1]!)) return m[1]!;
    }
  }
  return null;
}

String? _nameField(List<String> rows, RegExp label) {
  final v = _valueAfter(rows, label);
  if (v == null) return null;
  // Stop at the next label or a run of digits.
  final cut = v.split(RegExp(r"\s{2,}|\b(?:Roll|Father|Mother|Date|DOB|School|Centre|Center)\b|\d")).first;
  return _looksLikeName(cut) ? titleCase(cut) : null;
}

List<OcrSuggestion> parseMarksheet(List<String> rows, {required bool class12}) {
  final pre = class12 ? 'c12' : 'c10';
  final out = <OcrSuggestion>[];
  final all = rows.join('\n');

  final name = _nameField(rows, RegExp(r"(?:name of (?:the )?(?:candidate|student)|candidate'?s name|student'?s name)", caseSensitive: false)) ??
      _nameField(rows, RegExp(r'certify that', caseSensitive: false)) ??
      _nameField(rows, RegExp(r'^\s*name\b', caseSensitive: false));
  if (name != null) out.add(OcrSuggestion('fullName', name));

  final father = _nameField(rows, RegExp(r"(?:father'?s|father’s|father)\s*(?:/\s*guardian'?s\s*)?name", caseSensitive: false));
  if (father != null) out.add(OcrSuggestion('fatherName', father));
  final mother = _nameField(rows, RegExp(r"(?:mother'?s|mother’s|mother)\s*name", caseSensitive: false));
  if (mother != null) out.add(OcrSuggestion('motherName', mother));

  String? dob;
  for (var i = 0; i < rows.length; i++) {
    if (RegExp(r'date of birth|\bD\.?O\.?B\b|जन्म तिथि', caseSensitive: false).hasMatch(rows[i])) {
      dob = _isoDate(rows[i]) ?? (i + 1 < rows.length ? _isoDate(rows[i + 1]) : null);
      if (dob != null) break;
    }
  }
  if (dob != null) out.add(OcrSuggestion('dob', dob));

  final board = boardIn(all);
  if (board != null) out.add(OcrSuggestion('${pre}Board', board));
  final roll = rollNumberIn(rows);
  if (roll != null) out.add(OcrSuggestion('${pre}Roll', roll));
  final year = passingYearIn(rows, dob: dob);
  if (year != null) out.add(OcrSuggestion('${pre}Year', year));
  final marks = marksIn(rows);
  if (marks != null) out.add(OcrSuggestion('${pre}Percent', marks));
  if (class12) {
    final stream = streamIn(all);
    if (stream != null) out.add(OcrSuggestion('c12Stream', stream));
  }
  return out;
}
