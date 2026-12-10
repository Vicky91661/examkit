import 'dart:convert';
import 'dart:io';

import 'package:examkit/core/imaging/image_pipeline.dart';
import 'package:examkit/features/exams/data/exam_spec.dart';
import 'package:examkit/features/profile/data/profile_repository.dart';
import 'package:examkit/features/profile/data/profile_schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Golden check from the design doc: every bundled preset must parse, map
/// only to real profile fields, and be reachable from sample originals.
void main() {
  final index = jsonDecode(File('assets/specs/index.json').readAsStringSync())
      as Map<String, dynamic>;
  final defaults = (index['defaultFields'] as List)
      .map((e) => FieldMap.fromJson(e as Map<String, dynamic>))
      .toList();
  final exams = [
    for (final f in (index['exams'] as List).cast<String>())
      ExamSpec.fromJson(
          jsonDecode(File('assets/specs/$f').readAsStringSync()) as Map<String, dynamic>,
          defaultFields: defaults),
  ];

  final photo = img.encodeJpg(
      img.Image(width: 900, height: 1200)..clear(img.ColorRgb8(180, 150, 130)),
      quality: 95);
  final paper = img.Image(width: 1200, height: 600)..clear(img.ColorRgb8(240, 240, 235));
  img.fillRect(paper, x1: 200, y1: 250, x2: 1000, y2: 330, color: img.ColorRgb8(10, 10, 60));
  final ink = img.encodeJpg(paper, quality: 95);

  test('all presets load with unique ids', () {
    expect(exams.length, (index['exams'] as List).length);
    expect(exams.map((e) => e.id).toSet().length, exams.length);
  });

  test('state exams name their state, and age domicile matches it', () {
    for (final e in exams.where((e) => e.group.startsWith('State'))) {
      expect(e.state, isNotNull, reason: e.id);
      final d = e.ageRule?.domicile;
      if (d != null) expect(d, e.state, reason: e.id);
    }
  });

  for (final e in exams) {
    group(e.id, () {
      test('field mappings point at profile fields', () {
        for (final f in e.fields) {
          expect(profileFieldByKey(f.profileKey), isNotNull, reason: f.profileKey);
        }
      });
      for (final u in e.uploads) {
        test('${u.slot} can be generated within spec', () {
          final src = u.spec.process.name == 'ink' ? ink : photo;
          final r = processImage(src, u.spec, stripName: 'Test Name', stripDate: '01/01/2026');
          expect(r.passed, isTrue, reason: r.checks.map((c) => c.detail).join('; '));
        });
      }
    });
  }

  test('portal transforms', () {
    expect(applyTransform('2004-03-09', 'date:dd/MM/yyyy'), '09/03/2004');
    expect(applyTransform('Asha Kumari', 'upper'), 'ASHA KUMARI');
    expect(applyTransform('x', null), 'x');
  });
}
