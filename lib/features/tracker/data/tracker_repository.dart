import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/security/crypto_box.dart';
import '../../../core/storage/app_files.dart';
import '../../../core/storage/data_changes.dart';
import 'application.dart';

/// Applications in one AES-256-GCM file (they hold application numbers
/// and password hints); attached files encrypted alongside.
class TrackerRepository {
  Future<Directory> _dir() => AppFiles.dir('tracker');

  Future<File> _index() async => File(p.join((await _dir()).path, 'applications.enc'));

  Future<List<Application>> load() async {
    final f = await _index();
    if (!f.existsSync()) return [];
    final plain = await CryptoBox.open(await f.readAsBytes(), await KeyManager.masterKey());
    return [
      for (final e in jsonDecode(utf8.decode(plain)) as List<dynamic>) Application.fromJson(e as Map<String, dynamic>),
    ];
  }

  Future<void> _write(List<Application> apps) async {
    final sealed = await CryptoBox.seal(
      utf8.encode(jsonEncode([for (final a in apps) a.toJson()])),
      await KeyManager.masterKey(),
    );
    await (await _index()).writeAsBytes(sealed, flush: true);
    await DataChanges.mark();
  }

  /// A new application; [seq] is one more than the highest in use.
  Application create(
    List<Application> current, {
    String? examId,
    required String examName,
    required int year,
    DateTime? now,
  }) {
    final seq = current.fold<int>(0, (m, a) => a.seq > m ? a.seq : m) + 1;
    return Application(
      id: const Uuid().v4(),
      seq: seq,
      examId: examId,
      examName: examName,
      year: year,
      createdOn: now ?? DateTime.now(),
    );
  }

  Future<List<Application>> save(List<Application> current, Application app) async {
    final i = current.indexWhere((a) => a.id == app.id);
    final next = [...current];
    if (i < 0) {
      next.add(app);
    } else {
      next[i] = app;
    }
    await _write(next);
    return next;
  }

  Future<List<Application>> delete(List<Application> current, Application app) async {
    for (final f in app.files) {
      final file = File(f.path);
      if (file.existsSync()) await file.delete();
    }
    final next = [
      for (final a in current)
        if (a.id != app.id) a,
    ];
    await _write(next);
    return next;
  }

  /// Encrypts [bytes] into the tracker folder and returns the file record.
  Future<TrackerFile> storeFile(FileKind kind, Uint8List bytes, String ext, {DateTime? addedOn}) async {
    final file = File(p.join((await _dir()).path, 'file_${DateTime.now().microsecondsSinceEpoch}.enc'));
    await file.writeAsBytes(await CryptoBox.seal(bytes, await KeyManager.masterKey()), flush: true);
    return TrackerFile(kind: kind, path: file.path, ext: ext, addedOn: addedOn ?? DateTime.now());
  }

  Future<Uint8List> readFile(TrackerFile f) async =>
      CryptoBox.open(await File(f.path).readAsBytes(), await KeyManager.masterKey());

  Future<void> deleteFile(TrackerFile f) async {
    final file = File(f.path);
    if (file.existsSync()) await file.delete();
  }

  /// Replaces everything (restore from backup).
  Future<void> replaceAll(List<Application> apps) => _write(apps);

  Future<void> deleteAll() async {
    final d = await _dir();
    if (d.existsSync()) await d.delete(recursive: true);
  }
}

final trackerRepositoryProvider = Provider((ref) => TrackerRepository());

class TrackerNotifier extends AsyncNotifier<List<Application>> {
  TrackerRepository get _repo => ref.read(trackerRepositoryProvider);

  @override
  Future<List<Application>> build() => _repo.load();

  /// Starts tracking an exam, or returns the existing application for the
  /// same catalog exam and year.
  Future<Application> start({String? examId, required String examName, required int year}) async {
    final current = await future;
    if (examId != null) {
      final existing = current.where((a) => a.examId == examId && a.year == year).firstOrNull;
      if (existing != null) return existing;
    }
    final app = _repo.create(current, examId: examId, examName: examName, year: year);
    state = AsyncData(await _repo.save(current, app));
    return app;
  }

  /// Saves the edited fields. The file list always comes from the stored
  /// copy, so an edit made from a stale screen can't drop an attachment;
  /// only [addFile] and [removeFile] change it.
  Future<void> save(Application app) => _put(app, keepFiles: true);

  Future<void> _put(Application app, {required bool keepFiles}) async {
    final current = await future;
    final stored = current.where((a) => a.id == app.id).firstOrNull;
    final next = keepFiles && stored != null ? app.copyWith(files: stored.files) : app;
    // Show the change at once; the encrypted write follows.
    state = AsyncData([for (final a in current) a.id == next.id ? next : a]);
    state = AsyncData(await _repo.save(current, next));
  }

  Future<void> addFile(Application app, FileKind kind, Uint8List bytes, String ext) async {
    final f = await _repo.storeFile(kind, bytes, ext);
    final stored = (await future).where((a) => a.id == app.id).firstOrNull ?? app;
    await _put(app.copyWith(files: [...stored.files, f]), keepFiles: false);
  }

  Future<void> removeFile(Application app, TrackerFile f) async {
    await _repo.deleteFile(f);
    final stored = (await future).where((a) => a.id == app.id).firstOrNull ?? app;
    await _put(
      app.copyWith(
        files: [
          for (final x in stored.files)
            if (x.path != f.path) x,
        ],
      ),
      keepFiles: false,
    );
  }

  Future<void> delete(Application app) async {
    state = AsyncData(await _repo.delete(await future, app));
  }
}

final trackerProvider = AsyncNotifierProvider<TrackerNotifier, List<Application>>(TrackerNotifier.new);
