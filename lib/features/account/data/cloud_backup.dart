import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../feed/data/feed_repository.dart';
import '../../goals/data/goals.dart';
import '../../../core/security/crypto_box.dart';
import '../../../core/storage/data_changes.dart';
import '../../profile/data/profile_repository.dart';
import '../../settings/data/backup_service.dart';
import '../../tracker/data/tracker_repository.dart';
import '../../vault/data/vault_repository.dart';
import 'account_service.dart';

/// Where the encrypted backup lives. Only ciphertext is ever uploaded: the
/// `.examkit` file is sealed on the phone with the student's passphrase.
abstract class CloudStore {
  Future<void> put(String uid, Uint8List bytes);
  Future<Uint8List?> get(String uid);
  Future<DateTime?> updatedAt(String uid);
  Future<void> delete(String uid);
}

class FirebaseCloudStore implements CloudStore {
  Reference _ref(String uid) => FirebaseStorage.instance.ref('backups/$uid/latest.examkit');

  @override
  Future<void> put(String uid, Uint8List bytes) async {
    await _ref(uid).putData(bytes, SettableMetadata(contentType: 'application/octet-stream'));
  }

  @override
  Future<Uint8List?> get(String uid) async {
    try {
      return await _ref(uid).getData(60 * 1024 * 1024);
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') return null;
      rethrow;
    }
  }

  @override
  Future<DateTime?> updatedAt(String uid) async {
    try {
      return (await _ref(uid).getMetadata()).updated;
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') return null;
      rethrow;
    }
  }

  @override
  Future<void> delete(String uid) async {
    try {
      await _ref(uid).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }
}

final cloudStoreProvider = Provider<CloudStore>((ref) => FirebaseCloudStore());

enum CloudError { wrongPassphrase, notFound, network, needsRecentLogin, unknown }

class CloudException implements Exception {
  const CloudException(this.error);
  final CloudError error;
  @override
  String toString() => 'Cloud backup: ${error.name}';
}

class CloudBackupState {
  const CloudBackupState({this.enabled = false, this.lastBackupAt, this.busy = false});

  /// A passphrase is saved on this phone, so changes are backed up.
  final bool enabled;
  final DateTime? lastBackupAt;
  final bool busy;

  CloudBackupState copyWith({bool? enabled, DateTime? lastBackupAt, bool? busy}) => CloudBackupState(
        enabled: enabled ?? this.enabled,
        lastBackupAt: lastBackupAt ?? this.lastBackupAt,
        busy: busy ?? this.busy,
      );
}

/// Encrypted cloud backup for signed-in students.
///
/// The passphrase is kept in the phone's secure storage so backups can run
/// by themselves; it is only typed again when restoring on a new phone.
class CloudBackupController extends Notifier<CloudBackupState> {
  static const _passKey = 'cloud_passphrase';
  static const _atKey = 'cloudBackupAt';

  CloudStore get _store => ref.read(cloudStoreProvider);
  BackupService get _backup => ref.read(backupServiceProvider);
  String? get _uid => ref.read(currentUidProvider);

  @override
  CloudBackupState build() {
    ref.watch(currentUidProvider);
    _load();
    return const CloudBackupState();
  }

  Future<void> _load() async {
    final pass = await KeyManager.storage.read(key: _passKey);
    final at = (await SharedPreferences.getInstance()).getInt(_atKey);
    state = state.copyWith(
      enabled: _uid != null && pass != null,
      lastBackupAt: at == null ? null : DateTime.fromMillisecondsSinceEpoch(at),
    );
  }

  Future<void> _setBackedUp(DateTime at) async {
    await (await SharedPreferences.getInstance()).setInt(_atKey, at.millisecondsSinceEpoch);
    state = state.copyWith(lastBackupAt: at);
  }

  /// When the cloud copy was last written, or null if there is none.
  Future<DateTime?> remoteBackupAt() async {
    final uid = _uid;
    if (uid == null) return null;
    return _guard(() => _store.updatedAt(uid));
  }

  /// Saves [passphrase] and uploads the first backup.
  Future<void> enable(String passphrase) async {
    await KeyManager.storage.write(key: _passKey, value: passphrase);
    state = state.copyWith(enabled: true);
    await backupNow();
  }

  /// Uploads the profile and Vault. With [onlyIfChanged], skips when nothing
  /// changed since the last upload. Never uploads an empty phone, so a fresh
  /// install or "Delete all my data" cannot wipe the cloud copy.
  Future<bool> backupNow({bool onlyIfChanged = false}) async {
    final uid = _uid;
    final pass = await KeyManager.storage.read(key: _passKey);
    if (uid == null || pass == null || state.busy) return false;
    if (onlyIfChanged) {
      final changed = await DataChanges.last();
      final last = state.lastBackupAt;
      if (changed == null || (last != null && !changed.isAfter(last))) return false;
    }
    if (await _backup.isEmpty()) return false;
    state = state.copyWith(busy: true);
    try {
      final started = DateTime.now();
      final bytes = await _backup.encode(pass);
      await _guard(() => _store.put(uid, bytes));
      await _setBackedUp(started);
      return true;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// Replaces the data on this phone with the cloud copy.
  Future<void> restore(String passphrase) async {
    final uid = _uid;
    if (uid == null) throw const CloudException(CloudError.unknown);
    state = state.copyWith(busy: true);
    try {
      final bytes = await _guard(() => _store.get(uid));
      if (bytes == null) throw const CloudException(CloudError.notFound);
      final Map<String, dynamic> payload;
      try {
        payload = await _backup.read(bytes, passphrase);
      } on WrongPassphrase {
        throw const CloudException(CloudError.wrongPassphrase);
      }
      await _backup.restore(payload);
      await KeyManager.storage.write(key: _passKey, value: passphrase);
      await _setBackedUp(DateTime.now());
      state = state.copyWith(enabled: true);
      ref.invalidate(profileProvider);
      ref.invalidate(vaultProvider);
      ref.invalidate(trackerProvider);
      ref.invalidate(followProvider);
      ref.invalidate(goalsProvider);
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// Stops backing up from this phone; the cloud copy stays.
  Future<void> disable() async {
    await KeyManager.storage.delete(key: _passKey);
    state = state.copyWith(enabled: false);
  }

  Future<void> deleteCloudCopy() async {
    final uid = _uid;
    if (uid != null) await _guard(() => _store.delete(uid));
    await disable();
  }

  /// Signs out. Data stays on this phone; backups stop.
  Future<void> signOut() async {
    await disable();
    await ref.read(googleLoginProvider).signOut();
  }

  /// Deletes the cloud copy and the account itself.
  Future<void> deleteAccount() async {
    await deleteCloudCopy();
    try {
      await FirebaseAuth.instance.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') throw const CloudException(CloudError.needsRecentLogin);
      rethrow;
    }
  }

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (e) {
      throw CloudException(switch (e.code) {
        'object-not-found' => CloudError.notFound,
        'retry-limit-exceeded' || 'network-request-failed' || 'unavailable' => CloudError.network,
        _ => CloudError.unknown,
      });
    }
  }
}

final cloudBackupProvider =
    NotifierProvider<CloudBackupController, CloudBackupState>(CloudBackupController.new);
