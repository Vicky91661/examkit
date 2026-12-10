import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:examkit/core/security/crypto_box.dart';
import 'package:examkit/features/settings/data/backup_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('seal / open round trip; tampering is detected', () async {
    final key = SecretKey(CryptoBox.randomBytes(32));
    final sealed = await CryptoBox.seal(utf8.encode('Aadhaar 1234'), key);
    expect(utf8.decode(await CryptoBox.open(sealed, key)), 'Aadhaar 1234');
    sealed[20] ^= 1;
    expect(() => CryptoBox.open(sealed, key), throwsA(isA<SecretBoxAuthenticationError>()));
  });

  test('wrong key cannot open', () async {
    final sealed = await CryptoBox.seal([1, 2, 3], SecretKey(CryptoBox.randomBytes(32)));
    expect(() => CryptoBox.open(sealed, SecretKey(CryptoBox.randomBytes(32))),
        throwsA(isA<SecretBoxAuthenticationError>()));
  });

  test('backup file round trip and wrong passphrase', () async {
    final payload = {
      'format': 1,
      'profile': {'fullName': 'Asha Kumari'},
      'vault': [
        {'type': 'photo', 'addedOn': '2026-12-10T00:00:00.000', 'ext': '.jpg', 'data': base64Encode([9, 9])},
      ],
    };
    final bytes = await BackupCodec.encode(payload, 'correct horse', iterations: 1000);
    expect(ascii.decode(bytes.sublist(0, 8)), 'EXAMKIT1');
    final back = await BackupCodec.decode(bytes, 'correct horse');
    expect((back['profile'] as Map)['fullName'], 'Asha Kumari');
    expect(() => BackupCodec.decode(bytes, 'wrong'), throwsA(isA<WrongPassphrase>()));
  });

  test('random file is rejected', () async {
    expect(() => BackupCodec.decode(CryptoBox.randomBytes(100), 'x'), throwsA(isA<NotABackup>()));
  });

  test('pin hash is stable and salted', () async {
    final s1 = CryptoBox.randomBytes(16), s2 = CryptoBox.randomBytes(16);
    expect(await CryptoBox.hashPin('1234', s1), await CryptoBox.hashPin('1234', s1));
    expect(await CryptoBox.hashPin('1234', s1), isNot(await CryptoBox.hashPin('1234', s2)));
  });
}
