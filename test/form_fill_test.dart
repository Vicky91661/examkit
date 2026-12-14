import 'package:examkit/features/autofill/data/form_fill.dart';
import 'package:examkit/features/exams/data/exam_spec.dart';
import 'package:flutter_test/flutter_test.dart';

FormFieldInfo field(String label,
        {String tag = 'input', String type = 'text', String name = '', String placeholder = '', String context = '',
        String value = '', int? maxLength, List<(String, String)> options = const [], int selected = -1}) =>
    FormFieldInfo(
        ref: label, tag: tag, type: type, label: label, name: name, placeholder: placeholder, context: context,
        value: value, maxLength: maxLength, options: options, selectedIndex: selected);

const profile = {
  'fullName': 'Asha Kumari Verma',
  'fatherName': 'Ramesh Verma',
  'motherName': 'Sunita Devi',
  'dob': '2002-08-15',
  'gender': 'Female',
  'category': 'OBC (NCL)',
  'pwd': 'No',
  'mobile': '9876543210',
  'email': 'asha@example.com',
  'addrLine1': 'House 12, Gali 3',
  'city': 'Patna',
  'district': 'Patna',
  'state': 'Bihar',
  'pin': '800001',
  'c10Board': 'BSEB',
  'c10Year': '2018',
  'c10Roll': '123456',
  'c12Board': 'BSEB',
  'c12Year': '2020',
  'ugUniversity': 'Patna University',
  'aadhaarLast4': '4321',
};

void main() {
  group('recognises fields', () {
    final cases = {
      "Candidate's Name": 'fullName',
      'Name of the Candidate (as in Matriculation)': 'fullName',
      'अभ्यर्थी का नाम': 'fullName',
      "Father's Name": 'fatherName',
      'पिता का नाम': 'fatherName',
      "Mother's Name": 'motherName',
      'Date of Birth (DD/MM/YYYY)': 'dob',
      'जन्म तिथि': 'dob',
      'Gender': 'gender',
      'Mobile Number (OTP will be sent)': 'mobile',
      'Alternate Mobile No.': 'altMobile',
      'Confirm Email ID': 'email',
      'Address Line 1': 'addrLine1',
      'Village / Locality': 'addrLine2',
      'Pin Code': 'pin',
      'District': 'district',
      'State': 'state',
      'Domicile State': 'domicileState',
      'Category': 'category',
      'Person with Benchmark Disability (PwBD)': 'pwd',
      'Type of Disability': 'pwdType',
      'First Name': 'firstName',
      'Surname': 'lastName',
      'Name in Hindi': 'nameHindi',
      'Height (in cm)': 'heightCm',
      'Identification Mark 1': 'idMark1',
      'Identification Mark 2': 'idMark2',
    };
    cases.forEach((label, key) {
      test(label, () => expect(matchProfileKey(field(label)), key));
    });

    test('uses name/id attributes when there is no label', () {
      expect(matchProfileKey(field('', name: 'txtMobileNo')), 'mobile');
      expect(matchProfileKey(field('', name: 'ddlCategory')), 'category');
      expect(matchProfileKey(field('', name: 'father_name')), 'fatherName');
    });

    test('education fields use their section heading', () {
      expect(matchProfileKey(field('Board', context: 'Class 10th Details')), 'c10Board');
      expect(matchProfileKey(field('Year of Passing', context: 'Matriculation / Equivalent')), 'c10Year');
      expect(matchProfileKey(field('Roll Number', context: 'Intermediate (10+2)')), 'c12Roll');
      expect(matchProfileKey(field('Name of University', context: 'Graduation')), 'ugUniversity');
      expect(matchProfileKey(field('12th Passing Year')), 'c12Year');
      expect(matchProfileKey(field('High School Board')), 'c10Board');
    });

    test('never touches secrets, codes and numbers ExamKit does not keep', () {
      for (final l in ['Enter Captcha', 'Enter OTP', 'Password', 'Confirm Password', 'Registration Number',
          'Security Question', 'Account Number', 'IFSC Code', 'User ID', 'कैप्चा भरें']) {
        expect(matchProfileKey(field(l)), isNull, reason: l);
      }
    });

    test('Aadhaar only when the box takes the last 4 digits', () {
      expect(matchProfileKey(field('Aadhaar Number', maxLength: 12)), isNull);
      expect(matchProfileKey(field('Last 4 digits of Aadhaar')), 'aadhaarLast4');
    });

    test('unrelated "name" fields are not the candidate name', () {
      for (final l in ['Name of School', 'Bank Name', 'Name of Board', 'Name of Post', 'Exam Centre Name']) {
        expect(matchProfileKey(field(l)), isNot('fullName'), reason: l);
      }
    });
  });

  group('choices', () {
    test('category options in many spellings', () {
      expect(matchOption([('', '--Select--'), ('1', 'GEN'), ('2', 'OBC'), ('3', 'SC')], 'OBC (NCL)'), 2);
      expect(matchOption([('', 'Select'), ('UR', 'Unreserved'), ('EWS', 'EWS')], 'General (UR)'), 1);
      expect(matchOption([('0', 'Choose'), ('a', 'General'), ('b', 'Other Backward Class (NCL)')], 'OBC (NCL)'), 2);
      expect(matchOption([('', 'Select'), ('1', 'अनुसूचित जाति'), ('2', 'अनुसूचित जनजाति')], 'ST'), 2);
    });

    test('gender codes', () {
      expect(matchOption([('M', 'Male'), ('F', 'Female'), ('T', 'Transgender')], 'Female'), 1);
      expect(matchOption([('', 'Select'), ('M', 'M'), ('F', 'F')], 'Male'), 1);
    });

    test('no guess when nothing matches', () {
      expect(matchOption([('1', 'Hindu'), ('2', 'Muslim')], 'OBC (NCL)'), isNull);
      expect(matchOption([('', 'Select')], 'SC'), isNull);
    });

    test('state names match exactly, not by a shared word', () {
      final states = [('', 'Select'), ('1', 'Andhra Pradesh'), ('2', 'Bihar'), ('3', 'Madhya Pradesh')];
      expect(matchOption(states, 'Bihar'), 2);
    });
  });

  group('plan', () {
    test('fills empty fields, formats the date, leaves filled ones alone', () {
      final plan = planFill([
        field("Candidate's Name"),
        field("Father's Name", value: 'ALREADY TYPED'),
        field('Date of Birth', placeholder: 'dd-mm-yyyy'),
        field('Gender', tag: 'radio', options: [('M', 'Male'), ('F', 'Female')]),
        field('Category', tag: 'select', options: [('', 'Select'), ('1', 'UR'), ('2', 'OBC')], selected: 0),
        field('Enter Captcha'),
      ], profile);
      final byKey = {for (final a in plan.actions) a.profileKey: a};
      expect(byKey.keys.toSet(), {'fullName', 'dob', 'gender', 'category'});
      expect(byKey['fullName']!.text, 'Asha Kumari Verma');
      expect(byKey['dob']!.text, '15-08-2002');
      expect(byKey['gender']!.option, 1);
      expect(byKey['category']!.option, 2);
    });

    test('overwrite replaces what is there', () {
      final plan = planFill([field("Father's Name", value: 'x')], profile, overwrite: true);
      expect(plan.actions.single.text, 'Ramesh Verma');
    });

    test('HTML date inputs get ISO dates; unknown text boxes get dd/MM/yyyy', () {
      expect(planFill([field('Date of Birth', type: 'date')], profile).actions.single.text, '2002-08-15');
      expect(planFill([field('DOB')], profile).actions.single.text, '15/08/2002');
      expect(planFill([field('Date of Birth', placeholder: 'YYYY-MM-DD')], profile).actions.single.text, '2002-08-15');
    });

    test('exam presets win: their label, key and transform', () {
      final plan = planFill([field("Candidate's Name")], profile,
          examFields: [const FieldMap("Candidate's Name", 'fullName', transform: 'upper')]);
      expect(plan.actions.single.text, 'ASHA KUMARI VERMA');
    });

    test('date of birth as three dropdowns', () {
      final days = [('', 'DD'), for (var d = 1; d <= 31; d++) ('$d', '$d')];
      final months = [('', 'MM'), for (final m in ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']) (m, m)];
      final years = [('', 'YYYY'), for (var y = 1980; y <= 2010; y++) ('$y', '$y')];
      final plan = planFill([
        field('Date of Birth', tag: 'select', name: 'dobDay', options: days, selected: 0),
        field('Date of Birth', tag: 'select', name: 'dobMonth', options: months, selected: 0),
        field('Date of Birth', tag: 'select', name: 'dobYear', options: years, selected: 0),
      ], profile);
      expect([for (final a in plan.actions) a.option], [15, 8, 2002 - 1980 + 1]);
    });

    test('first and last name come from the full name when not saved', () {
      final plan = planFill([field('First Name'), field('Middle Name'), field('Last Name')], profile);
      expect([for (final a in plan.actions) a.text], ['Asha', 'Kumari', 'Verma']);
    });

    test('unmatched options and too-long values are reported, not guessed', () {
      final plan = planFill([
        field('Category', tag: 'select', options: [('', 'Select'), ('1', 'Hindu')]),
        field("Candidate's Name", maxLength: 10),
      ], profile);
      expect(plan.actions, isEmpty);
      expect(plan.unsure, ['Category', "Candidate's Name"]);
    });

    test('empty profile values are skipped', () {
      expect(planFill([field('Height')], profile).actions, isEmpty);
    });
  });

  group('email in parts (IBPS)', () {
    const domains = [('', 'Domain Names'), ('gmail.com', 'gmail.com'), ('yahoo.com', 'yahoo.com'), ('Others', 'Others')];
    const name = FormFieldInfo(ref: 'e1', tag: 'input', type: 'text', label: 'Email ID *', name: 'txtemail', maxLength: 29);
    const list = FormFieldInfo(ref: 'e2', tag: 'select', name: 'seldomain', options: domains, selectedIndex: 0);
    const other = FormFieldInfo(ref: 'e3', tag: 'input', type: 'text', label: 'Others *', name: 'txtothdomain', maxLength: 30);
    const confirm = FormFieldInfo(ref: 'e4', tag: 'input', type: 'text', label: 'Confirm Email ID *', name: 'txtcemail', maxLength: 60);
    Map<String, Object?> plan(List<FormFieldInfo> fields, String email) => {
          for (final a in planFill(fields, {...profile, 'email': email}).actions) a.ref: a.text ?? a.option,
        };

    test('a listed domain is picked', () {
      expect(plan([name, list, confirm], 'asha.v@gmail.com'), {'e1': 'asha.v', 'e2': 1, 'e4': 'asha.v@gmail.com'});
    });
    test('another domain picks Others, then fills its box', () {
      expect(plan([name, list, confirm], 'asha@example.com'), {'e1': 'asha', 'e2': 3, 'e4': 'asha@example.com'});
      expect(plan([name, list, other, confirm], 'asha@example.com'), {'e1': 'asha', 'e2': 3, 'e3': 'example.com', 'e4': 'asha@example.com'});
    });
    test('a single email box still gets the whole address', () {
      expect(plan([confirm], 'asha@example.com'), {'e4': 'asha@example.com'});
    });
  });
}
