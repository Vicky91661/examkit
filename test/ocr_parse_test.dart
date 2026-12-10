import 'package:examkit/features/ocr/data/ocr_parse.dart';
import 'package:flutter_test/flutter_test.dart';

/// Made-up people and a fake Aadhaar number with a valid checksum.
Map<String, String> asMap(List<OcrSuggestion> s) => {for (final x in s) x.key: x.value};

void main() {
  group('Aadhaar front', () {
    test('reads name, Hindi name, DOB, gender and last 4 digits', () {
      final m = asMap(parseAadhaarFront([
        'भारत सरकार',
        'GOVERNMENT OF INDIA',
        'राहुल कुमार',
        'Rahul Kumar',
        'जन्म तिथि/DOB: 15/08/2001',
        'पुरुष/ MALE',
        '2345 6789 0124',
        'मेरा आधार, मेरी पहचान',
      ]));
      expect(m['fullName'], 'Rahul Kumar');
      expect(m['nameHindi'], 'राहुल कुमार');
      expect(m['dob'], '2001-08-15');
      expect(m['gender'], 'Male');
      expect(m['aadhaarLast4'], '0124');
    });

    test('female, all-caps name and DOB on the next row', () {
      final m = asMap(parseAadhaarFront([
        'Government of India',
        'PRIYA SINGH',
        'DOB',
        '03-11-1999',
        'FEMALE',
      ]));
      expect(m['fullName'], 'Priya Singh');
      expect(m['dob'], '1999-11-03');
      expect(m['gender'], 'Female');
      expect(m.containsKey('aadhaarLast4'), isFalse);
    });

    test('a misread number fails the checksum and is not offered', () {
      expect(aadhaarLast4(['2345 6789 0123']), isNull);
      expect(aadhaarLast4(['2345 6789 0124']), '0124');
      expect(aadhaarLast4(['XXXX XXXX 4821']), '4821');
      expect(aadhaarLast4(['VID: 9134 5678 2345 6789']), isNull);
    });

    test('an impossible date is not offered', () {
      expect(asMap(parseAadhaarFront(['Amit Das', 'DOB: 31/02/2001']))['dob'], isNull);
    });
  });

  test('Aadhaar back: father, address, district, state, PIN', () {
    final m = asMap(parseAadhaarBack([
      'पता: S/O रमेश कुमार, ...',
      'Address: S/O Ramesh Kumar, House No 12,',
      'Ward 5, Rampur, PO: Rampur,',
      'DIST: Patna, Bihar - 800001',
      '2345 6789 0124',
    ]));
    expect(m['fatherName'], 'Ramesh Kumar');
    expect(m['state'], 'Bihar');
    expect(m['pin'], '800001');
    expect(m['district'], 'Patna');
    expect(m['addrLine1'], 'House No 12, Ward 5');
    expect(m['addrLine2'], 'Rampur');
  });

  test('Aadhaar back: W/O is not taken as the father', () {
    final m = asMap(parseAadhaarBack(['Address: W/O Suresh Rao, 4 Main Road, Chennai, Tamil Nadu 600001']));
    expect(m.containsKey('fatherName'), isFalse);
    expect(m['state'], 'Tamil Nadu');
    expect(m['pin'], '600001');
  });

  group('marksheets', () {
    test('CBSE Class 10 with labels in columns', () {
      final m = asMap(parseMarksheet([
        'CENTRAL BOARD OF SECONDARY EDUCATION',
        'SECONDARY SCHOOL EXAMINATION, 2017',
        'This is to certify that  RAHUL KUMAR',
        'Roll No.  1234567',
        "Mother's Name  SUNITA DEVI",
        "Father's/Guardian's Name  RAMESH KUMAR",
        'Date of Birth  15/08/2001',
        'Cumulative Grade Point Average (CGPA)  9.4',
      ], class12: false));
      expect(m['c10Board'], 'CBSE');
      expect(m['c10Year'], '2017');
      expect(m['fullName'], 'Rahul Kumar');
      expect(m['c10Roll'], '1234567');
      expect(m['motherName'], 'Sunita Devi');
      expect(m['fatherName'], 'Ramesh Kumar');
      expect(m['dob'], '2001-08-15');
      expect(m['c10Percent'], '9.4 CGPA');
    });

    test('BSEB Intermediate with total marks and faculty', () {
      final m = asMap(parseMarksheet([
        'BIHAR SCHOOL EXAMINATION BOARD, PATNA',
        'INTERMEDIATE ANNUAL EXAMINATION 2019',
        'Name of the Candidate : PRIYA SINGH',
        "Father's Name : AJAY SINGH",
        'Roll Code : 81001    Roll No. : 19010123',
        'Faculty : SCIENCE',
        'Grand Total  402 / 500',
      ], class12: true));
      expect(m['c12Board'], 'Bihar School Examination Board (BSEB)');
      expect(m['c12Year'], '2019');
      expect(m['fullName'], 'Priya Singh');
      expect(m['fatherName'], 'Ajay Singh');
      expect(m['c12Roll'], '19010123');
      expect(m['c12Stream'], 'Science');
      expect(m['c12Percent'], '80.4');
    });

    test('percentage label wins; year is not the birth year', () {
      final rows = [
        'Board of Secondary Education, Rajasthan',
        'Date of Birth: 02-01-2004',
        'Secondary Examination - 2020',
        'Percentage: 76.50',
      ];
      final m = asMap(parseMarksheet(rows, class12: false));
      expect(m['c10Board'], 'Board of Secondary Education, Rajasthan (RBSE)');
      expect(m['c10Year'], '2020');
      expect(m['c10Percent'], '76.5');
    });

    test('nothing is guessed from unrelated text', () {
      expect(parseMarksheet(['Hello', 'World'], class12: false), isEmpty);
    });
  });

  test('rows join pieces on the same printed line, left to right', () {
    final rows = rowsFromLines(const [
      OcrLine('RAHUL KUMAR', 300, 102, 500, 122),
      OcrLine('Name of Candidate', 20, 100, 200, 120),
      OcrLine('Roll No.', 20, 140, 100, 160),
      OcrLine('1234567', 300, 141, 400, 161),
      OcrLine('CBSE', 100, 10, 200, 40),
    ]);
    expect(rows, ['CBSE', 'Name of Candidate  RAHUL KUMAR', 'Roll No.  1234567']);
  });

  test('Aadhaar photo showing both sides gives front and back details once each', () {
    final m = parseDocument(OcrDocKind.aadhaar, [
      'GOVERNMENT OF INDIA',
      'Rahul Kumar',
      'DOB: 15/08/2001',
      'MALE',
      '2345 6789 0124',
      'Address: S/O Ramesh Kumar, House No 12, Rampur,',
      'DIST: Patna, Bihar - 800001',
      '2345 6789 0124',
    ]);
    final keys = m.map((s) => s.key).toList();
    expect(keys.toSet().length, keys.length);
    expect(asMap(m), containsPair('fullName', 'Rahul Kumar'));
    expect(asMap(m), containsPair('fatherName', 'Ramesh Kumar'));
    expect(asMap(m), containsPair('pin', '800001'));
    expect(asMap(m), containsPair('aadhaarLast4', '0124'));
  });

  test('ID numbers are masked in text shown on screen', () {
    expect(maskIdNumbers('No: 2345 6789 0124 ok'), 'No: XXXX XXXX 0124 ok');
    expect(maskIdNumbers('VID: 9134 5678 2345 6789'), 'VID: XXXX XXXX XXXX 6789');
    expect(maskIdNumbers('PIN 800001, roll 1234567'), 'PIN 800001, roll 1234567');
  });

  test('title case', () {
    expect(titleCase('RAHUL KUMAR'), 'Rahul Kumar');
    expect(titleCase('MD. ASIF'), 'Md. Asif');
    expect(titleCase('Rahul McKenzie'), 'Rahul McKenzie');
  });
}
