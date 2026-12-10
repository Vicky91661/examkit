import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/security/crypto_box.dart';
import '../../../core/storage/app_files.dart';
import '../../feed/data/feed_repository.dart';
import '../../goals/data/goals.dart';
import '../../profile/data/profile_repository.dart';
import '../../tracker/data/application.dart';
import '../../tracker/data/tracker_repository.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';

class WrongPassphrase implements Exception {
  @override
  String toString() => 'Wrong passphrase, or the file was changed.';
}

class NotABackup implements Exception {
  @override
  String toString() => 'This is not an ExamKit backup file.';
}

/// `.examkit` backup file:
/// "EXAMKIT1" (8) | PBKDF2 iterations, uint32 BE (4) | salt (16) |
/// AES-256-GCM sealed gzip(JSON).
class BackupCodec {
  static const _magic = 'EXAMKIT1';

  static Future<Uint8List> encode(Map<String, dynamic> payload, String passphrase, {int iterations = 210000}) async {
    final salt = CryptoBox.randomBytes(16);
    final key = await CryptoBox.keyFromPassphrase(passphrase, salt, iterations: iterations);
    final sealed = await CryptoBox.seal(gzip.encode(utf8.encode(jsonEncode(payload))), key);
    final header = ByteData(4)..setUint32(0, iterations);
    return (BytesBuilder(copy: false)
          ..add(ascii.encode(_magic))
          ..add(header.buffer.asUint8List())
          ..add(salt)
          ..add(sealed))
        .toBytes();
  }

  static Future<Map<String, dynamic>> decode(Uint8List bytes, String passphrase) async {
    if (bytes.length < 28 + 28 || ascii.decode(bytes.sublist(0, 8), allowInvalid: true) != _magic) {
      throw NotABackup();
    }
    final iterations = ByteData.sublistView(bytes, 8, 12).getUint32(0);
    final salt = bytes.sublist(12, 28);
    final key = await CryptoBox.keyFromPassphrase(passphrase, salt, iterations: iterations);
    try {
      final plain = await CryptoBox.open(bytes.sublist(28), key);
      return jsonDecode(utf8.decode(gzip.decode(plain))) as Map<String, dynamic>;
    } on SecretBoxAuthenticationError {
      throw WrongPassphrase();
    }
  }
}

class BackupService {
  BackupService(this._profile, this._vault, this._tracker);
  final ProfileRepository _profile;
  final VaultRepository _vault;
  final TrackerRepository _tracker;

  /// Writes the backup into the exports folder and returns it.
  Future<File> export(String passphrase) async {
    final bytes = await encode(passphrase);
    final name = 'ExamKit_backup_${DateFormat('yyyyMMdd_HHmm', 'en_US').format(DateTime.now())}.examkit';
    return AppFiles.saveExport('backup', name, bytes);
  }

  /// True when there is nothing to back up (no profile, Vault documents or
  /// applications).
  Future<bool> isEmpty() async =>
      (await _profile.load()).isEmpty && (await _vault.load()).isEmpty && (await _tracker.load()).isEmpty;

  /// Encrypted backup of the profile, Vault and tracker (`.examkit` format).
  Future<Uint8List> encode(String passphrase) async {
    final docs = await _vault.load();
    final apps = await _tracker.load();
    final followed = await loadFollowed();
    final goals = await loadGoals();
    final payload = {
      'format': 1,
      'createdAt': DateTime.now().toIso8601String(),
      'profile': await _profile.load(),
      'vault': [
        for (final d in docs.all)
          {
            'type': d.type.name,
            'addedOn': d.addedOn.toIso8601String(),
            'ext': d.ext,
            if (d.issuedOn != null) 'issuedOn': d.issuedOn!.toIso8601String(),
            if (d.validUntil != null) 'validUntil': d.validUntil!.toIso8601String(),
            'data': base64Encode(await _vault.read(d)),
          },
      ],
      // Files are embedded; their paths only mean something on this phone.
      'applications': [
        for (final a in apps)
          {
            ...a.toJson(),
            'files': [
              for (final f in a.files)
                {...f.toJson()..remove('path'), 'data': base64Encode(await _tracker.readFile(f))},
            ],
          },
      ],
      'followedExams': followed.toList()..sort(),
      if (goals != null) 'goals': [for (final g in goals) g.id]..sort(),
    };
    return BackupCodec.encode(payload, passphrase);
  }

  /// Decrypts and checks a backup; nothing on the phone changes yet.
  Future<Map<String, dynamic>> read(Uint8List bytes, String passphrase) => BackupCodec.decode(bytes, passphrase);

  /// Replaces the profile, Vault, followed exams and tracker on this
  /// phone with the backup's. Older backups leave what they don't contain alone.
  Future<void> restore(Map<String, dynamic> payload) async {
    final profile = (payload['profile'] as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String));
    await _profile.save(profile);
    await _vault.deleteAll();
    VaultFiles docs = {};
    for (final e in (payload['vault'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      docs = await _vault.add(
        docs,
        DocType.values.byName(e['type'] as String),
        base64Decode(e['data'] as String),
        e['ext'] as String? ?? '.jpg',
        addedOn: DateTime.parse(e['addedOn'] as String),
        issuedOn: e['issuedOn'] == null ? null : DateTime.parse(e['issuedOn'] as String),
        validUntil: e['validUntil'] == null ? null : DateTime.parse(e['validUntil'] as String),
      );
    }
    if (payload['followedExams'] case final List<dynamic> followed) await saveFollowed({...followed.cast<String>()});
    if (payload['goals'] case final List<dynamic> goals) {
      await saveGoals({for (final id in goals.cast<String>()) ?Goal.byId(id)});
    }
    final saved = payload['applications'] as List<dynamic>?;
    if (saved == null) return;
    await _tracker.deleteAll();
    final apps = <Application>[];
    for (final raw in saved.cast<Map<String, dynamic>>()) {
      final files = <TrackerFile>[];
      for (final f in (raw['files'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>()) {
        files.add(
          await _tracker.storeFile(
            FileKind.values.asNameMap()[f['kind']] ?? FileKind.other,
            base64Decode(f['data'] as String),
            f['ext'] as String? ?? '.pdf',
            addedOn: DateTime.parse(f['addedOn'] as String),
          ),
        );
      }
      apps.add(Application.fromJson({...raw, 'files': const []}).copyWith(files: files));
    }
    await _tracker.replaceAll(apps);
  }
}

final backupServiceProvider = Provider(
  (ref) => BackupService(
    ref.read(profileRepositoryProvider),
    ref.read(vaultRepositoryProvider),
    ref.read(trackerRepositoryProvider),
  ),
);
