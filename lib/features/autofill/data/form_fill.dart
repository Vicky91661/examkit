import 'package:intl/intl.dart';

import '../../exams/data/exam_spec.dart';
import '../../profile/data/boards.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/data/profile_schema.dart';
import 'saved_answers.dart';

/// One fillable control found on a portal page by [collectScript].
class FormFieldInfo {
  const FormFieldInfo({
    required this.ref,
    required this.tag,
    this.type = '',
    this.label = '',
    this.context = '',
    this.name = '',
    this.placeholder = '',
    this.value = '',
    this.maxLength,
    this.options = const [],
    this.selectedIndex = -1,
    this.accept = '',
    this.readOnly = false,
  });

  /// `data-examkit-id` given to the element by the script.
  final String ref;

  /// input, select, textarea, or `radio` for a whole radio group.
  final String tag;
  final String type;

  /// The field's own label (label[for], wrapping label, aria-label, the
  /// cell before it in a form table).
  final String label;

  /// Nearest section heading or legend, e.g. "Class 10th details".
  final String context;

  /// name and id attributes.
  final String name;
  final String placeholder;
  final String value;
  final int? maxLength;

  /// select options or radio choices: (value, text).
  final List<(String, String)> options;
  final int selectedIndex;

  /// File inputs: the accept attribute, e.g. "image/jpeg,.jpg".
  final String accept;

  /// A read-only box a date picker fills: only a date goes in.
  final bool readOnly;

  factory FormFieldInfo.fromJson(Map<String, dynamic> j) => FormFieldInfo(
        ref: '${j['ref']}',
        tag: j['tag'] as String? ?? 'input',
        type: (j['type'] as String? ?? '').toLowerCase(),
        label: j['label'] as String? ?? '',
        context: j['context'] as String? ?? '',
        name: j['name'] as String? ?? '',
        placeholder: j['placeholder'] as String? ?? '',
        value: j['value'] as String? ?? '',
        maxLength: (j['maxLength'] as num?)?.toInt(),
        options: [
          for (final o in (j['options'] as List<dynamic>? ?? const []))
            ('${(o as List<dynamic>)[0]}', '${o[1]}'),
        ],
        selectedIndex: (j['selectedIndex'] as num?)?.toInt() ?? -1,
        accept: j['accept'] as String? ?? '',
        readOnly: j['readOnly'] as bool? ?? false,
      );

  bool get isChoice => tag == 'select' || tag == 'radio';
  bool get isFile => type == 'file';
}

/// What to do with one control: type [text], or pick option [option].
class FillAction {
  const FillAction(this.ref, this.profileKey, this.fieldLabel, {this.text, this.option, this.date});
  final String ref;
  final String profileKey;
  final String fieldLabel;
  final String? text;
  final int? option;

  /// For dates, yyyy-MM-dd too: boxes that only take a date from their
  /// calendar (Angular Material) are filled by picking it there.
  final String? date;

  Map<String, dynamic> toJson() => {
        'ref': ref,
        if (text != null) 'text': text,
        if (option != null) 'option': option,
        if (date != null) 'date': date,
      };
}

class FillPlan {
  const FillPlan(this.actions, this.unsure);
  final List<FillAction> actions;

  /// Fields we recognised and have a value for, but whose options didn't
  /// match it (the student picks these by hand).
  final List<String> unsure;
}

/// Lower case, apostrophes dropped, everything but letters and digits
/// (Latin and Devanagari) turned into single spaces.
String normalize(String s) => s
    .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}') // txtMobileNo
    .replaceAllMapped(RegExp(r'([A-Za-z])([0-9])'), (m) => '${m[1]} ${m[2]}')
    .toLowerCase()
    .replaceAll(RegExp(r"[’'`]"), '')
    .replaceAll(RegExp(r'[^a-z0-9ऀ-ॿ]+'), ' ')
    .trim();

bool _hasPhrase(String text, String phrase) {
  if (phrase.isEmpty || text.isEmpty) return false;
  // Latin phrases match whole words (an "s" may follow: "fathers name");
  // Devanagari matches anywhere, as its word breaks are unreliable here.
  if (RegExp(r'^[a-z0-9 ]+$').hasMatch(phrase)) {
    return RegExp('(^| )${RegExp.escape(phrase)}s?( |\$)').hasMatch(text);
  }
  return text.contains(phrase);
}

/// Fields the student must fill themselves: secrets, codes, numbers we
/// don't keep, and declarations.
const _never = [
  'captcha', 'otp', 'password', 'security code', 'verification code', 'security question', 'security answer',
  'user id', 'userid', 'login', 'search', 'registration number', 'registration no', 'application number',
  'application no', 'roll no of', 'transaction', 'amount', 'cvv', 'card number', 'account number', 'ifsc',
  'upi', 'pan number', 'pan no', 'passport', 'voter', 'driving', 'otr', 'pass code', 'pin code of bank',
  'enrolment', 'enrollment', 'student id', 'serial no', 'serial number', 'certificate no', 'certificate number',
  'कैप्चा', 'पासवर्ड',
];

class _Rule {
  const _Rule(this.key, this.phrases, {this.not = const []});
  final String key;
  final List<String> phrases;
  final List<String> not;
}

/// "State of University", "District of school": not the student's address.
const _institutions = ['university', 'college', 'institute', 'institution', 'school', 'board'];

const _relatives = ['father', 'mother', 'guardian', 'spouse', 'husband', 'wife', 'parent', 'पिता', 'माता', 'पति', 'अभिभावक'];

/// Questions about a relative other than their name.
const _relativeDetails = [
  'occupation', 'profession', 'income', 'qualification', 'designation', 'age', 'employment', 'employed', 'service',
  'salary', 'business', 'relation', 'relationship', 'पेशा', 'व्यवसाय', 'आय',
];

/// Phrases portals use for each Master Profile field (English and Hindi).
/// A longer matching phrase wins, so "father s name" beats "name".
const _rules = <_Rule>[
  _Rule('nameHindi', ['name in hindi', 'hindi name', 'नाम हिंदी', 'हिंदी में नाम', 'नाम हिन्दी में']),
  _Rule('firstName', ['first name', 'given name'], not: _relatives),
  _Rule('middleName', ['middle name'], not: _relatives),
  _Rule('lastName', ['last name', 'surname', 'family name'], not: _relatives),
  _Rule('fullName', [
    'candidate name', 'candidates name', 'applicant name', 'applicants name', 'name of candidate',
    'name of the candidate', 'name of applicant', 'full name', 'name as per', 'name as in', 'your name', 'name',
    'आवेदक का नाम', 'अभ्यर्थी का नाम', 'उम्मीदवार का नाम', 'नाम',
  ], not: [
    ..._relatives, 'first', 'middle', 'last', 'surname', 'hindi', 'user', 'school', 'college', 'institute',
    'board', 'university', 'exam', 'post', 'bank', 'district', 'state', 'city', 'village', 'father', 'nominee',
    'officer', 'company', 'employer', 'centre', 'center', 'course', 'degree', 'mark', 'हिंदी',
    'changed', 'change', 'new name', 'old name', 'previous name', 'alias', 'other name',
  ]),
  _Rule('fatherName', ['father', 'fathers name', 'पिता'], not: _relativeDetails),
  _Rule('motherName', ['mother', 'mothers name', 'माता'], not: _relativeDetails),
  _Rule('guardianName', ['guardian', 'अभिभावक'], not: _relativeDetails),
  _Rule('dob', ['date of birth', 'dob', 'birth date', 'जन्म तिथि', 'जन्मतिथि', 'जन्म दिनांक']),
  _Rule('gender', ['gender', 'sex', 'लिंग']),
  _Rule('maritalStatus', ['marital', 'वैवाहिक']),
  _Rule('nationality', ['nationality', 'राष्ट्रीयता']),
  _Rule('citizenIndia', ['citizen of india', 'indian citizen', 'भारत के नागरिक', 'भारतीय नागरिक']),
  _Rule('religion', ['religion', 'धर्म'], not: ['minority']),
  _Rule('highestQualification', [
    'highest qualification', 'highest educational qualification', 'highest level of education',
    'highest education', 'educational qualification', 'education qualification', 'उच्चतम शैक्षिक योग्यता',
    'शैक्षिक योग्यता',
  ], not: ['board', 'year', 'percentage', 'marks', 'university', 'subject', 'stream']),
  _Rule('altMobile', ['alternate mobile', 'alternative mobile', 'alternate phone', 'alternate contact', 'other mobile',
      'second mobile', 'वैकल्पिक मोबाइल']),
  _Rule('mobile', ['mobile', 'phone', 'contact number', 'contact no', 'cell', 'मोबाइल', 'फोन'],
      not: ['alternate', 'alternative', 'other', 'second', 'landline', 'std', ..._relatives, 'वैकल्पिक']),
  _Rule('email', ['email', 'e mail', 'mail id', 'ईमेल'], not: [..._relatives]),
  _Rule('addrLine2', ['address line 2', 'address 2', 'locality', 'village', 'area', 'mohalla', 'landmark', 'गांव', 'मोहल्ला']),
  _Rule('addrLine1', ['address line 1', 'address 1', 'house', 'flat', 'street', 'building', 'address', 'पता'],
      not: ['email', 'mail', 'ip address', 'line 2', 'line 3']),
  _Rule('pin', ['pin', 'pincode', 'pin code', 'postal code', 'zip', 'पिन']),
  _Rule('city', ['city', 'town', 'शहर', 'नगर'], not: ['district', ..._institutions]),
  _Rule('district', ['district', 'जिला', 'जनपद'], not: ['sub district', ..._institutions]),
  _Rule('tehsil', ['tehsil', 'tahsil', 'taluk', 'taluka', 'mandal', 'sub district', 'तहसील', 'तालुका']),
  _Rule('postOffice', ['post office', 'डाकघर', 'पोस्ट ऑफिस']),
  _Rule('policeStation', ['police station', 'thana', 'थाना']),
  _Rule('areaType', ['rural or urban', 'urban or rural', 'rural urban', 'area type', 'type of area', 'ग्रामीण या शहरी']),
  _Rule('domicileState', ['domicile', 'मूल निवास', 'अधिवास']),
  _Rule('state', ['state', 'राज्य'], not: ['domicile', 'statement', 'status', 'मूल निवास', 'board', ..._institutions]),
  _Rule('pwd', ['pwd', 'pwbd', 'disability', 'disabled', 'divyang', 'handicap', 'benchmark', 'दिव्यांग', 'विकलांग'],
      not: ['type', 'percentage', 'nature', 'certificate', 'scribe']),
  _Rule('pwdType', ['type of disability', 'nature of disability', 'disability type', 'percentage of disability']),
  _Rule('exServiceman', ['ex serviceman', 'ex servicemen', 'esm', 'ex army', 'भूतपूर्व सैनिक'], not: ['dependent', 'ward']),
  _Rule('category', ['category', 'caste category', 'community', 'social category', 'वर्ग', 'श्रेणी', 'कोटि'],
      not: ['sub category', 'pwd', 'disability', 'exam category', 'post category', 'ex serviceman', 'horizontal']),
  _Rule('heightCm', ['height', 'ऊंचाई', 'लंबाई']),
  _Rule('idMark2', ['identification mark 2', 'identification mark ii', 'second identification', 'पहचान चिन्ह 2']),
  _Rule('idMark1', ['identification mark', 'identification mark 1', 'mark of identification', 'visible mark', 'पहचान चिन्ह'],
      not: ['2', 'ii', 'second']),
];

// Post-graduation first: "post graduation" also contains "graduation".
const _levels = {
  'pg': ['post graduation', 'postgraduation', 'post graduate', 'postgraduate', 'pg', 'master', 'masters degree',
      'स्नातकोत्तर', 'परास्नातक'],
  'c10': ['10th', 'class 10', 'class x', 'matric', 'matriculation', 'high school', 'secondary school', 'sslc', 'हाई स्कूल', 'हाईस्कूल', 'मैट्रिक', 'दसवीं', '10वीं'],
  'c12': ['12th', 'class 12', 'class xii', 'intermediate', 'inter', 'higher secondary', 'senior secondary', 'hsc', '10 2', 'plus two', 'इंटरमीडिएट', 'बारहवीं', '12वीं'],
  'ug': ['graduation', 'graduate', 'bachelor', 'ug', 'degree', 'स्नातक'],
};

// First match wins, so "Passing Month" is a month, "Awarding University /
// Institute" a university and "Degree Status" a status.
const _attributes = [
  ('Board', ['board', 'बोर्ड']),
  ('University', ['university', 'विश्वविद्यालय']),
  ('School', ['school', 'college', 'institute', 'institution', 'विद्यालय', 'महाविद्यालय']),
  ('Roll', ['roll', 'रोल', 'अनुक्रमांक']),
  ('Month', ['month', 'महीना', 'माह']),
  ('Year', ['year', 'passing', 'वर्ष']),
  ('Scheme', ['grading system', 'evaluation scheme', 'evaluation scale', 'grading scheme', 'marking scheme',
      'result type', 'marks type', 'percentage or cgpa', 'cgpa or percentage']),
  ('Percent', ['percentage', 'percent', 'marks', 'cgpa', 'gpa', 'grade', 'प्रतिशत', 'अंक']),
  ('Stream', ['stream', 'subject', 'specialization', 'specialisation', 'discipline', 'branch', 'major',
      'संकाय', 'विषय']),
  // Not a bare "status": "Marital Status" may follow the education part.
  // "Degree Awarded / Pursuing" is the degree's name, so not "pursuing".
  ('Status', ['degree status', 'course status', 'result status', 'qualification status', 'completed or appearing',
      'appearing or completed', 'passed or appearing']),
  ('Degree', ['degree name', 'name of degree', 'course', 'degree']),
];

bool _isAadhaar(String all) => _hasPhrase(all, 'aadhaar') || _hasPhrase(all, 'aadhar') || _hasPhrase(all, 'आधार');

/// Secrets, codes and ID numbers ExamKit never fills or remembers:
/// passwords, OTPs, captchas, registration/transaction numbers, card and
/// bank details, full Aadhaar, PAN, passport, voter ID, driving licence.
bool isPrivateField(FormFieldInfo f) {
  final label = normalize(f.label);
  final all = '$label ${normalize('${f.name} ${f.placeholder}')}';
  final contactBox = ['mobile', 'phone', 'email', 'e mail'].any((w) => _hasPhrase(label, w));
  for (final n in _never) {
    // "Mobile number (OTP will be sent)" is still the mobile box.
    if ((n == 'otp' || n == 'login') && contactBox) continue;
    if (_hasPhrase(all, n)) return true;
  }
  return _isAadhaar(all) && !_isAadhaarLast4(f, all);
}

bool _isAadhaarLast4(FormFieldInfo f, String all) => f.maxLength == 4 || _hasPhrase(all, 'last 4');

/// The Master Profile key a field asks for, or null. [level] is the
/// education level (c10, c12, ug, pg) of the field just before, for boxes
/// like "Roll Number" that follow "Matriculation board".
String? matchProfileKey(FormFieldInfo f, {String? level}) {
  if (isPrivateField(f)) return null;
  final label = normalize(f.label);
  final meta = normalize('${f.name} ${f.placeholder}');
  final ctx = f.context;
  final all = '$label $meta';
  // Aadhaar: only the last 4 digits are kept, so only a 4-digit box fits.
  if (_isAadhaar(all)) return 'aadhaarLast4';

  final edu = _educationKey(label, meta, ctx, level);
  if (edu != null) return edu;

  String? best;
  var bestScore = 0;
  for (final r in _rules) {
    var score = 0;
    for (final p in r.phrases) {
      final np = normalize(p);
      if (_hasPhrase(label, np)) {
        score = score > np.length * 2 ? score : np.length * 2;
      } else if (_hasPhrase(meta, np)) {
        score = score > np.length ? score : np.length;
      }
    }
    if (score == 0) continue;
    final source = label.isNotEmpty ? label : meta;
    if (r.not.any((n) => _hasPhrase(source, normalize(n)))) continue;
    if (score > bestScore) {
      bestScore = score;
      best = r.key;
    }
  }
  return best;
}

/// [ctx] may hold several headings, nearest first, joined by "|".
String? _levelIn(String label, String meta, String ctx) {
  for (final source in [label, meta, for (final c in ctx.split('|')) normalize(c)]) {
    for (final e in _levels.entries) {
      if (e.value.any((p) => _hasPhrase(source, normalize(p)))) return e.key;
    }
  }
  return null;
}

/// The education level a field names itself, if any.
String? educationLevelOf(FormFieldInfo f) =>
    _levelIn(normalize(f.label), normalize('${f.name} ${f.placeholder}'), f.context);

/// Whether a field asks for a board, roll number, year, marks… of some level.
bool isEducationDetail(FormFieldInfo f) {
  final own = normalize('${f.label} ${f.name}');
  return _attributes.any((a) => a.$2.any((w) => _hasPhrase(own, normalize(w))));
}

String? _educationKey(String label, String meta, String ctx, String? inherited) {
  final level = _levelIn(label, meta, ctx) ?? inherited;
  if (level == null) return null;
  final own = '$label $meta';
  // "Date of birth" month and year lists that follow the education part.
  if (_hasPhrase(own, 'birth') || _hasPhrase(own, 'dob')) return null;
  for (final (attr, words) in _attributes) {
    if (!words.any((w) => _hasPhrase(own, normalize(w)))) continue;
    // "State of University": where it is, which the profile doesn't keep.
    // ("Board (State / Central)" is still the board.)
    if ((attr == 'University' || attr == 'School') &&
        ['state', 'district', 'city', 'location of'].any((w) => _hasPhrase(label, w))) {
      return null;
    }
    final key = switch ((level, attr)) {
      ('c10' || 'c12', 'Board' || 'University') => '${level}Board',
      ('ug' || 'pg', 'Board' || 'University') => '${level}University',
      (_, 'Roll') when level == 'c10' || level == 'c12' => '${level}Roll',
      (_, 'Year') => '${level}Year',
      (_, 'Percent') => '${level}Percent',
      ('c12', 'Stream') => 'c12Stream',
      ('ug' || 'pg', 'Stream') => '${level}Subject',
      ('c10' || 'c12', 'School') => '${level}School',
      ('ug' || 'pg', 'School') => '${level}College',
      (_, 'Month') => '${level}Month',
      (_, 'Scheme') => '${level}Scheme',
      ('ug' || 'pg', 'Status') => '${level}Status',
      ('ug' || 'pg', 'Degree') => '${level}Degree',
      _ => null,
    };
    if (key != null) return key;
  }
  return null;
}

/// Other ways portals write the Master Profile's fixed choices.
final _choiceSynonyms = <String, List<String>>{
  for (var i = 0; i < 12; i++)
    monthOptions[i]: [monthOptions[i].substring(0, 3).toLowerCase(), '${i + 1}', '${i + 1}'.padLeft(2, '0')],
  'Rural': ['rural', 'village', 'ग्रामीण'],
  'Urban': ['urban', 'city', 'town', 'शहरी'],
  // Derived from the marks: up to 10 is a CGPA.
  'CGPA': ['cgpa', 'gpa', 'grade', 'grades', 'grade point', 'cgpa 10 point scale', 'sgpa', 'ogpa'],
  'Percentage': ['percentage', 'percent', 'marks', 'marks percentage', 'marks and percentage'],
  // Derived from the passing year.
  'Completed': ['completed', 'complete', 'awarded', 'passed', 'completed awarded'],
  'Appearing': ['appearing', 'pursuing', 'result awaited', 'final year', 'appearing result awaited', 'studying'],
  'Male': ['male', 'm', 'पुरुष'],
  'Female': ['female', 'f', 'महिला', 'स्त्री'],
  'Transgender': ['transgender', 'third gender', 'other', 'others', 't', 'tg', 'ट्रांसजेंडर', 'उभयलिंगी'],
  'General (UR)': ['general', 'gen', 'ur', 'unreserved', 'open', 'oc', 'सामान्य', 'अनारक्षित'],
  'EWS': ['ews', 'economically weaker', 'आर्थिक रूप से कमजोर'],
  'OBC (NCL)': ['obc', 'obc ncl', 'other backward', 'obc non creamy', 'bc', 'पिछड़ा', 'अन्य पिछड़ा'],
  'SC': ['sc', 'scheduled caste', 'अनुसूचित जाति'],
  'ST': ['st', 'scheduled tribe', 'अनुसूचित जनजाति'],
  'Yes': ['yes', 'y', 'हाँ', 'हां'],
  'No': ['no', 'n', 'नहीं'],
  'Unmarried': ['unmarried', 'single', 'never married', 'अविवाहित'],
  'Married': ['married', 'विवाहित'],
  'Divorced': ['divorced', 'तलाकशुदा'],
  'Widowed': ['widowed', 'widow', 'widower', 'विधवा', 'विधुर'],
  'Indian': ['indian', 'india', 'भारतीय'],
  'Hindu': ['hindu', 'हिंदू', 'हिन्दू'],
  'Muslim': ['muslim', 'islam', 'मुस्लिम', 'मुसलमान'],
  'Christian': ['christian', 'christianity', 'ईसाई'],
  'Sikh': ['sikh', 'sikhism', 'सिख'],
  'Buddhist': ['buddhist', 'buddhism', 'बौद्ध'],
  'Jain': ['jain', 'jainism', 'जैन'],
  'Parsi': ['parsi', 'zoroastrian', 'पारसी'],
  'Other': ['other', 'others', 'अन्य'],
  // Highest qualification (derived from the education sections).
  'Post Graduation': ['post graduation', 'post graduate', 'postgraduate', 'masters', 'pg', 'स्नातकोत्तर'],
  'Graduation': ['graduation', 'graduate', 'bachelors', 'bachelor degree', 'ug', 'स्नातक'],
  'Higher Secondary (10+2)': ['higher secondary', '12th', 'intermediate', '10 2', 'senior secondary', 'hsc', 'इंटरमीडिएट'],
  'Matriculation (10th)': ['matriculation', '10th', 'matric', 'high school', 'secondary', 'ssc', 'हाईस्कूल'],
};

/// The option naming the same school board as [value] ("BSEB" =
/// "Bihar School Examination Board"), or null.
int? matchBoardOption(List<(String, String)> options, String value) {
  final want = boardOf(value);
  if (want == null) return null;
  for (var i = 0; i < options.length; i++) {
    if (!_isPlaceholder(options[i]) && boardOf(options[i].$2) == want) return i;
  }
  return null;
}

bool _isPlaceholder((String, String) o) {
  final t = normalize(o.$2);
  final v = o.$1.trim();
  return t.isEmpty ||
      v.isEmpty ||
      v == '-1' ||
      t.startsWith('select') ||
      t.startsWith('choose') ||
      t.startsWith('please') ||
      const ['dd', 'mm', 'yyyy', 'day', 'month', 'year', 'चुनें', 'चयन करें'].contains(t);
}

/// Index of the option that means [value], or null when none clearly does.
int? matchOption(List<(String, String)> options, String value) {
  final want = normalize(value);
  if (want.isEmpty) return null;
  final synonyms = [want, ...(_choiceSynonyms[value] ?? const <String>[]).map(normalize)];
  int? exact;
  int? partial;
  var partialLen = 0;
  for (var i = 0; i < options.length; i++) {
    final o = options[i];
    if (_isPlaceholder(o)) continue;
    final text = normalize(o.$2), val = normalize(o.$1);
    if (synonyms.any((s) => s == text || s == val)) {
      exact ??= i;
      continue;
    }
    // "General / Unreserved", "OBC-NCL (Central list)": a synonym as a word.
    for (final s in synonyms) {
      if (s.length >= 2 && _hasPhrase(text, s) && s.length > partialLen) {
        partial = i;
        partialLen = s.length;
      }
    }
  }
  return exact ?? partial;
}

const _monthNames = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

/// Date of birth as separate day / month / year dropdowns.
int? _matchDatePart(FormFieldInfo f, DateTime dob) {
  final texts = [for (final o in f.options) normalize(o.$2)];
  final years = texts.where((t) => RegExp(r'^(19|20)\d\d$').hasMatch(t)).length;
  final months = texts.where((t) => _monthNames.any((m) => t.startsWith(m))).length;
  final small = texts.where((t) => int.tryParse(t) != null && int.parse(t) <= 31).length;
  final label = normalize('${f.label} ${f.name}');
  String? want;
  if (years >= 5) {
    want = '${dob.year}';
  } else if (months >= 12 || (small >= 12 && small <= 13) || _hasPhrase(label, 'month') || _hasPhrase(label, 'mm')) {
    for (var i = 0; i < f.options.length; i++) {
      final t = normalize(f.options[i].$2), v = normalize(f.options[i].$1);
      if (t.startsWith(_monthNames[dob.month - 1]) || int.tryParse(t) == dob.month || int.tryParse(v) == dob.month && t.isEmpty) {
        return i;
      }
    }
    return null;
  } else if (small >= 28) {
    want = '${dob.day}';
  }
  if (want == null) return null;
  for (var i = 0; i < f.options.length; i++) {
    if (int.tryParse(normalize(f.options[i].$2)) == int.parse(want)) return i;
  }
  return null;
}

/// The date format a text box expects, from its placeholder or label.
String dateFormatFor(FormFieldInfo f, String? examTransform) {
  if (f.type == 'date') return 'yyyy-MM-dd';
  final hint = '${f.placeholder} ${f.label}'.toLowerCase();
  final m = RegExp(r'(dd|mm|yyyy)([/\-. ])(dd|mm|yyyy)\2(dd|mm|yyyy)').firstMatch(hint);
  if (m != null) {
    String part(String p) => switch (p) { 'dd' => 'dd', 'mm' => 'MM', _ => 'yyyy' };
    return [part(m[1]!), part(m[3]!), part(m[4]!)].join(m[2]!);
  }
  if (examTransform != null && examTransform.startsWith('date:')) return examTransform.substring(5);
  return 'dd/MM/yyyy';
}

/// The Master Profile value for [key], deriving first/last names from the
/// full name when the student only filled that.
String profileValue(Map<String, String> p, String key) {
  final v = p[key]?.trim() ?? '';
  if (v.isNotEmpty) return v;
  if (key == 'citizenIndia') {
    final n = normalize(p['nationality'] ?? '');
    return n == 'indian' || n == 'india' ? 'Yes' : '';
  }
  final derived = RegExp(r'^(c10|c12|ug|pg)(Scheme|Status)$').firstMatch(key);
  if (derived != null) {
    final level = derived[1]!;
    if (derived[2] == 'Scheme') {
      final marks = double.tryParse((p['${level}Percent'] ?? '').replaceAll('%', '').trim());
      if (marks == null) return '';
      return marks <= 10 ? 'CGPA' : 'Percentage';
    }
    final year = int.tryParse((p['${level}Year'] ?? '').trim());
    if (year == null) return '';
    final now = DateTime.now();
    final month = monthOptions.indexOf(p['${level}Month'] ?? '') + 1; // 0 when unknown
    final done = year < now.year || (year == now.year && month > 0 && month <= now.month);
    return done ? 'Completed' : 'Appearing';
  }
  if (key == 'highestQualification') {
    bool has(String level) => ['Degree', 'University', 'Year', 'Percent', 'Board', 'Roll']
        .any((a) => (p['$level$a'] ?? '').trim().isNotEmpty);
    if (has('pg')) return 'Post Graduation';
    if (has('ug')) return 'Graduation';
    if (has('c12')) return 'Higher Secondary (10+2)';
    if (has('c10')) return 'Matriculation (10th)';
    return '';
  }
  final parts = (p['fullName'] ?? '').trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (parts.length < 2) return key == 'firstName' && parts.length == 1 ? parts.first : '';
  return switch (key) {
    'firstName' => parts.first,
    'lastName' => parts.last,
    'middleName' => parts.length > 2 ? parts.sublist(1, parts.length - 1).join(' ') : '',
    'nationality' => '',
    _ => '',
  };
}

final _domainPattern = RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)+$');

bool _isDomainList(FormFieldInfo f) =>
    f.isChoice && f.options.where((o) => _domainPattern.hasMatch(o.$2.trim().toLowerCase())).length >= 2;

/// Email asked in parts (IBPS): a box for the name before "@", a list of
/// domains, and an "Others" box shown when the domain isn't listed. The
/// whole address in the name box would be cut at "@" and the list's
/// default domain taken instead. Returns, by field ref, the text for a
/// box or the option index for the list (-1: no option fits).
Map<String, Object> _emailParts(List<FormFieldInfo> fields, String email) {
  final at = email.lastIndexOf('@');
  if (at <= 0 || at == email.length - 1) return const {};
  final local = email.substring(0, at), domain = email.substring(at + 1).toLowerCase();
  bool isBox(FormFieldInfo f) => !f.isChoice && !f.isFile;
  final out = <String, Object>{};
  for (var i = 0; i < fields.length; i++) {
    final list = fields[i];
    if (!_isDomainList(list)) continue;
    final box = [for (var j = i - 1; j >= 0 && j >= i - 2; j--) fields[j]].where(isBox).firstOrNull;
    if (box == null || matchProfileKey(box) != 'email') continue;
    out[box.ref] = local;
    final listed = list.options.indexWhere((o) => o.$2.trim().toLowerCase() == domain || o.$1.trim().toLowerCase() == domain);
    if (listed >= 0) {
      out[list.ref] = listed;
      continue;
    }
    out[list.ref] = matchOption(list.options, 'Other') ?? -1;
    // The "Others" box appears once that option is picked (next round).
    for (var j = i + 1; j < fields.length && j <= i + 2; j++) {
      final o = fields[j];
      final words = '${o.label} ${o.name}'.toLowerCase();
      if (isBox(o) && (words.contains('domain') || _hasPhrase(normalize(o.label), 'other')) &&
          matchProfileKey(o) != 'email') {
        out[o.ref] = domain;
        break;
      }
    }
  }
  return out;
}

/// Decides what to put in each field. Pure, so it is unit-tested; the
/// WebView only collects fields and applies the plan.
///
/// Fields the profile doesn't cover are filled from the student's saved
/// answers ([savedAnswers] in the same profile map), matched by question.
FillPlan planFill(List<FormFieldInfo> fields, Map<String, String> profile,
    {List<FieldMap> examFields = const [], bool overwrite = false}) {
  final actions = <FillAction>[];
  final unsure = <String>[];
  final examByLabel = {for (final f in examFields) normalize(f.portalLabel): f};
  final answers = savedAnswers(profile);
  final emailParts = _emailParts(fields, profileValue(profile, 'email'));
  String? lastLevel;

  for (final f in fields) {
    if (f.isFile) continue;
    // "9. Roll Number" after "8. Matriculation board": same level.
    final ownLevel = educationLevelOf(f);
    final level = ownLevel ?? (isEducationDetail(f) ? lastLevel : null);
    lastLevel = level;
    if (!overwrite && f.value.trim().isNotEmpty && !f.isChoice) continue;
    if (!overwrite && f.isChoice && f.selectedIndex >= 0 && f.selectedIndex < f.options.length &&
        !_isPlaceholder(f.options[f.selectedIndex])) {
      continue;
    }
    final part = emailParts[f.ref];
    if (part != null) {
      final shown = f.label.isNotEmpty ? f.label : f.name;
      if (part is int) {
        if (part < 0) {
          unsure.add(shown);
        } else if (part != f.selectedIndex || overwrite) {
          actions.add(FillAction(f.ref, 'email', shown, option: part));
        }
      } else if (part != f.value) {
        actions.add(FillAction(f.ref, 'email', shown, text: '$part'));
      }
      continue;
    }
    final exam = examByLabel[normalize(f.label)];
    final key = exam?.profileKey ?? matchProfileKey(f, level: level);
    final shown = f.label.isNotEmpty ? f.label : f.name;
    if (f.readOnly && key != 'dob') continue;
    // A derived level ("Graduation") only fits a list of levels, not a box
    // that may want the degree's name.
    if (key == 'highestQualification' && !f.isChoice) continue;
    final raw = key == null ? '' : profileValue(profile, key);
    if (key == null || raw.isEmpty) {
      // Not in the profile: the student's own earlier answer, if any.
      final a = isPrivateField(f) ? null : answerFor(f, answers);
      if (a == null) continue;
      if (f.isChoice) {
        final option = matchOption(f.options, a.value);
        if (option == null) {
          unsure.add(shown);
        } else if (option != f.selectedIndex || overwrite) {
          actions.add(FillAction(f.ref, a.storageKey, shown, option: option));
        }
      } else if (f.maxLength == null || f.maxLength! <= 0 || a.value.length <= f.maxLength!) {
        if (a.value != f.value) actions.add(FillAction(f.ref, a.storageKey, shown, text: a.value));
      } else {
        unsure.add(shown);
      }
      continue;
    }

    if (f.isChoice) {
      int? option;
      final dob = key == 'dob' ? DateTime.tryParse(raw) : null;
      if (dob != null) {
        option = _matchDatePart(f, dob);
      } else if (key == 'c10Board' || key == 'c12Board') {
        option = matchBoardOption(f.options, raw) ?? matchOption(f.options, raw);
      } else {
        option = matchOption(f.options, raw);
      }
      if (option == null) {
        unsure.add(shown);
      } else if (option != f.selectedIndex || overwrite) {
        actions.add(FillAction(f.ref, key, shown, option: option));
      }
      continue;
    }

    // A CGPA in a percentage box, or the other way round, is wrong.
    if (key.endsWith('Percent') && _marksMismatch(f, raw)) {
      unsure.add(shown);
      continue;
    }
    var text = raw;
    if (key == 'dob') {
      final d = DateTime.tryParse(raw);
      if (d != null) text = DateFormat(dateFormatFor(f, exam?.transform), 'en_US').format(d);
    } else if (exam?.transform == 'upper') {
      text = applyTransform(raw, 'upper');
    }
    final max = f.maxLength;
    if (max != null && max > 0 && text.length > max) {
      unsure.add(shown);
      continue;
    }
    if (text != f.value) {
      final iso = key == 'dob' ? DateTime.tryParse(raw) : null;
      actions.add(FillAction(f.ref, key, shown,
          text: text, date: iso == null ? null : DateFormat('yyyy-MM-dd', 'en_US').format(iso)));
    }
  }
  return FillPlan(actions, unsure);
}

bool _marksMismatch(FormFieldInfo f, String raw) {
  final value = double.tryParse(raw.replaceAll('%', '').trim());
  if (value == null) return false;
  final own = normalize('${f.label} ${f.placeholder}');
  final cgpaBox = ['cgpa', 'gpa', 'grade point', 'out of 10'].any((w) => _hasPhrase(own, w));
  final percentBox = !cgpaBox && ['percentage', 'percent'].any((w) => _hasPhrase(own, w));
  return (value <= 10 && percentBox) || (value > 10 && cgpaBox);
}
