import 'dart:typed_data';

import 'package:examkit/core/storage/data_changes.dart';
import 'package:examkit/features/account/data/account_service.dart';
import 'package:examkit/features/account/data/cloud_backup.dart';
import 'package:examkit/features/profile/data/profile_repository.dart';
import 'package:examkit/features/settings/data/backup_service.dart';
import 'package:examkit/features/tracker/data/tracker_repository.dart';
import 'package:examkit/features/vault/data/vault_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore implements CloudStore {
  final files = <String, Uint8List>{};
  final times = <String, DateTime>{};
  int puts = 0;

  @override
  Future<void> put(String uid, Uint8List bytes) async {
    puts++;
    files[uid] = bytes;
    times[uid] = DateTime.now();
  }

  @override
  Future<Uint8List?> get(String uid) async => files[uid];
  @override
  Future<DateTime?> updatedAt(String uid) async => times[uid];
  @override
  Future<void> delete(String uid) async {
    files.remove(uid);
    times.remove(uid);
  }
}

/// Real encryption (BackupCodec), in-memory "phone" data.
class _FakeBackup extends BackupService {
  _FakeBackup() : super(ProfileRepository(), VaultRepository(), TrackerRepository());
  Map<String, dynamic> data = {'profile': <String, String>{}, 'vault': <dynamic>[]};
  Map<String, dynamic>? restored;

  @override
  Future<bool> isEmpty() async =>
      (data['profile'] as Map).isEmpty && (data['vault'] as List).isEmpty;
  @override
  Future<Uint8List> encode(String passphrase) =>
      BackupCodec.encode(data, passphrase, iterations: 1000);
  @override
  Future<void> restore(Map<String, dynamic> payload) async => restored = payload;
}

void main() {
  late _MemoryStore store;
  late _FakeBackup backup;
  late ProviderContainer c;

  ProviderContainer make({String? uid = 'u1'}) => ProviderContainer(overrides: [
        currentUidProvider.overrideWithValue(uid),
        cloudStoreProvider.overrideWithValue(store),
        backupServiceProvider.overrideWithValue(backup),
      ]);

  Future<CloudBackupController> ready() async {
    final n = c.read(cloudBackupProvider.notifier);
    await Future<void>.delayed(Duration.zero); // let the saved state load
    return n;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    store = _MemoryStore();
    backup = _FakeBackup();
    c = make();
  });
  tearDown(() => c.dispose());

  test('turning on uploads an encrypted copy the passphrase can open', () async {
    backup.data = {'profile': {'fullName': 'Asha'}, 'vault': <dynamic>[]};
    await (await ready()).enable('correct horse');
    expect(store.puts, 1);
    expect(c.read(cloudBackupProvider).enabled, isTrue);
    expect(c.read(cloudBackupProvider).lastBackupAt, isNotNull);
    final opened = await BackupCodec.decode(store.files['u1']!, 'correct horse');
    expect(opened['profile'], {'fullName': 'Asha'});
    expect(String.fromCharCodes(store.files['u1']!), isNot(contains('Asha')));
  });

  test('an empty phone never overwrites the cloud copy', () async {
    await (await ready()).enable('correct horse');
    expect(store.puts, 0);
  });

  test('automatic backup only runs after a change', () async {
    backup.data = {'profile': {'fullName': 'Asha'}, 'vault': <dynamic>[]};
    final n = await ready();
    await n.enable('correct horse');
    expect(await n.backupNow(onlyIfChanged: true), isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await DataChanges.mark();
    expect(await n.backupNow(onlyIfChanged: true), isTrue);
    expect(store.puts, 2);
  });

  test('nothing is uploaded when signed out', () async {
    c.dispose();
    c = make(uid: null);
    backup.data = {'profile': {'fullName': 'Asha'}, 'vault': <dynamic>[]};
    final n = await ready();
    await n.enable('correct horse');
    expect(await n.backupNow(), isFalse);
    expect(store.puts, 0);
  });

  test('restore needs the right passphrase and changes nothing otherwise', () async {
    store.files['u1'] = await BackupCodec.encode(
        {'profile': {'fullName': 'Ravi'}, 'vault': <dynamic>[]}, 'right one', iterations: 1000);
    store.times['u1'] = DateTime(2026, 11, 1);
    final n = await ready();
    expect(() => n.restore('wrong one'),
        throwsA(isA<CloudException>().having((e) => e.error, 'error', CloudError.wrongPassphrase)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(backup.restored, isNull);
    expect(c.read(cloudBackupProvider).enabled, isFalse);

    await n.restore('right one');
    expect(backup.restored!['profile'], {'fullName': 'Ravi'});
    expect(c.read(cloudBackupProvider).enabled, isTrue);
  });

  test('restore with no cloud copy reports not found', () async {
    final n = await ready();
    expect(() => n.restore('x'),
        throwsA(isA<CloudException>().having((e) => e.error, 'error', CloudError.notFound)));
  });

  test('Indian mobile numbers are normalised', () {
    expect(indianMobile('98765 43210'), '+919876543210');
    expect(indianMobile('+91 98765-43210'), '+919876543210');
    expect(indianMobile('09876543210'), '+919876543210');
    expect(indianMobile('12345'), isNull);
    expect(indianMobile('5876543210'), isNull);
  });
}
