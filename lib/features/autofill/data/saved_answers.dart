/// Answers the student typed on portals for questions the Master Profile
/// doesn't cover ("Religion", "Father's occupation", "Preferred exam
/// city"…). They are kept in the encrypted profile map under
/// `ans:<question>`, so backup, cloud backup and "Delete all data" include
/// them, and fill the same question on other official forms.
library;

import 'dart:convert';

import 'form_fill.dart';

const answerPrefix = 'ans:';

class SavedAnswer {
  const SavedAnswer({required this.question, required this.label, required this.value, required this.updated});

  /// Normalised question, optionally `section | question` when the same
  /// question has different answers in different sections.
  final String question;

  /// The question as the portal wrote it, for display.
  final String label;

  /// Text typed, or the text of the option chosen.
  final String value;
  final DateTime updated;

  String get storageKey => '$answerPrefix$question';

  String encode() => jsonEncode({'l': label, 'v': value, 'u': updated.toIso8601String()});

  static SavedAnswer? decode(String question, String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return SavedAnswer(
        question: question,
        label: j['l'] as String? ?? question,
        value: j['v'] as String,
        updated: DateTime.tryParse(j['u'] as String? ?? '') ?? DateTime(2026),
      );
    } catch (_) {
      return null;
    }
  }

  SavedAnswer withValue(String v, DateTime now) =>
      SavedAnswer(question: question, label: label, value: v, updated: now);
}

/// The saved answers in a profile map, by question.
Map<String, SavedAnswer> savedAnswers(Map<String, String> profile) {
  final out = <String, SavedAnswer>{};
  for (final e in profile.entries) {
    if (!e.key.startsWith(answerPrefix)) continue;
    final a = SavedAnswer.decode(e.key.substring(answerPrefix.length), e.value);
    if (a != null) out[a.question] = a;
  }
  return out;
}

/// The question a field asks: its label, else its name/id.
String? questionOf(FormFieldInfo f) {
  final l = normalize(f.label);
  if (l.length >= 2) return l;
  final n = normalize(f.name);
  return n.length >= 2 ? n : null;
}

String _inSection(FormFieldInfo f, String q) => '${normalize(f.context)} | $q';

/// The saved answer for [f]: the one for its section first, then the
/// plain question.
SavedAnswer? answerFor(FormFieldInfo f, Map<String, SavedAnswer> saved) {
  final q = questionOf(f);
  if (q == null) return null;
  if (f.context.isNotEmpty) {
    if (saved[_inSection(f, q)] case final a?) return a;
  }
  return saved[q];
}

/// Something the student filled in by hand that ExamKit can remember.
class Learned {
  const Learned(this.field, this.value, {this.profileKey});
  final FormFieldInfo field;
  final String value;

  /// Set when the profile has this field but it was empty: the value goes
  /// into the profile instead of the saved answers.
  final String? profileKey;

  String get label => field.label.isNotEmpty ? field.label : field.name;
}

final _idLike = [
  RegExp(r'^\d{12}$'), // Aadhaar
  RegExp(r'^\d{4} \d{4} \d{4}$'),
  RegExp(r'^[A-Za-z]{5}\d{4}[A-Za-z]$'), // PAN
  RegExp(r'^\d{13,19}$'), // card or account numbers
];

/// Whether a value typed into [f] is worth offering to remember, and
/// where it would go. Null for secrets and ID numbers, empty or very long
/// values, values the profile already holds, and answers already saved.
Learned? learn(FormFieldInfo f, String value, Map<String, String> profile) {
  final v = value.trim();
  if (v.isEmpty || v.length > 300 || f.isFile || isPrivateField(f)) return null;
  if (_idLike.any((r) => r.hasMatch(v))) return null;
  if (questionOf(f) == null) return null;
  final key = matchProfileKey(f);
  if (key != null) {
    // A different value for a field the profile has is portal-specific
    // (e.g. a shortened address): leave the profile alone.
    return profileValue(profile, key).isEmpty ? Learned(f, v, profileKey: key) : null;
  }
  final existing = answerFor(f, savedAnswers(profile));
  if (existing != null && existing.value == v) return null;
  return Learned(f, v);
}

/// The profile map with [items] stored. A question answered differently in
/// different sections of the page (two "Board" boxes) is saved per section.
Map<String, String> remember(Map<String, String> profile, List<Learned> items, DateTime now) {
  final out = {...profile};
  final byQuestion = <String, List<Learned>>{};
  for (final i in items) {
    if (i.profileKey != null) {
      out[i.profileKey!] = i.value;
    } else {
      byQuestion.putIfAbsent(questionOf(i.field)!, () => []).add(i);
    }
  }
  for (final MapEntry(key: q, value: list) in byQuestion.entries) {
    final split = list.map((i) => i.value).toSet().length > 1;
    for (final i in list) {
      final question = split && i.field.context.isNotEmpty ? _inSection(i.field, q) : q;
      out['$answerPrefix$question'] =
          SavedAnswer(question: question, label: i.label, value: i.value, updated: now).encode();
    }
  }
  return out;
}
