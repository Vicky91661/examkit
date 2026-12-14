import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/security/crypto_box.dart';
import '../../../core/storage/app_files.dart';
import '../../../core/storage/data_changes.dart';
import 'vault_doc.dart';

/// Vault contents: the files saved for each [DocType], oldest first. Exam
/// upload sources hold at most one file; certificate slots can hold several
/// (front and back, semester marksheets, last year's and this year's EWS).
typedef VaultFiles = Map<DocType, List<VaultDoc>>;

extension VaultFilesX on VaultFiles {
  /// The file exam uploads are made from (the only one for upload sources).
  VaultDoc? primary(DocType t) => this[t]?.firstOrNull;

  bool has(DocType t) => this[t]?.isNotEmpty ?? false;

  Iterable<VaultDoc> get all => values.expand((l) => l);

  /// Last valid day of the slot: the latest expiry among its files, so
  /// keeping last year's copy next to a new one is fine. Null when no file
  /// has a known expiry.
  DateTime? expiresOn(DocType t) {
    DateTime? best;
    for (final d in this[t] ?? const <VaultDoc>[]) {
      final e = d.expiresOn;
      if (e != null && (best == null || e.isAfter(best))) best = e;
    }
    return best;
  }

  /// The slot's newest certificate has lapsed.
  bool isOutdated(DocType t, DateTime now) {
    final e = expiresOn(t);
    return e != null && DateTime(now.year, now.month, now.day).isAfter(e);
  }

  /// The slot's newest certificate lapses within [reminderWindow].
  bool expiresSoon(DocType t, DateTime now) {
    final e = expiresOn(t);
    if (e == null || isOutdated(t, now)) return false;
    return !e.isAfter(DateTime(now.year, now.month, now.day).add(reminderWindow));
  }
}

/// Keeps full-resolution originals, AES-256-GCM encrypted with the device
/// master key. Plain files left by Milestone 1 are encrypted on first load.
class VaultRepository {
  Future<Directory> _dir() => AppFiles.dir('vault');

  Future<File> _index() async => File(p.join((await _dir()).path, 'vault.json'));

  Future<VaultFiles> load() async {
    final f = await _index();
    if (!f.existsSync()) return {};
    final list = jsonDecode(await f.readAsString()) as List<dynamic>;
    final docs = <DocType, List<VaultDoc>>{};
    var migrated = false;
    for (final e in list) {
      var d = VaultDoc.fromJson(e as Map<String, dynamic>);
      if (!File(d.path).existsSync()) continue;
      if (!d.path.endsWith('.enc')) {
        d = await _encryptLegacy(d);
        migrated = true;
      }
      // Older versions kept one file per type; a stray extra for an upload
      // source is ignored rather than shown.
      if (d.type.imageOnly && docs.has(d.type)) continue;
      (docs[d.type] ??= []).add(d);
    }
    if (migrated) await _write(docs);
    return docs;
  }

  Future<VaultDoc> _encryptLegacy(VaultDoc d) async {
    final plain = File(d.path);
    final ext = p.extension(d.path);
    final sealed = await CryptoBox.seal(await plain.readAsBytes(), await KeyManager.masterKey());
    final enc = File('${p.withoutExtension(d.path)}.enc');
    await enc.writeAsBytes(sealed, flush: true);
    await plain.delete();
    return VaultDoc(type: d.type, path: enc.path, addedOn: d.addedOn, ext: ext, issuedOn: d.issuedOn, validUntil: d.validUntil);
  }

  Future<void> _write(VaultFiles docs) async {
    final f = await _index();
    await f.writeAsString(jsonEncode(docs.all.map((d) => d.toJson()).toList()));
  }

  /// Decrypted original bytes.
  Future<Uint8List> read(VaultDoc d) async =>
      CryptoBox.open(await File(d.path).readAsBytes(), await KeyManager.masterKey());

  /// Saves a file for [type]. An upload source's old file is replaced; a
  /// certificate slot gets one more file.
  Future<VaultFiles> add(VaultFiles current, DocType type, Uint8List bytes, String ext,
      {DateTime? addedOn, DateTime? issuedOn, DateTime? validUntil}) async {
    final dir = await _dir();
    final now = addedOn ?? DateTime.now();
    final file = File(p.join(dir.path, '${type.name}_${DateTime.now().microsecondsSinceEpoch}.enc'));
    await file.writeAsBytes(await CryptoBox.seal(bytes, await KeyManager.masterKey()), flush: true);
    final doc = VaultDoc(type: type, path: file.path, addedOn: now, ext: ext, issuedOn: issuedOn, validUntil: validUntil);
    final List<VaultDoc> files;
    if (type.imageOnly) {
      for (final old in current[type] ?? const <VaultDoc>[]) {
        await _deleteFile(old);
      }
      files = [doc];
    } else {
      files = [...?current[type], doc];
    }
    final next = {...current, type: files};
    await _write(next);
    await DataChanges.mark();
    return next;
  }

  Future<VaultFiles> setIssuedOn(VaultFiles current, VaultDoc doc, DateTime? date) =>
      _update(current, doc, (d) => d.withIssuedOn(date));

  Future<VaultFiles> setValidUntil(VaultFiles current, VaultDoc doc, DateTime? date) =>
      _update(current, doc, (d) => d.withValidUntil(date));

  Future<VaultFiles> _update(VaultFiles current, VaultDoc doc, VaultDoc Function(VaultDoc) change) async {
    final files = current[doc.type];
    if (files == null) return current;
    final next = {
      ...current,
      doc.type: [for (final d in files) d.path == doc.path ? change(d) : d],
    };
    await _write(next);
    await DataChanges.mark();
    return next;
  }

  /// Moves the file at [from] to position [to] (both 0-based, [to] counted
  /// after removal) within its slot.
  Future<VaultFiles> reorder(VaultFiles current, DocType type, int from, int to) async {
    final next = reordered(current, type, from, to);
    if (identical(next, current)) return current;
    await _write(next);
    await DataChanges.mark();
    return next;
  }

  Future<VaultFiles> remove(VaultFiles current, VaultDoc doc) async {
    await _deleteFile(doc);
    final rest = [...?current[doc.type]]..removeWhere((d) => d.path == doc.path);
    final next = {...current};
    if (rest.isEmpty) {
      next.remove(doc.type);
    } else {
      next[doc.type] = rest;
    }
    await _write(next);
    await DataChanges.mark();
    return next;
  }

  Future<void> _deleteFile(VaultDoc d) async {
    final f = File(d.path);
    if (f.existsSync()) await f.delete();
  }

  /// Writes a decrypted copy to a private temp folder so it can be viewed or
  /// shared. Earlier copies are removed first; [clearTemp] runs at start-up.
  Future<File> exportTemp(VaultDoc d, {String? name}) async =>
      writeTemp(name ?? '${d.type.name}${d.ext}', await read(d));

  Future<File> writeTemp(String name, Uint8List bytes) async {
    await clearTemp();
    final dir = await AppFiles.dir(_tmp);
    final f = File(p.join(dir.path, name));
    await f.writeAsBytes(bytes, flush: true);
    return f;
  }

  static const _tmp = 'vault_tmp';

  /// Whether [path] is a Vault document opened for viewing or sharing.
  static bool isTempFile(String path) => p.basename(p.dirname(path)) == _tmp;

  static Future<void> clearTemp() async {
    final d = await AppFiles.dir(_tmp);
    await for (final e in d.list()) {
      await e.delete(recursive: true);
    }
  }

  Future<void> deleteAll() async {
    final d = await _dir();
    if (d.existsSync()) await d.delete(recursive: true);
  }
}

/// [current] with one file in [type]'s slot moved; [current] itself when
/// the move is out of range or does nothing.
VaultFiles reordered(VaultFiles current, DocType type, int from, int to) {
  final files = [...?current[type]];
  if (from < 0 || from >= files.length || to < 0 || to >= files.length || from == to) return current;
  files.insert(to, files.removeAt(from));
  return {...current, type: files};
}

final vaultRepositoryProvider = Provider((ref) => VaultRepository());

class VaultNotifier extends AsyncNotifier<VaultFiles> {
  VaultRepository get _repo => ref.read(vaultRepositoryProvider);

  @override
  Future<VaultFiles> build() => _repo.load();

  Future<void> add(DocType type, Uint8List bytes, String ext) async {
    state = AsyncData(await _repo.add(state.value ?? {}, type, bytes, ext));
  }

  Future<void> setIssuedOn(VaultDoc doc, DateTime? date) async {
    state = AsyncData(await _repo.setIssuedOn(state.value ?? {}, doc, date));
  }

  Future<void> setValidUntil(VaultDoc doc, DateTime? date) async {
    state = AsyncData(await _repo.setValidUntil(state.value ?? {}, doc, date));
  }

  /// Updates the screen first so the dragged row doesn't jump back while the
  /// index is written.
  Future<void> reorder(DocType type, int from, int to) async {
    final current = state.value ?? {};
    state = AsyncData(reordered(current, type, from, to));
    state = AsyncData(await _repo.reorder(current, type, from, to));
  }

  Future<void> remove(VaultDoc doc) async {
    state = AsyncData(await _repo.remove(state.value ?? {}, doc));
  }
}

final vaultProvider = AsyncNotifierProvider<VaultNotifier, VaultFiles>(VaultNotifier.new);

/// Decrypted bytes of an upload source's file, for previews and processing.
final vaultBytesProvider = FutureProvider.family<Uint8List?, DocType>((ref, type) async {
  final docs = await ref.watch(vaultProvider.future);
  final d = docs.primary(type);
  if (d == null) return null;
  return ref.read(vaultRepositoryProvider).read(d);
});

/// Decrypted bytes of one Vault file (by its stored path), for thumbnails.
final vaultFileBytesProvider = FutureProvider.family<Uint8List, String>((ref, path) async {
  final docs = await ref.watch(vaultProvider.future);
  final d = docs.all.firstWhere((d) => d.path == path);
  return ref.read(vaultRepositoryProvider).read(d);
});
