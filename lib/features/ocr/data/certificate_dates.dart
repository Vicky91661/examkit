/// Issue date and printed validity read from a certificate's OCR rows
/// (income, caste/OBC-NCL, EWS, domicile and the like).
///
/// There is no single validity rule to compute: DoPT OM 36033/4/97-Estt.(Res.)
/// of 25 July 2003 says a fixed validity period for an OBC certificate
/// cannot be set, and each exam notice names the date that counts. So only a
/// validity printed on the certificate itself is taken as fact; anything
/// else stays an estimate the student can change.
library;

class CertificateDates {
  const CertificateDates({this.issuedOn, this.validUntil});
  final DateTime? issuedOn;

  /// Last valid day, only when the certificate states its validity.
  final DateTime? validUntil;

  bool get isEmpty => issuedOn == null && validUntil == null;
}

const _months = {
  'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
  'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
};

final _numeric = RegExp(r'\b(\d{1,2})\s*[/\-.]\s*(\d{1,2})\s*[/\-.]\s*((?:19|20)\d{2})\b');
final _iso = RegExp(r'\b((?:19|20)\d{2})-(\d{2})-(\d{2})\b');
final _named = RegExp(
    r'\b(\d{1,2})(?:st|nd|rd|th)?[\s\-.,]*(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[\s\-.,]*((?:19|20)\d{2})\b',
    caseSensitive: false);

DateTime? _make(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  final dt = DateTime(y, m, d);
  return dt.month == m && dt.day == d ? dt : null;
}

/// Every date in [s], in reading order (dd/mm/yyyy, yyyy-mm-dd, 5 March 2026).
List<DateTime> datesIn(String s) {
  final found = <(int, DateTime)>[];
  for (final m in _numeric.allMatches(s)) {
    final d = _make(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
    if (d != null) found.add((m.start, d));
  }
  for (final m in _iso.allMatches(s)) {
    final d = _make(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (d != null) found.add((m.start, d));
  }
  for (final m in _named.allMatches(s)) {
    final d = _make(int.parse(m[3]!), _months[m[2]!.toLowerCase()]!, int.parse(m[1]!));
    if (d != null) found.add((m.start, d));
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final f in found) f.$2];
}

final _issueLabel = RegExp(
  r'date\s*of\s*issu(?:e|ance)|issue\s*date|issued\s*on|'
  r'(?:जारी|निर्गत|निर्गमन)\s*(?:करने\s*की\s*)?(?:तिथि|तारीख|दिनांक)|'
  r'(?:तिथि|दिनांक)\s*(?:जारी|निर्गत)',
  caseSensitive: false,
);
final _dateLabel = RegExp(r'\bdated?\b|दिनांक|तिथि', caseSensitive: false);
final _birth = RegExp(r'birth|\bdob\b|जन्म', caseSensitive: false);
final _validLabel = RegExp(
  r'valid\s*(?:up\s*to|upto|till|until|through)|validity|'
  r'(?:वैध|मान्य)(?:ता)?\s*(?:अवधि|तिथि|तक)?',
  caseSensitive: false,
);
final _validYears = RegExp(
  r'valid\w*\s*(?:for\s*)?(?:the\s*)?(?:next\s*)?(\d+|one|two|three|five)\s*(?:\(\w+\)\s*)?years?',
  caseSensitive: false,
);
final _validMonths = RegExp(
  r'valid\w*\s*(?:for\s*)?(?:the\s*)?(?:next\s*)?(\d+|six|three)\s*months?',
  caseSensitive: false,
);
final _validFy = RegExp(
  r'valid\w*\s*(?:only\s*)?for\s*(?:the\s*)?(?:financial\s*)?year\s*((?:19|20)\d{2})\s*[-–/]\s*(\d{2,4})',
  caseSensitive: false,
);
const _words = {'one': 1, 'two': 2, 'three': 3, 'five': 5, 'six': 6};

int _n(String s) => _words[s.toLowerCase()] ?? int.parse(s);

/// The first date after [label] on its row, else on the next row.
DateTime? _dateAfter(List<String> rows, RegExp label) {
  for (var i = 0; i < rows.length; i++) {
    final m = label.firstMatch(rows[i]);
    if (m == null) continue;
    final same = datesIn(rows[i].substring(m.end));
    if (same.isNotEmpty) return same.first;
    if (i + 1 < rows.length) {
      final next = datesIn(rows[i + 1]);
      if (next.isNotEmpty) return next.first;
    }
  }
  return null;
}

/// Reads the issue date and any printed validity. Dates after [today] are
/// not taken as issue dates; dates of birth are skipped.
CertificateDates certificateDates(List<String> rows, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  bool past(DateTime d) => !d.isAfter(day) && d.year >= day.year - 25;

  var issued = _dateAfter(rows, _issueLabel);
  if (issued != null && !past(issued)) issued = null;
  if (issued == null) {
    // "Date: 12/03/2026", "दिनांक …", away from any date of birth.
    final dated = [for (final r in rows) if (!_birth.hasMatch(r)) r];
    final d = _dateAfter(dated, _dateLabel);
    if (d != null && past(d)) issued = d;
  }
  if (issued == null) {
    // Last resort: the latest past date that is not a date of birth.
    final all = [
      for (final r in rows)
        if (!_birth.hasMatch(r) && !_validLabel.hasMatch(r)) ...datesIn(r).where(past),
    ]..sort();
    if (all.isNotEmpty) issued = all.last;
  }

  final text = rows.join(' ');
  DateTime? valid;
  final printed = _dateAfter(rows, _validLabel);
  if (printed != null && (issued == null || printed.isAfter(issued))) {
    valid = printed;
  } else if (_validFy.firstMatch(text) case final m?) {
    valid = DateTime(int.parse(m[1]!) + 1, 3, 31);
  } else if (issued != null) {
    if (_validYears.firstMatch(text) case final m?) {
      valid = DateTime(issued.year + _n(m[1]!), issued.month, issued.day).subtract(const Duration(days: 1));
    } else if (_validMonths.firstMatch(text) case final m?) {
      valid = DateTime(issued.year, issued.month + _n(m[1]!), issued.day).subtract(const Duration(days: 1));
    }
  }
  return CertificateDates(issuedOn: issued, validUntil: valid);
}
