import 'package:examkit/features/exams/data/exam_filter.dart';
import 'package:examkit/features/exams/data/exam_spec.dart';
import 'package:flutter_test/flutter_test.dart';

ExamSpec _exam(String id, String name, String body, String group,
        {String? state, bool sizes = false, Map<String, dynamic>? age}) =>
    ExamSpec.fromJson({
      'id': id,
      'name': name,
      'body': body,
      'group': group,
      'specVersion': 1,
      'lastVerified': '2026-12-16',
      'verified': true,
      'state': ?state,
      'age': ?age,
      'uploads': [
        if (sizes)
          {
            'slot': 'photo',
            'label': 'Photo',
            'from': 'photo',
            'process': 'photo',
            'px': {'w': 200, 'h': 230},
            'kb': {'min': 20, 'max': 50},
          },
      ],
    });

void main() {
  // 21–30 on 01.08.2026; OBC +3.
  final age = {
    'cutoff': '2026-08-01',
    'bornNotBefore': '1995-08-02',
    'bornNotAfter': '2005-08-01',
    'relaxation': {'OBC (NCL)': 3},
    'label': 'test',
  };
  final cgl = _exam('ssc-cgl', 'SSC CGL', 'SSC', 'SSC & Railways', sizes: true, age: age);
  final bpsc = _exam('bpsc-tre', 'BPSC TRE 4.0 (Bihar teachers)', 'BPSC', 'Teaching', state: 'Bihar', age: age);
  final brPolice = _exam('br-police-si', 'Bihar Police SI', 'BPSSC', 'State Police', state: 'Bihar', sizes: true);
  final upTet = _exam('uptet', 'UPTET', 'UPESSC', 'Teaching', state: 'Uttar Pradesh');
  final all = [cgl, bpsc, brPolice, upTet];
  List<String> ids(ExamFilter f, {Map<String, String> profile = const {}, Set<String> goals = const {}}) =>
      [for (final e in filterExams(all, f, profile: profile, goalIds: goals)) e.id];

  group('search', () {
    test('every word must match, in any order, across name, body, state and group', () {
      expect(ids(const ExamFilter(query: 'police bihar')), ['br-police-si']);
      expect(ids(const ExamFilter(query: 'cgl ssc')), ['ssc-cgl']);
      expect(ids(const ExamFilter(query: 'Bihar')), ['bpsc-tre', 'br-police-si']);
      expect(ids(const ExamFilter(query: 'upessc')), ['uptet']);
      expect(ids(const ExamFilter(query: '  ')), hasLength(4));
    });

    test('"teacher" also finds the Teaching group', () {
      expect(ids(const ExamFilter(query: 'teacher')), ['bpsc-tre', 'uptet']);
    });
  });

  test('a state shows its exams plus all-India ones; "" shows all-India only', () {
    expect(ids(const ExamFilter(state: 'Bihar')), ['ssc-cgl', 'bpsc-tre', 'br-police-si']);
    expect(ids(const ExamFilter(state: '')), ['ssc-cgl']);
  });

  test('category, goals and sizes combine', () {
    expect(ids(const ExamFilter(group: 'Teaching')), ['bpsc-tre', 'uptet']);
    expect(ids(const ExamFilter(myGoals: true), goals: {'uptet', 'ssc-cgl'}), ['ssc-cgl', 'uptet']);
    expect(ids(const ExamFilter(withSizes: true)), ['ssc-cgl', 'br-police-si']);
    expect(ids(const ExamFilter(withSizes: true, state: 'Bihar', group: 'State Police')), ['br-police-si']);
  });

  group('age', () {
    test('fit uses date of birth and category relaxation', () {
      expect(ageFitFor(cgl, const {}), AgeFit.unknown);
      expect(ageFitFor(upTet, const {'dob': '2000-01-01'}), AgeFit.unknown);
      expect(ageFitFor(cgl, const {'dob': '2000-01-01'}), AgeFit.fits);
      expect(ageFitFor(cgl, const {'dob': '2007-01-01'}), AgeFit.tooYoung);
      expect(ageFitFor(cgl, const {'dob': '1994-01-01'}), AgeFit.tooOld);
      expect(ageFitFor(cgl, const {'dob': '1994-01-01', 'category': 'OBC (NCL)'}), AgeFit.fits);
    });

    test('"Age fits me" hides only exams the student is outside of', () {
      // Too old for the two exams with an age rule; the others have none and stay.
      expect(ids(const ExamFilter(ageFits: true), profile: const {'dob': '1990-01-01'}), ['br-police-si', 'uptet']);
      expect(ids(const ExamFilter(ageFits: true), profile: const {'dob': '2000-01-01'}), hasLength(4));
    });
  });

  test('active filters are counted, the search text is not', () {
    expect(const ExamFilter().isActive, isFalse);
    expect(const ExamFilter(query: 'x').activeCount, 0);
    expect(const ExamFilter(query: 'x').isActive, isTrue);
    expect(const ExamFilter(state: '', group: 'Banking', ageFits: true).activeCount, 3);
  });
}
