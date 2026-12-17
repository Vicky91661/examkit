/// Master documents kept in the Vault. Exam files are always generated from
/// these originals, which are never modified.
/// Names and hints shown to the user come from lib/l10n/labels.dart.
enum DocType {
  // Images that exam upload files are generated from.
  photo(DocGroup.examUploads),
  signature(DocGroup.examUploads),
  // Some state forms (UP, MP, Rajasthan…) also ask for the signature in Hindi.
  signatureHindi(DocGroup.examUploads),
  leftThumb(DocGroup.examUploads),
  declaration(DocGroup.examUploads),
  // Certificates kept ready to view, share or shrink (photo or PDF).
  aadhaar(DocGroup.identity),
  pan(DocGroup.identity),
  voterId(DocGroup.identity),
  drivingLicence(DocGroup.identity),
  class10(DocGroup.education),
  class12(DocGroup.education),
  graduation(DocGroup.education),
  postGraduation(DocGroup.education),
  caste(DocGroup.category),
  nclCentral(DocGroup.category),
  nclState(DocGroup.category),
  ewsCentral(DocGroup.category),
  ewsState(DocGroup.category),
  income(DocGroup.category),
  domicile(DocGroup.category),
  disability(DocGroup.category),
  other(DocGroup.other);

  const DocType(this.group);
  final DocGroup group;

  /// Only some forms ask for it, so it doesn't count toward "ready".
  bool get optional => this == signatureHindi;

  /// The exam upload sources every student should have.
  static Iterable<DocType> get essentialUploads => inGroup(DocGroup.examUploads).where((t) => !t.optional);

  /// Exam upload sources must be images; certificates may also be PDFs.
  bool get imageOnly => group == DocGroup.examUploads;

  /// Certificates most notices want issued in the current financial year.
  bool get renewsYearly =>
      this == nclCentral || this == nclState || this == ewsCentral || this == ewsState || this == income;

  static Iterable<DocType> inGroup(DocGroup g) => values.where((t) => t.group == g);
}

enum DocGroup { examUploads, identity, education, category, other }

class VaultDoc {
  const VaultDoc({
    required this.type,
    required this.path,
    required this.addedOn,
    this.ext = '.jpg',
    this.issuedOn,
    this.validUntil,
  });

  final DocType type;
  final String path;
  final DateTime addedOn;

  /// Extension of the original file (the stored file is `.enc`).
  final String ext;

  bool get isPdf => ext.toLowerCase() == '.pdf';

  /// Date printed on a certificate, entered by the student. Optional.
  final DateTime? issuedOn;

  /// Last day the certificate is valid, when printed on it (many state NCL
  /// and EWS certificates carry one). Entered by the student. Optional.
  final DateTime? validUntil;

  VaultDoc withIssuedOn(DateTime? date) =>
      VaultDoc(type: type, path: path, addedOn: addedOn, ext: ext, issuedOn: date, validUntil: validUntil);

  VaultDoc withValidUntil(DateTime? date) =>
      VaultDoc(type: type, path: path, addedOn: addedOn, ext: ext, issuedOn: issuedOn, validUntil: date);

  /// Last valid day: [validUntil] when given; otherwise, for income, NCL and
  /// EWS certificates with an issue date, 31 March ending the financial year
  /// they were issued in. Null when unknown or the certificate doesn't lapse.
  DateTime? get expiresOn {
    if (validUntil != null) return _dateOnly(validUntil!);
    final d = issuedOn;
    if (!type.renewsYearly || d == null) return null;
    return DateTime(financialYearStart(d).year + 1, 3, 31);
  }

  /// True once [expiresOn] has passed.
  bool isOutdated(DateTime now) {
    final e = expiresOn;
    return e != null && _dateOnly(now).isAfter(e);
  }

  /// True when it lapses within [window] from today (and hasn't yet).
  bool expiresSoon(DateTime now, {Duration window = reminderWindow}) {
    final e = expiresOn;
    if (e == null || isOutdated(now)) return false;
    return !e.isAfter(_dateOnly(now).add(window));
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'path': path,
        'addedOn': addedOn.toIso8601String(),
        'ext': ext,
        if (issuedOn != null) 'issuedOn': _day(issuedOn!),
        if (validUntil != null) 'validUntil': _day(validUntil!),
      };

  factory VaultDoc.fromJson(Map<String, dynamic> j) => VaultDoc(
        type: DocType.values.byName(j['type'] as String),
        path: j['path'] as String,
        addedOn: DateTime.parse(j['addedOn'] as String),
        ext: j['ext'] as String? ?? '.jpg',
        issuedOn: j['issuedOn'] == null ? null : DateTime.parse(j['issuedOn'] as String),
        validUntil: j['validUntil'] == null ? null : DateTime.parse(j['validUntil'] as String),
      );

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// How early a reminder comes before a certificate lapses.
const reminderWindow = Duration(days: 30);

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// 1 April of the Indian financial year that [now] falls in.
DateTime financialYearStart(DateTime now) => DateTime(now.month >= 4 ? now.year : now.year - 1, 4, 1);
