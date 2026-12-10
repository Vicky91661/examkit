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
