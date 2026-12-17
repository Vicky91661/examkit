// Matching rules added after checking the fill against live portals
// (SSC OTR, NTA sign-in, UP Police OTR) with a made-up profile.
import 'package:examkit/features/autofill/data/form_fill.dart';
import 'package:examkit/features/autofill/data/portals.dart';
import 'package:examkit/features/profile/data/boards.dart';
import 'package:flutter_test/flutter_test.dart';

FormFieldInfo f(String label,
        {String tag = 'input',
        String context = '',
        String name = '',
        List<(String, String)> options = const [],
        bool readOnly = false}) =>
    FormFieldInfo(
        ref: label, tag: tag, label: label, context: context, name: name, options: options, readOnly: readOnly);

void main() {
  group('boards', () {
    test('short forms match only on their own', () {
      expect(boardOf('BSEB')?.name, startsWith('Bihar School'));
      expect(boardOf('Bihar School Examination Board')?.name, startsWith('Bihar School'));
      expect(boardOf('Bihar Board of Open Schooling and Examination')?.name, isNot(startsWith('Bihar School')));
      expect(boardOf('CBSE')?.name, 'CBSE');
    });

    test('a dropdown gets the board, not one that merely shares a word', () {
      const options = [
        ('', 'Select'),
        ('1', 'Bihar Board of Open Schooling and Examination'),
        ('2', 'Bihar School Examination Board'),
        ('3', 'Central Board of Secondary Education'),
      ];
      expect(matchBoardOption(options, 'BSEB'), 2);
      expect(matchBoardOption(options, 'CBSE'), 3);
    });
  });

  group('education level carries to the next questions', () {
    test('Board → Roll → Year all use the same level', () {
      final profile = {'c10Board': 'CBSE', 'c10Roll': '1234567', 'c10Year': '2018', 'c12Roll': '7654321'};
      final plan = planFill([
        f('Matriculation Board', tag: 'select', options: const [('', 'Select'), ('1', 'CBSE')]),
        f('Roll Number'),
        f('Year of Passing'),
      ], profile);
      expect(plan.actions.map((a) => a.profileKey), ['c10Board', 'c10Roll', 'c10Year']);
    });
  });

  group('ICAR ASRB style form', () {
    const c10 = 'Grading System | Matriculation / Secondary (10th Standard)';
    const ug = "Graduation / Bachelor's Degree (Qualifying Academic Pillar)";
    final profile = {
      'c10Board': 'CBSE', 'c10School': 'Sample School', 'c10Roll': '7000001', 'c10Year': '2015',
      'c10Month': 'May', 'c10Percent': '8.6',
      'ugSubject': 'Agronomy', 'ugUniversity': 'Sample University', 'ugYear': '2020', 'ugPercent': '72.5',
      'nationality': 'Indian', 'maritalStatus': 'Unmarried',
      'tehsil': 'Sample Tehsil', 'postOffice': 'Sample PO', 'policeStation': 'Sample PS', 'areaType': 'Rural',
    };
    String? key(String label, {String context = ''}) => matchProfileKey(f(label, context: context));

    test('the level comes from the nearest heading that names one', () {
      expect(key('Board / University Council', context: c10), 'c10Board');
      expect(key('School / Institute Name & Location', context: c10), 'c10School');
      expect(key('Roll No. / Hall Ticket No.', context: c10), 'c10Roll');
      expect(key('Month', context: c10), 'c10Month');
      expect(key('Grading System / Evaluation Scheme', context: c10), 'c10Scheme');
      expect(key('Specialization / Discipline Focus', context: ug), 'ugSubject');
      expect(key('Awarding University / Institute', context: ug), 'ugUniversity');
      expect(key('Degree Awarded / Pursuing', context: ug), 'ugDegree');
      expect(key('Degree Status', context: ug), 'ugStatus');
    });

    test('numbers and places the profile does not keep are left alone', () {
      expect(key('Certificate / Marksheet Serial No.', context: c10), isNull);
      expect(key('University Student ID / Enrolment No.', context: ug), isNull);
      expect(key('State of University', context: ug), isNull);
      expect(key('Board (State / Central)', context: c10), 'c10Board');
      expect(key('Marital Status', context: ug), 'maritalStatus');
    });

    test('address extras, citizenship and derived choices', () {
      expect(key('Tehsil / Taluk / Mandal'), 'tehsil');
      expect(key('Post Office'), 'postOffice');
      expect(key('Police Station'), 'policeStation');
      expect(key('Belongs to Rural or Urban Area?'), 'areaType');
      expect(key('Are you a Citizen of India?'), 'citizenIndia');
      expect(profileValue(profile, 'citizenIndia'), 'Yes');
      expect(profileValue(profile, 'c10Scheme'), 'CGPA');
      expect(profileValue(profile, 'ugScheme'), 'Percentage');
      expect(profileValue(profile, 'ugStatus'), 'Completed');
      expect(profileValue({'ugYear': '${DateTime.now().year + 1}'}, 'ugStatus'), 'Appearing');
    });

    test('fills choices and keeps a CGPA out of a percentage box', () {
      final plan = planFill([
        f('Month', tag: 'select', context: c10, options: const [('', 'Month'), ('4', 'April'), ('5', 'May')]),
        f('Grading System / Evaluation Scheme', tag: 'radio', context: c10,
            options: const [('P', 'Marks & Percentage (%)'), ('C', 'CGPA (10.0 Scale)')]),
        f('Percentage (%)', context: c10),
        f('CGPA Secured (out of 10)', context: c10),
        f('Belongs to Rural or Urban Area?', tag: 'radio', options: const [('R', 'Rural (ग्रामीण)'), ('U', 'Urban (शहरी)')]),
      ], profile);
      expect({for (final a in plan.actions) a.profileKey: a.option ?? a.text},
          {'c10Month': 2, 'c10Scheme': 1, 'c10Percent': '8.6', 'areaType': 0});
      expect(plan.unsure, ['Percentage (%)']);
    });
  });

  group('highest qualification', () {
    final profile = {'c10Board': 'CBSE', 'c12Board': 'CBSE', 'ugDegree': 'B.Sc'};
    test('is derived from the filled levels, for lists only', () {
      expect(profileValue(profile, 'highestQualification'), 'Graduation');
      final list = f('Highest Qualification',
          tag: 'select', options: const [('', 'Select'), ('1', '10th'), ('2', '12th'), ('3', 'Graduation')]);
      expect(planFill([list], profile).actions.single.option, 3);
      expect(planFill([f('Highest Qualification')], profile).actions, isEmpty);
    });
  });

  test('"changed your name?" is not the name', () {
    expect(matchProfileKey(f('Have you ever changed your name?', tag: 'radio')), isNot('fullName'));
    expect(matchProfileKey(f('Previous Name')), isNot('fullName'));
    expect(matchProfileKey(f('Full Name')), 'fullName');
  });

  test('read-only boxes only get the date of birth, with the ISO date for pickers', () {
    final profile = {'dob': '2002-08-15', 'fullName': 'Asha Kumari Verma'};
    final plan = planFill([f('Date of Birth', readOnly: true), f('Name', readOnly: true)], profile);
    final a = plan.actions.single;
    expect(a.profileKey, 'dob');
    expect(a.date, '2002-08-15');
  });

  test('UP Police OTR site is trusted, look-alikes are not', () {
    const catalog = PortalCatalog([], ['.gov.in', 'upprpb.in']);
    expect(catalog.isTrusted(Uri.parse('https://www.upprpb.in/#/auth/register')), isTrue);
    expect(catalog.isTrusted(Uri.parse('https://upprpb.in.example.com/')), isFalse);
    expect(catalog.isTrusted(Uri.parse('https://fakeupprpb.in/')), isFalse);
    expect(catalog.isTrusted(Uri.parse('http://www.upprpb.in/')), isFalse);
  });
}
