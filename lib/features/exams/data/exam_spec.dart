import '../../../core/imaging/image_spec.dart';
import '../../eligibility/age_rules.dart';
import '../../vault/data/vault_doc.dart';

/// One file the exam portal asks the candidate to upload.
class UploadSlot {
  const UploadSlot({
    required this.slot,
    required this.label,
    required this.from,
    required this.spec,
    this.note,
  });

  final String slot;
  final String label;

  /// Which master document in the Vault the file is generated from.
  final DocType from;
  final ImageSpec spec;
  final String? note;

  factory UploadSlot.fromJson(Map<String, dynamic> j) => UploadSlot(
        slot: j['slot'] as String,
        label: j['label'] as String,
        from: DocType.values.byName(j['from'] as String),
        spec: ImageSpec.fromJson(j),
        note: j['note'] as String?,
      );
}

/// Maps a portal form field to a Master Profile key.
class FieldMap {
  const FieldMap(this.portalLabel, this.profileKey, {this.transform});
  final String portalLabel;
  final String profileKey;

  /// `upper`, or `date:<pattern>` such as `date:dd/MM/yyyy`.
  final String? transform;

  factory FieldMap.fromJson(Map<String, dynamic> j) => FieldMap(
        j['portalLabel'] as String,
        j['profileKey'] as String,
        transform: j['transform'] as String?,
      );
}

class ExamSpec {
  const ExamSpec({
    required this.id,
    required this.name,
    required this.body,
    required this.group,
    required this.specVersion,
    required this.lastVerified,
    required this.verified,
    required this.uploads,
    required this.fields,
    this.sourceUrl,
    this.notes = const [],
    this.ageRule,
    this.state,
  });

  final String id;
  final String name;

  /// Conducting body, e.g. NTA, UPSC, IBPS.
  final String body;

  /// Catalog group, e.g. "Engineering & Medical", "Banking".
  final String group;
  final int specVersion;
  final String lastVerified;

  /// False until someone has checked the values against the current
  /// official notification. The UI warns while this is false.
  final bool verified;
  final String? sourceUrl;
  final List<String> notes;
  final List<UploadSlot> uploads;
  final List<FieldMap> fields;

  /// Age limits for the coming cycle, if the preset has them.
  final AgeRule? ageRule;

  /// State for state-level exams (state PSC, state police); null for all-India.
  final String? state;

  factory ExamSpec.fromJson(Map<String, dynamic> j,
      {List<FieldMap> defaultFields = const []}) {
    final fields = (j['fields'] as List<dynamic>?)
            ?.map((e) => FieldMap.fromJson(e as Map<String, dynamic>))
            .toList() ??
        defaultFields;
    return ExamSpec(
      id: j['id'] as String,
      name: j['name'] as String,
      body: j['body'] as String,
      group: j['group'] as String,
      specVersion: (j['specVersion'] as num).toInt(),
      lastVerified: j['lastVerified'] as String,
      verified: j['verified'] as bool? ?? false,
      sourceUrl: j['sourceUrl'] as String?,
      notes: (j['notes'] as List<dynamic>? ?? []).cast<String>(),
      uploads: (j['uploads'] as List<dynamic>)
          .map((e) => UploadSlot.fromJson(e as Map<String, dynamic>))
          .toList(),
      fields: fields,
      state: j['state'] as String?,
      ageRule: j['age'] == null ? null : AgeRule.fromJson(j['age'] as Map<String, dynamic>),
    );
  }
}
