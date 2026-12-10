import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// AES-256-GCM sealing. Sealed layout: nonce (12) | ciphertext | MAC (16).
class CryptoBox {
  static final _aes = AesGcm.with256bits();

  static Future<Uint8List> seal(List<int> plain, SecretKey key) async {
    final box = await _aes.encrypt(plain, secretKey: key);
    return Uint8List.fromList(box.concatenation());
  }

  /// Throws [SecretBoxAuthenticationError] if the data was changed or the key
  /// is wrong.
  static Future<Uint8List> open(List<int> sealed, SecretKey key) async {
    final box = SecretBox.fromConcatenation(sealed,
        nonceLength: _aes.nonceLength, macLength: _aes.macAlgorithm.macLength);
    return Uint8List.fromList(await _aes.decrypt(box, secretKey: key));
  }

  static Uint8List randomBytes(int n) {
    final r = Random.secure();
    return Uint8List.fromList(List.generate(n, (_) => r.nextInt(256)));
  }

  /// Key from a passphrase (backup files). PBKDF2-HMAC-SHA256.
  static Future<SecretKey> keyFromPassphrase(String passphrase, List<int> salt,
      {int iterations = 210000}) {
    return Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256)
        .deriveKey(secretKey: SecretKey(utf8.encode(passphrase)), nonce: salt);
  }

  static Future<String> hashPin(String pin, List<int> salt) async {
    final key = await keyFromPassphrase(pin, salt, iterations: 50000);
    return base64Encode(await key.extractBytes());
  }
}

/// The device master key, generated on first use and kept in Android
/// Keystore-backed storage / iOS Keychain. Never leaves the phone.
class KeyManager {
  static const _storage = FlutterSecureStorage();
  static const _keyName = 'examkit.masterKey.v1';
  static SecretKey? _cached;

  static Future<SecretKey> masterKey() async {
    if (_cached != null) return _cached!;
    var b64 = await _storage.read(key: _keyName);
    if (b64 == null) {
      b64 = base64Encode(CryptoBox.randomBytes(32));
      await _storage.write(key: _keyName, value: b64);
    }
    return _cached = SecretKey(base64Decode(b64));
  }

  static FlutterSecureStorage get storage => _storage;
}
