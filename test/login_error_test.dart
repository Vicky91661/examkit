import 'package:examkit/features/account/data/account_service.dart';
import 'package:examkit/l10n/gen/app_localizations_en.dart';
import 'package:examkit/l10n/labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Firebase setup problems are named, with their code; other errors show the code', () {
    expect(mapLoginError('operation-not-allowed'), LoginError.notSetUp);
    expect(mapLoginError('app-not-authorized'), LoginError.notSetUp);
    expect(mapLoginError('invalid-credential'), LoginError.notSetUp);
    expect(mapLoginError('too-many-requests'), LoginError.tooManyRequests);
    expect(mapLoginError('network-request-failed'), LoginError.network);
    expect(mapLoginError('something-new'), LoginError.unknown);

    final l = AppLocalizationsEn();
    expect(l.error(const LoginException(LoginError.notSetUp, 'operation-not-allowed')),
        contains('operation-not-allowed'));
    expect(l.error(const LoginException(LoginError.unknown, 'internal-error')), contains('internal-error'));
    expect(l.error(const LoginException(LoginError.tooManyRequests, 'too-many-requests')),
        isNot(contains('too-many-requests')));
  });
}
