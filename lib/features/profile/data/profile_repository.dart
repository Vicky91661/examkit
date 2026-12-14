import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../core/security/crypto_box.dart';
import '../../../core/storage/app_files.dart';
import '../../../core/storage/data_changes.dart';
import 'profile_schema.dart';

/// Master Profile values keyed by [ProfileField.key], stored as one
/// AES-256-GCM encrypted file. A plain `profile.json` from Milestone 1 is
/// encrypted on first load and then deleted.
class ProfileRepository {
  Future<Directory> _dir() => AppFiles.dir('profile');

  Future<Map<String, String>> load() async {
    final dir = await _dir();
    final enc = File(p.join(dir.path, 'profile.enc'));
    final legacy = File(p.join(dir.path, 'profile.json'));
    if (enc.existsSync()) {
      final plain = await CryptoBox.open(await enc.readAsBytes(), await KeyManager.masterKey());
      return _decode(utf8.decode(plain));
    }
    if (legacy.existsSync()) {
      final values = _decode(await legacy.readAsString());
      await save(values);
      await legacy.delete();
      return values;
    }
    return {};
  }

  Map<String, String> _decode(String json) =>
      (jsonDecode(json) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String));

  Future<void> save(Map<String, String> values) async {
    final dir = await _dir();
    final sealed = await CryptoBox.seal(utf8.encode(jsonEncode(values)), await KeyManager.masterKey());
    await File(p.join(dir.path, 'profile.enc')).writeAsBytes(sealed, flush: true);
    await DataChanges.mark();
  }

  Future<void> deleteAll() async {
    final d = await _dir();
    if (d.existsSync()) await d.delete(recursive: true);
  }
}

class ProfileNotifier extends AsyncNotifier<Map<String, String>> {
  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  @override
  Future<Map<String, String>> build() => _repo.load();

  Future<void> saveAll(Map<String, String> values) async {
    final cleaned = {
      for (final e in values.entries)
        if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
    };
    await _repo.save(cleaned);
    state = AsyncData(cleaned);
  }
}

final profileRepositoryProvider = Provider((ref) => ProfileRepository());

final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, Map<String, String>>(ProfileNotifier.new);

/// Share of Master Profile fields filled in, 0–1.
/// How many profile fields have a value.
int profileFilled(Map<String, String> values) =>
    allProfileFields.where((f) => values[f.key]?.isNotEmpty ?? false).length;

double profileCompleteness(Map<String, String> values) => profileFilled(values) / allProfileFields.length;

/// Applies a portal transform (`upper`, `date:dd/MM/yyyy`) to a stored value.
String applyTransform(String value, String? transform) {
  if (transform == null || value.isEmpty) return value;
  if (transform == 'upper') return value.toUpperCase();
  if (transform.startsWith('date:')) {
    final d = DateTime.tryParse(value);
    if (d == null) return value;
    return DateFormat(transform.substring(5), 'en_US').format(d); // forms need English, ASCII digits
  }
  return value;
}
