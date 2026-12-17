// Checks the form filler against a real portal page, without the app.
//
// 1. Export the page scripts:
//      PORTAL_CHECK_OUT=/some/dir flutter test tool/portal_check/plan_test.dart --name scripts
// 2. Run tool/portal_check/check.js (headless Chrome) on a portal page; it
//    writes the fields collectScript finds to fields.json.
// 3. Plan the fill with a made-up profile:
//      PORTAL_CHECK_FIELDS=/some/dir/fields.json flutter test tool/portal_check/plan_test.dart --name plan
//    It prints every field, the profile key it matched and what would be
//    filled, and writes plan.json (actions) next to fields.json, which
//    check.js --apply can put into the page to look at.
import 'dart:convert';
import 'dart:io';

import 'package:examkit/core/imaging/image_spec.dart';
import 'package:examkit/features/autofill/data/fill_script.dart';
import 'package:examkit/features/autofill/data/form_fill.dart';
import 'package:examkit/features/autofill/data/upload_match.dart';
import 'package:examkit/features/exams/data/exam_spec.dart';
import 'package:examkit/features/vault/data/vault_doc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Made-up candidate: never a real person's details.
const sampleProfile = {
  'fullName': 'Asha Kumari Verma',
  'nameHindi': 'आशा कुमारी वर्मा',
  'dob': '2004-08-15',
  'gender': 'Female',
  'maritalStatus': 'Unmarried',
  'nationality': 'Indian',
  'religion': 'Hindu',
  'fatherName': 'Ramesh Verma',
  'motherName': 'Sunita Devi',
  'mobile': '9000000001',
  'altMobile': '9000000002',
  'email': 'asha.sample@example.com',
  'addrLine1': 'House 12, Gali 3',
  'addrLine2': 'Kankarbagh',
  'city': 'Patna',
  'district': 'Patna',
  'state': 'Bihar',
  'pin': '800020',
  'tehsil': 'Patna Sadar',
  'postOffice': 'Kankarbagh',
  'policeStation': 'Kankarbagh',
  'areaType': 'Urban',
  'category': 'OBC (NCL)',
  'pwd': 'No',
  'exServiceman': 'No',
  'domicileState': 'Bihar',
  'aadhaarLast4': '1234',
  'c10Board': 'BSEB',
  'c10Roll': '123456',
  'c10School': 'Sample High School, Patna',
  'c10Year': '2020',
  'c10Month': 'May',
  'c10Percent': '82.4',
  'c12Board': 'BSEB',
  'c12Roll': '654321',
  'c12Year': '2022',
  'c12Percent': '78.2',
  'c12Stream': 'Science',
  'ugDegree': 'B.Sc. (Agriculture)',
  'ugSubject': 'Agronomy',
  'ugUniversity': 'Sample Agricultural University',
  'ugYear': '2025',
  'ugPercent': '7.9',
  'heightCm': '160',
  'idMark1': 'Mole on left cheek',
};

void main() {
  final env = Platform.environment;

  test('scripts', () {
    final out = env['PORTAL_CHECK_OUT'];
    if (out == null) return;
    Directory(out).createSync(recursive: true);
    // Async scripts with result id "x"; check.js polls result.js.
    File('$out/collect.js').writeAsStringSync(collectScript('x'));
    File('$out/result.js').writeAsStringSync(resultScript('x'));
    File('$out/watch.js').writeAsStringSync(watchScript);
    File('$out/undo.js').writeAsStringSync(undoScript);
    // apply.js: check.js puts the plan in place of [{"__plan__":1}].
    File('$out/apply.js').writeAsStringSync(applyScript('x', const [{'__plan__': 1}]));
  });

  test('plan', () {
    final path = env['PORTAL_CHECK_FIELDS'];
    if (path == null) return;
    final fields = [
      for (final f in jsonDecode(File(path).readAsStringSync()) as List<dynamic>)
        FormFieldInfo.fromJson(f as Map<String, dynamic>),
    ];
    final plan = planFill(fields, sampleProfile);
    final byRef = {for (final a in plan.actions) a.ref: a};
    const spec = ImageSpec(minKb: 10, maxKb: 50, widthPx: 200, heightPx: 230);
    final uploads = [
      for (final (slot, from) in [
        ('photo', DocType.photo),
        ('signature', DocType.signature),
        ('left_thumb', DocType.leftThumb),
        ('declaration', DocType.declaration),
      ])
        UploadSlot(slot: slot, label: slot, from: from, spec: spec),
    ];
    final lines = <String>[];
    for (final f in fields) {
      final a = byRef[f.ref];
      final key = isPrivateField(f) ? '(private)' : (a?.profileKey ?? matchProfileKey(f) ?? '-');
      final fill = f.isFile
          ? 'upload: ${matchUpload(f, uploads)?.slot ?? '-'}'
          : a == null
              ? (plan.unsure.contains(f.label.isNotEmpty ? f.label : f.name) ? 'UNSURE' : '')
              : a.text ?? '#${a.option} "${f.options[a.option!].$2}"';
      final opts = f.isChoice ? ' [${f.options.length} options]' : '';
      lines.add('${f.tag}/${f.type} | ${f.label} | ctx: ${f.context} | name: ${f.name}$opts\n    -> $key  $fill');
    }
    final summary = 'fields ${fields.length}, filled ${plan.actions.length}, unsure ${plan.unsure.length}';
    File(path.replaceFirst(RegExp(r'[^/]+$'), 'plan.txt')).writeAsStringSync('${lines.join('\n')}\n$summary\n');
    File(path.replaceFirst(RegExp(r'[^/]+$'), 'plan.json'))
        .writeAsStringSync(jsonEncode([for (final a in plan.actions) a.toJson()]));
    // ignore: avoid_print
    print(summary);
  });
}
