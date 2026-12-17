enum FieldKind { text, date, choice, number, phone, email }

class ProfileField {
  const ProfileField(this.key, this.label,
      {this.kind = FieldKind.text, this.options = const [], this.hint});
  final String key;
  final String label;
  final FieldKind kind;
  final List<String> options;
  final String? hint;
}

class ProfileSection {
  const ProfileSection(this.id, this.title, this.fields);

  /// Stable id used to look up the translated title.
  final String id;
  final String title;
  final List<ProfileField> fields;
}

/// Months as forms list them; stored in English like other choices.
const monthOptions = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// The Master Profile: every field the common exam forms ask for, typed once.
/// Dates are stored as yyyy-MM-dd and formatted per portal by FieldMap
/// transforms.
const profileSections = <ProfileSection>[
  ProfileSection('personal', 'Personal', [
    ProfileField('fullName', 'Full name (as in 10th certificate)'),
    ProfileField('firstName', 'First name'),
    ProfileField('middleName', 'Middle name'),
    ProfileField('lastName', 'Last name / surname'),
    ProfileField('nameHindi', 'Name in Hindi (Devanagari)'),
    ProfileField('dob', 'Date of birth', kind: FieldKind.date),
    ProfileField('gender', 'Gender',
        kind: FieldKind.choice, options: ['Male', 'Female', 'Transgender']),
    ProfileField('maritalStatus', 'Marital status',
        kind: FieldKind.choice, options: ['Unmarried', 'Married', 'Divorced', 'Widowed']),
    ProfileField('nationality', 'Nationality', hint: 'Indian'),
    ProfileField('religion', 'Religion',
        kind: FieldKind.choice,
        options: ['Hindu', 'Muslim', 'Christian', 'Sikh', 'Buddhist', 'Jain', 'Parsi', 'Other']),
  ]),
  ProfileSection('family', 'Family', [
    ProfileField('fatherName', "Father's name"),
    ProfileField('motherName', "Mother's name"),
    ProfileField('guardianName', "Guardian's name (if any)"),
  ]),
  ProfileSection('contact', 'Contact', [
    ProfileField('mobile', 'Mobile number', kind: FieldKind.phone),
    ProfileField('altMobile', 'Alternate mobile', kind: FieldKind.phone),
    ProfileField('email', 'Email', kind: FieldKind.email),
  ]),
  ProfileSection('address', 'Address', [
    ProfileField('addrLine1', 'House / street'),
    ProfileField('addrLine2', 'Locality / village'),
    ProfileField('city', 'City / town'),
    ProfileField('tehsil', 'Tehsil / taluk / mandal'),
    ProfileField('district', 'District'),
    ProfileField('state', 'State'),
    ProfileField('pin', 'PIN code', kind: FieldKind.number),
    ProfileField('postOffice', 'Post office'),
    ProfileField('policeStation', 'Police station'),
    ProfileField('areaType', 'Rural or urban area', kind: FieldKind.choice, options: ['Rural', 'Urban']),
  ]),
  ProfileSection('category', 'Category & reservation', [
    ProfileField('category', 'Category',
        kind: FieldKind.choice,
        options: ['General (UR)', 'EWS', 'OBC (NCL)', 'SC', 'ST']),
    ProfileField('pwd', 'Person with disability (PwD)',
        kind: FieldKind.choice, options: ['No', 'Yes']),
    ProfileField('pwdType', 'PwD type and percentage'),
    ProfileField('exServiceman', 'Ex-serviceman',
        kind: FieldKind.choice, options: ['No', 'Yes']),
    ProfileField('domicileState', 'Domicile state'),
  ]),
  ProfileSection('identity', 'Identity', [
    ProfileField('aadhaarLast4', 'Aadhaar (last 4 digits only)',
        kind: FieldKind.number, hint: 'Only the last 4 digits are stored'),
  ]),
  ProfileSection('class10', 'Class 10', [
    ProfileField('c10Board', 'Board'),
    ProfileField('c10Roll', 'Roll number'),
    ProfileField('c10School', 'School name'),
    ProfileField('c10Year', 'Passing year', kind: FieldKind.number),
    ProfileField('c10Month', 'Passing month', kind: FieldKind.choice, options: monthOptions),
    ProfileField('c10Percent', 'Percentage / CGPA'),
  ]),
  ProfileSection('class12', 'Class 12', [
    ProfileField('c12Board', 'Board'),
    ProfileField('c12Roll', 'Roll number'),
    ProfileField('c12School', 'School name'),
    ProfileField('c12Year', 'Passing year', kind: FieldKind.number),
    ProfileField('c12Month', 'Passing month', kind: FieldKind.choice, options: monthOptions),
    ProfileField('c12Percent', 'Percentage / CGPA'),
    ProfileField('c12Stream', 'Stream / subjects'),
  ]),
  ProfileSection('graduation', 'Graduation', [
    ProfileField('ugDegree', 'Degree'),
    ProfileField('ugSubject', 'Subject / specialisation'),
    ProfileField('ugCollege', 'College / institute'),
    ProfileField('ugUniversity', 'University'),
    ProfileField('ugYear', 'Passing year (expected, if still studying)', kind: FieldKind.number),
    ProfileField('ugMonth', 'Passing month', kind: FieldKind.choice, options: monthOptions),
    ProfileField('ugPercent', 'Percentage / CGPA'),
  ]),
  ProfileSection('postGraduation', 'Post-graduation', [
    ProfileField('pgDegree', 'Degree'),
    ProfileField('pgSubject', 'Subject / specialisation'),
    ProfileField('pgCollege', 'College / institute'),
    ProfileField('pgUniversity', 'University'),
    ProfileField('pgYear', 'Passing year (expected, if still studying)', kind: FieldKind.number),
    ProfileField('pgMonth', 'Passing month', kind: FieldKind.choice, options: monthOptions),
    ProfileField('pgPercent', 'Percentage / CGPA'),
  ]),
  ProfileSection('physical', 'Physical', [
    ProfileField('heightCm', 'Height (cm)', kind: FieldKind.number),
    ProfileField('idMark1', 'Identification mark 1'),
    ProfileField('idMark2', 'Identification mark 2'),
  ]),
];

final allProfileFields = [for (final s in profileSections) ...s.fields];

ProfileField? profileFieldByKey(String key) {
  for (final f in allProfileFields) {
    if (f.key == key) return f;
  }
  return null;
}
