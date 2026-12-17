import 'dart:io';

import 'package:examkit/core/imaging/image_spec.dart';
import 'package:examkit/features/autofill/data/fill_script.dart';
import 'package:examkit/features/autofill/data/form_fill.dart';
import 'package:examkit/features/autofill/data/saved_answers.dart';
import 'package:examkit/features/autofill/data/upload_match.dart';
import 'package:examkit/features/exams/data/exam_spec.dart';
import 'package:examkit/features/vault/data/vault_doc.dart';
import 'package:flutter_test/flutter_test.dart';

FormFieldInfo field(String label,
        {String tag = 'input', String type = 'text', String name = '', String context = '', String value = '',
        int? maxLength, List<(String, String)> options = const [], int selected = -1, String accept = '',
        String? ref}) =>
    FormFieldInfo(
        ref: ref ?? label, tag: tag, type: type, label: label, name: name, context: context, value: value,
        maxLength: maxLength, options: options, selectedIndex: selected, accept: accept);

final now = DateTime(2026, 12, 10);

void main() {
  group('learning what the student typed', () {
    test('secrets and ID numbers are never offered', () {
      expect(learn(field('Password'), 'hunter2', {}), isNull);
      expect(learn(field('Enter OTP'), '123456', {}), isNull);
      expect(learn(field('Aadhaar Number', maxLength: 12), '123412341234', {}), isNull);
      expect(learn(field('Registration No.'), 'REG123', {}), isNull);
      expect(learn(field('Some ID'), 'ABCDE1234F', {}), isNull); // looks like a PAN
      expect(learn(field('Reference'), '123456789012', {}), isNull); // looks like Aadhaar
      expect(learn(field('Occupation'), '   ', {}), isNull);
    });

    test('an empty profile field goes to the profile; a filled one is left alone', () {
      final l = learn(field('Religion', tag: 'select'), 'Hindu', {});
      expect(l!.profileKey, 'religion');
      expect(learn(field('Religion', tag: 'select'), 'Sikh', {'religion': 'Hindu'}), isNull);
    });

    test('other questions become saved answers, unless already saved', () {
      final l = learn(field("Father's Occupation"), 'Farmer', {});
      expect(l!.profileKey, isNull);
      final saved = remember({}, [l], now);
      expect(learn(field("Father's Occupation"), 'Farmer', saved), isNull);
      expect(learn(field("Father's Occupation"), 'Teacher', saved), isNotNull);
    });
  });

  group('saved answers', () {
    test('round trip through the profile map, and fill text and choices', () {
      final p = remember({'fullName': 'Asha Verma'}, [
        Learned(field('Preferred exam city'), 'Patna'),
        Learned(field('Medium of exam', tag: 'select'), 'Hindi'),
        Learned(field('Religion', tag: 'select'), 'Hindu', profileKey: 'religion'),
      ], now);
      expect(p['religion'], 'Hindu');
      expect(p['fullName'], 'Asha Verma');
      expect(savedAnswers(p).keys, unorderedEquals(['preferred exam city', 'medium of exam']));

      final plan = planFill([
        field('Preferred Exam City'),
        field('Medium of Exam', tag: 'select', options: [('', 'Select'), ('E', 'English'), ('H', 'Hindi')]),
        field('Religion', tag: 'select', options: [('', '--'), ('1', 'Hindu'), ('2', 'Muslim')]),
      ], p);
      expect({for (final a in plan.actions) a.ref: a.text ?? '${a.option}'}, {
        'Preferred Exam City': 'Patna',
        'Medium of Exam': '2',
        'Religion': '1',
      });
    });

    test('a question answered differently per section is kept per section', () {
      final p = remember({}, [
        Learned(field('Name of School', context: 'Class 10 details'), 'DAV Patna'),
        Learned(field('Name of School', context: 'Class 12 details'), 'Science College'),
      ], now);
      final a = savedAnswers(p);
      expect(a.keys, unorderedEquals(['class 10 details | name of school', 'class 12 details | name of school']));
      expect(answerFor(field('Name of school', context: 'Class 12 Details'), a)!.value, 'Science College');
      expect(answerFor(field('Name of school', context: 'Other'), a), isNull);
    });

    test('too long for the box, or no matching option: left for the student', () {
      final p = remember({}, [
        Learned(field('Occupation'), 'Agricultural labourer'),
        Learned(field('Medium', tag: 'select'), 'Urdu'),
      ], now);
      final plan = planFill([
        field('Occupation', maxLength: 10),
        field('Medium', tag: 'select', options: [('', 'Select'), ('E', 'English')]),
      ], p);
      expect(plan.actions, isEmpty);
      expect(plan.unsure, ['Occupation', 'Medium']);
    });

    test('filled fields are not touched, and private ones never filled from answers', () {
      final p = {'${answerPrefix}password': SavedAnswer(question: 'password', label: 'Password', value: 'x', updated: now).encode()};
      expect(planFill([field('Password')], p).actions, isEmpty);
      final q = remember({}, [Learned(field('Occupation'), 'Farmer')], now);
      expect(planFill([field('Occupation', value: 'Teacher')], q).actions, isEmpty);
    });
  });

  group('new profile fields', () {
    test('religion and post-graduation', () {
      expect(matchProfileKey(field('Religion')), 'religion');
      expect(matchProfileKey(field('Religious minority')), isNull);
      expect(matchProfileKey(field('Post Graduation University')), 'pgUniversity');
      expect(matchProfileKey(field('Graduation University')), 'ugUniversity');
      expect(matchProfileKey(field('Year of passing', context: 'Post Graduate Details')), 'pgYear');
      expect(matchProfileKey(field('Percentage', context: "Master's degree")), 'pgPercent');
      expect(matchOption([('', 'Select'), ('1', 'HINDU'), ('2', 'MUSLIM')], 'Hindu'), 1);
      expect(matchOption([('', 'Select'), ('5', 'Others')], 'Other'), 1);
    });
  });

  group('uploads', () {
    const spec = ImageSpec(minKb: 10, maxKb: 50, widthPx: 200, heightPx: 230);
    final uploads = [
      for (final (slot, from) in [('photo', DocType.photo), ('signature', DocType.signature), ('left_thumb', DocType.leftThumb)])
        UploadSlot(slot: slot, label: slot, from: from, spec: spec),
    ];
    FormFieldInfo box(String label, {String accept = 'image/jpeg', String value = ''}) =>
        field(label, type: 'file', accept: accept, value: value);

    test('each box gets the one kit file it asks for', () {
      expect(matchUpload(box('Upload Photograph'), uploads)!.slot, 'photo');
      expect(matchUpload(box('Upload Signature'), uploads)!.slot, 'signature');
      expect(matchUpload(box('Left Thumb Impression'), uploads)!.slot, 'left_thumb');
      expect(matchUpload(box('फोटो अपलोड करें'), uploads)!.slot, 'photo');
      expect(matchUpload(box('हस्ताक्षर'), uploads)!.slot, 'signature');
    });

    test('a Hindi signature box gets the Hindi signature, never the English one', () {
      final withHindi = [...uploads, UploadSlot(slot: 'sig_hi', label: 'sig_hi', from: DocType.signatureHindi, spec: spec)];
      expect(matchUpload(box('Signature (Hindi)'), withHindi)!.slot, 'sig_hi');
      expect(matchUpload(box('हिंदी में हस्ताक्षर'), withHindi)!.slot, 'sig_hi');
      expect(matchUpload(box('Signature (English)'), withHindi)!.slot, 'signature');
      expect(matchUpload(box('Signature (Hindi)'), uploads), isNull);
    });

    test('unclear, already chosen, or not a JPEG box: nothing', () {
      expect(matchUpload(box('Photo and signature'), uploads), isNull);
      expect(matchUpload(box('Caste certificate'), uploads), isNull);
      expect(matchUpload(box('Upload Photo', value: 'me.jpg'), uploads), isNull);
      expect(matchUpload(box('Upload Photo', accept: 'application/pdf'), uploads), isNull);
      expect(matchUpload(box('Upload Photo', accept: ''), uploads)!.slot, 'photo');
      expect(matchUpload(field('Photo'), uploads), isNull); // not a file box
    });

    test('file boxes are never filled with text', () {
      expect(planFill([box('Name')], {'fullName': 'Asha'}).actions, isEmpty);
    });
  });

  test('page scripts are complete JavaScript expressions', () {
    for (final js in [collectScript('c1'), watchScript, applyScript('a1', const []), resultScript('c1'), undoScript,
        attachScript('e1', 'photo.jpg', 'AAAA')]) {
      expect(js.trim(), startsWith('(function'));
      expect(js, isNot(contains(r'$_')));
      expect('('.allMatches(js).length, ')'.allMatches(js).length);
      expect('{'.allMatches(js).length, '}'.allMatches(js).length);
    }
    expect(watchScript, contains('$watchChannel.postMessage'));
    expect(watchScript, contains('isTrusted'));
  });

  test('node can parse the scripts', () async {
    final node = await Process.run('which', ['node']);
    if (node.exitCode != 0) return; // node not installed: skipped
    final dir = await Directory.systemTemp.createTemp('ekjs');
    for (final (i, js) in [
      collectScript('c1'),
      watchScript,
      applyScript('a1', const [{'ref': 'e1', 'text': 'x'}]),
      resultScript('c1'),
      undoScript,
      attachScript('e1', 'p.jpg', 'AAAA'),
    ].indexed) {
      final f = File('${dir.path}/s$i.js')..writeAsStringSync('function check(){ return $js; }');
      final r = await Process.run('node', ['--check', f.path]);
      expect(r.exitCode, 0, reason: '${r.stderr}');
    }
    await dir.delete(recursive: true);
  });
}
