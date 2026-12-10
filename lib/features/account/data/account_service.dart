import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Starts Firebase if this build has a config (android/app/google-services.json).
/// Without one the app works exactly as before, with accounts turned off.
Future<bool> initFirebase() async {
  try {
    await Firebase.initializeApp().timeout(const Duration(seconds: 10));
    return true;
  } catch (e) {
    debugPrint('Accounts off: Firebase is not configured ($e)');
    return false;
  }
}

/// Whether accounts can be used in this build. Overridden in main().
final firebaseReadyProvider = Provider<bool>((ref) => false);

/// The signed-in user, or null. Always null when accounts are off.
final authUserProvider = StreamProvider<User?>((ref) {
  if (!ref.watch(firebaseReadyProvider)) return Stream.value(null);
  return FirebaseAuth.instance.authStateChanges();
});

/// The signed-in user's id, or null.
final currentUidProvider = Provider<String?>((ref) => ref.watch(authUserProvider).value?.uid);

enum LoginError { invalidPhone, invalidCode, codeExpired, tooManyRequests, network, unknown }

class LoginException implements Exception {
  const LoginException(this.error);
  final LoginError error;
  @override
  String toString() => 'Login failed: ${error.name}';
}

/// An OTP has been sent; [verificationId] is needed to check the code.
class OtpSent {
  const OtpSent(this.phone, this.verificationId, this.resendToken);
  final String phone;
  final String verificationId;
  final int? resendToken;
}

/// Phone number + OTP sign-in.
class PhoneLogin {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Sends an OTP to [phone] (E.164, e.g. +919876543210). Returns null when
  /// Android read the SMS by itself and the user is already signed in.
  Future<OtpSent?> sendCode(String phone, {int? resendToken}) {
    final done = Completer<OtpSent?>();
    _auth.verifyPhoneNumber(
      phoneNumber: phone,
      forceResendingToken: resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        try {
          await _auth.signInWithCredential(credential);
          if (!done.isCompleted) done.complete(null);
        } on FirebaseAuthException catch (e) {
          if (!done.isCompleted) done.completeError(LoginException(_map(e)));
        }
      },
      verificationFailed: (e) {
        if (!done.isCompleted) done.completeError(LoginException(_map(e)));
      },
      codeSent: (id, token) {
        if (!done.isCompleted) done.complete(OtpSent(phone, id, token));
      },
      codeAutoRetrievalTimeout: (_) {},
    ).catchError((Object e) {
      if (!done.isCompleted) {
        done.completeError(LoginException(e is FirebaseAuthException ? _map(e) : LoginError.unknown));
      }
    });
    return done.future;
  }

  Future<void> verify(OtpSent sent, String code) async {
    try {
      await _auth.signInWithCredential(
        PhoneAuthProvider.credential(verificationId: sent.verificationId, smsCode: code),
      );
    } on FirebaseAuthException catch (e) {
      throw LoginException(_map(e));
    }
  }

  Future<void> signOut() => _auth.signOut();

  static LoginError _map(FirebaseAuthException e) => switch (e.code) {
        'invalid-phone-number' || 'missing-phone-number' => LoginError.invalidPhone,
        'invalid-verification-code' || 'missing-verification-code' => LoginError.invalidCode,
        'session-expired' || 'code-expired' || 'invalid-verification-id' => LoginError.codeExpired,
        'too-many-requests' || 'quota-exceeded' => LoginError.tooManyRequests,
        'network-request-failed' => LoginError.network,
        _ => LoginError.unknown,
      };
}

final phoneLoginProvider = Provider((ref) => PhoneLogin());

/// Turns a 10-digit Indian mobile number into +91XXXXXXXXXX, or null.
String? indianMobile(String input) {
  var d = input.replaceAll(RegExp(r'\D'), '');
  if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
  if (d.length == 11 && d.startsWith('0')) d = d.substring(1);
  if (!RegExp(r'^[6-9]\d{9}$').hasMatch(d)) return null;
  return '+91$d';
}
