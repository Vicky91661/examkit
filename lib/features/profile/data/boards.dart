/// School boards, by the words in their full names and their common short
/// forms. Used to read marksheets (OCR) and to pick a board in a portal's
/// dropdown whether the profile says "BSEB" or "Bihar School Examination
/// Board".
class Board {
  const Board(this.name, this.phrases, [this.abbreviations = const []]);

  /// How ExamKit writes it (also what OCR fills in).
  final String name;

  /// Each list is one way of writing the full name: every phrase in it
  /// must appear. More specific boards come first.
  final List<List<String>> phrases;

  /// Short forms, matched as whole words.
  final List<String> abbreviations;
}

const boards = <Board>[
  Board('CBSE', [['central board of secondary education']], ['cbse']),
  Board('CISCE (ICSE/ISC)', [['indian school certificate']], ['cisce', 'icse', 'isc']),
  Board('NIOS', [['national institute of open schooling']], ['nios']),
  Board('Bihar School Examination Board (BSEB)', [['bihar school examination board']], ['bseb', 'bihar board']),
  Board('UP Board (UPMSP)', [['high school and intermediate education', 'uttar pradesh'], ['madhyamik shiksha parishad']],
      ['upmsp', 'up board', 'upbhse']),
  Board('Maharashtra State Board', [['maharashtra state board']], ['msbshse', 'maharashtra board']),
  Board('West Bengal Board of Secondary Education (WBBSE)', [['west bengal board of secondary education']], ['wbbse']),
  Board('West Bengal Council of Higher Secondary Education (WBCHSE)',
      [['west bengal council of higher secondary education']], ['wbchse']),
  Board('Board of Secondary Education, Rajasthan (RBSE)', [['board of secondary education', 'rajasthan']],
      ['rbse', 'bser', 'rajasthan board']),
  Board('Board of Secondary Education, Madhya Pradesh (MPBSE)', [['board of secondary education', 'madhya pradesh']],
      ['mpbse', 'mp board']),
  Board('Board of School Education Haryana (HBSE)', [['board of school education', 'haryana']],
      ['hbse', 'bseh', 'haryana board']),
  Board('Punjab School Education Board (PSEB)', [['punjab school education board']], ['pseb', 'punjab board']),
  Board('Gujarat Board (GSEB)', [['gujarat secondary and higher secondary education board']],
      ['gseb', 'gshseb', 'gujarat board']),
  Board('Jharkhand Academic Council (JAC)', [['jharkhand academic council']], ['jac', 'jharkhand board']),
  Board('Chhattisgarh Board of Secondary Education (CGBSE)', [['chhattisgarh', 'board of secondary education']],
      ['cgbse', 'cg board']),
  Board('Council of Higher Secondary Education, Odisha (CHSE)', [['council of higher secondary education', 'odisha']],
      ['chse']),
  Board('Board of Secondary Education, Odisha (BSE)', [['board of secondary education', 'odisha']], ['bse odisha']),
  Board('Assam Higher Secondary Education Council (AHSEC)', [['assam higher secondary education council']], ['ahsec']),
  Board('Board of Secondary Education, Assam (SEBA)', [['board of secondary education', 'assam']], ['seba']),
  Board('Uttarakhand Board of School Education (UBSE)', [['uttarakhand', 'board of school education']],
      ['ubse', 'uk board']),
  Board('Himachal Pradesh Board of School Education (HPBOSE)', [['himachal pradesh board of school education']],
      ['hpbose']),
  Board('J&K Board of School Education (JKBOSE)', [['jammu and kashmir', 'board of school education']], ['jkbose']),
  Board('Telangana State Board of Intermediate Education', [['board of intermediate education', 'telangana']],
      ['tsbie']),
  Board('Board of Secondary Education, Telangana', [['board of secondary education', 'telangana']], ['bse telangana']),
  Board('Board of Intermediate Education, Andhra Pradesh', [['board of intermediate education', 'andhra pradesh']],
      ['bieap']),
  Board('Board of Secondary Education, Andhra Pradesh', [['board of secondary education', 'andhra pradesh']],
      ['bseap']),
  Board('Karnataka School Examination and Assessment Board (KSEAB)', [
    ['karnataka school examination'],
    ['pre university', 'karnataka'],
    ['karnataka secondary education examination board'],
  ], ['kseab', 'kseeb']),
  Board('Kerala Board of Public Examinations', [['kerala', 'pareeksha bhavan'], ['board of public examinations', 'kerala']]),
  Board('Kerala Directorate of Higher Secondary Education', [['higher secondary examination', 'kerala']]),
  Board('Tamil Nadu State Board', [['government examinations', 'tamil nadu'], ['tamil nadu board of secondary education']],
      ['tn board', 'tamil nadu state board']),
  Board('Goa Board of Secondary and Higher Secondary Education', [['goa board of secondary']], ['gbshse']),
];

String _norm(String s) => ' ${s.toLowerCase().replaceAll('&', ' and ').replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim()} ';

/// The board [text] names: by full name first, then by short form
/// ([fullNamesOnly] skips those, for marksheets where "isc" or "jac" can
/// appear inside other words).
Board? boardOf(String text, {bool fullNamesOnly = false}) {
  final t = _norm(text);
  for (final b in boards) {
    if (b.phrases.any((set) => set.every((p) => t.contains(' ${_norm(p).trim()} ')))) return b;
  }
  if (fullNamesOnly) return null;
  // A short form counts when it is (nearly) all the text, or in brackets:
  // "BSEB", "Bihar Board", "Central Board … (CBSE)"; not "Bihar Board of
  // Open Schooling".
  final words = t.trim().split(' ').length;
  final low = text.toLowerCase();
  for (final b in boards) {
    for (final a in b.abbreviations) {
      if (t == ' $a ' || (words <= a.split(' ').length + 1 && t.contains(' $a ')) || low.contains('($a)')) return b;
    }
  }
  return null;
}
