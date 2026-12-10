import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/app_files.dart';
import 'exam_spec.dart';

/// Base URL of the published preset folder (same layout as assets/specs:
/// index.json + one file per exam). Set at build time:
/// `flutter run --dart-define=SPEC_BASE_URL=https://cdn.example.com/specs`
const specBaseUrl = String.fromEnvironment('SPEC_BASE_URL');

/// Loads exam presets: the newest of (downloaded copy, bundled assets).
/// Downloads are fully parsed before they replace the cached copy, so a bad
/// upload on the server can never break the app.
class ExamRepository {
  ExamRepository(this._bundle, {http.Client? client}) : _client = client ?? http.Client();
  final AssetBundle _bundle;
  final http.Client _client;
  List<ExamSpec>? _cache;

  Future<Directory> _remoteDir() => AppFiles.dir('specs_remote');

  Future<List<ExamSpec>> all() async {
    if (_cache != null) return _cache!;
    final bundledIndex = await _bundle.loadString('assets/specs/index.json');
    final dir = await _remoteDir();
    final remoteIndex = File(p.join(dir.path, 'index.json'));
    if (remoteIndex.existsSync()) {
      try {
        final r = await remoteIndex.readAsString();
        if (_version(r) > _version(bundledIndex)) {
          return _cache = await parseSpecs(r, (f) => File(p.join(dir.path, f)).readAsString());
        }
      } catch (_) {
        // Fall back to bundled presets.
      }
    }
    return _cache = await parseSpecs(bundledIndex, (f) => _bundle.loadString('assets/specs/$f'));
  }

  static int _version(String indexJson) =>
      ((jsonDecode(indexJson) as Map<String, dynamic>)['version'] as num).toInt();

  /// Parses an index and every exam file it lists. Throws on any bad file.
  static Future<List<ExamSpec>> parseSpecs(
      String indexJson, Future<String> Function(String file) load) async {
    final index = jsonDecode(indexJson) as Map<String, dynamic>;
    final defaults = (index['defaultFields'] as List<dynamic>)
        .map((e) => FieldMap.fromJson(e as Map<String, dynamic>))
        .toList();
    return [
      for (final file in (index['exams'] as List<dynamic>).cast<String>())
        ExamSpec.fromJson(jsonDecode(await load(file)) as Map<String, dynamic>,
            defaultFields: defaults),
    ];
  }

  /// Downloads newer presets if the server has them.
  Future<SpecUpdate> refreshFromRemote() async {
    if (specBaseUrl.isEmpty) return const SpecUpdate(SpecUpdateStatus.notConfigured);
    try {
      final idxRes = await _client.get(Uri.parse('$specBaseUrl/index.json'));
      if (idxRes.statusCode != 200) return const SpecUpdate(SpecUpdateStatus.unreachable);
      final idx = utf8.decode(idxRes.bodyBytes);
      final current = await all();
      final bundledV = _version(await _bundle.loadString('assets/specs/index.json'));
      final dir = await _remoteDir();
      final cachedIdx = File(p.join(dir.path, 'index.json'));
      final haveV = cachedIdx.existsSync()
          ? _version(await cachedIdx.readAsString())
          : bundledV;
      if (_version(idx) <= haveV) return SpecUpdate(SpecUpdateStatus.upToDate, current.length);

      final files = <String, String>{};
      final parsed = await parseSpecs(idx, (f) async {
        final r = await _client.get(Uri.parse('$specBaseUrl/$f'));
        if (r.statusCode != 200) throw HttpException('$f: ${r.statusCode}');
        return files[f] = utf8.decode(r.bodyBytes);
      });

      // Everything parsed: replace the cached copy.
      if (dir.existsSync()) await dir.delete(recursive: true);
      final fresh = await _remoteDir();
      for (final e in files.entries) {
        await File(p.join(fresh.path, e.key)).writeAsString(e.value);
      }
      await File(p.join(fresh.path, 'index.json')).writeAsString(idx);
      _cache = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('specsCheckedAt', DateTime.now().millisecondsSinceEpoch);
      return SpecUpdate(SpecUpdateStatus.updated, parsed.length);
    } catch (e) {
      return const SpecUpdate(SpecUpdateStatus.failed);
    }
  }

  /// Quiet check at most once a day.
  Future<void> refreshIfDue() async {
    if (specBaseUrl.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final at = prefs.getInt('specsCheckedAt') ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - at < const Duration(days: 1).inMilliseconds) {
      return;
    }
    await prefs.setInt('specsCheckedAt', DateTime.now().millisecondsSinceEpoch);
    await refreshFromRemote();
  }
}

enum SpecUpdateStatus { notConfigured, unreachable, upToDate, updated, failed }

class SpecUpdate {
  const SpecUpdate(this.status, [this.count = 0]);
  final SpecUpdateStatus status;
  final int count;
}

final examRepositoryProvider =
    Provider<ExamRepository>((ref) => ExamRepository(rootBundle));

final examListProvider = FutureProvider<List<ExamSpec>>(
    (ref) => ref.watch(examRepositoryProvider).all());

final examByIdProvider = FutureProvider.family<ExamSpec?, String>((ref, id) async {
  final list = await ref.watch(examListProvider.future);
  for (final e in list) {
    if (e.id == id) return e;
  }
  return null;
});
