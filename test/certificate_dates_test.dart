import 'package:examkit/features/ocr/data/certificate_dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 12);

  test('dates in common formats', () {
    expect(datesIn('on 05/03/2026 and 2026-04-01, also 7th March, 2025'),
        [DateTime(2026, 3, 5), DateTime(2026, 4, 1), DateTime(2025, 3, 7)]);
    expect(datesIn('31/02/2026 is not a date'), isEmpty);
  });

  test('labelled issue date, same row or next row', () {
    expect(certificateDates(['Name: Asha Kumari', 'Date of Issue: 14/08/2026'], today).issuedOn,
        DateTime(2026, 8, 14));
    expect(certificateDates(['Issue Date', '02-07-2026'], today).issuedOn, DateTime(2026, 7, 2));
    expect(certificateDates(['जारी करने की तिथि : 10/09/2026'], today).issuedOn, DateTime(2026, 9, 10));
    expect(certificateDates(['निर्गत तिथि- 03.10.2026'], today).issuedOn, DateTime(2026, 10, 3));
  });

  test('date of birth is never taken as the issue date', () {
    final d = certificateDates([
      'Date of Birth: 12/05/2004',
      'Certificate No. BRCCO/2026/123',
      'Date: 21/11/2026',
    ], today);
    expect(d.issuedOn, DateTime(2026, 11, 21));

    final fallback = certificateDates(['DOB 01/01/2005', 'Patna 18/06/2026'], today);
    expect(fallback.issuedOn, DateTime(2026, 6, 18));
  });

  test('future dates are not issue dates', () {
    expect(certificateDates(['Date of issue: 01/01/2030'], today).issuedOn, isNull);
  });

  test('printed validity date', () {
    final d = certificateDates(['Date of Issue: 14/08/2026', 'Valid up to: 13/08/2027'], today);
    expect(d.validUntil, DateTime(2027, 8, 13));
    expect(certificateDates(['दिनांक 01/04/2026', 'वैधता तिथि 31/03/2027'], today).validUntil,
        DateTime(2027, 3, 31));
  });

  test('validity as a period from issue', () {
    // Wording some EWS certificates carry.
    final d = certificateDates(['Date of Issue: 14/08/2026', '(Valid for next 1 year from date of issue)'], today);
    expect(d.validUntil, DateTime(2027, 8, 13));
    expect(certificateDates(['Issued on 01/06/2026', 'This certificate is valid for six months'], today).validUntil,
        DateTime(2026, 11, 30));
  });

  test('validity for a financial year', () {
    expect(certificateDates(['Date: 20/05/2026', 'This certificate is valid for the year 2026-27'], today).validUntil,
        DateTime(2027, 3, 31));
  });

  test('income year is not mistaken for validity', () {
    final d = certificateDates(['Gross annual income for the financial year 2025-26', 'Date: 20/05/2026'], today);
    expect(d.issuedOn, DateTime(2026, 5, 20));
    expect(d.validUntil, isNull);
  });

  test('nothing readable', () {
    expect(certificateDates(['Government of Bihar', 'Income Certificate'], today).isEmpty, isTrue);
  });
}
