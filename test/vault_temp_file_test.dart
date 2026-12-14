import 'package:examkit/features/vault/data/vault_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Vault documents opened for viewing are recognised by their folder', () {
    // The viewer hides "Save to Vault" for these.
    expect(VaultRepository.isTempFile('/data/user/0/app/app_flutter/vault_tmp/aadhaar_1.pdf'), isTrue);
    expect(VaultRepository.isTempFile('/data/user/0/app/cache/shared_view/Degree_Bundle.pdf'), isFalse);
    expect(VaultRepository.isTempFile('/data/user/0/app/app_flutter/files/photo.jpg'), isFalse);
    expect(VaultRepository.isTempFile('/data/user/0/app/app_flutter/vault_tmp_old/x.pdf'), isFalse);
  });
}
