import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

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

enum LoginError {
  tooManyRequests,
  network,

  /// The Firebase project refuses: Google sign-in off, or this app's
  /// signing key (SHA-1) not added to the Firebase project.
  notSetUp,
  unknown,
}

class LoginException implements Exception {
  const LoginException(this.error, [this.code]);
  final LoginError error;

  /// Firebase's own error code, shown with unexpected errors so they can be
  /// looked up.
  final String? code;
  @override
  String toString() => 'Login failed: ${error.name}${code == null ? '' : ' ($code)'}';
}

/// Google sign-in. Free on Firebase, unlike phone OTP, which costs per SMS.
class GoogleLogin {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  GoogleSignIn get _google => GoogleSignIn.instance;
  Future<void>? _init;

  /// On Android the web client id is read from google-services.json
  /// (default_web_client_id), so nothing is passed here.
  Future<void> _ready() => _init ??= _google.initialize();

  /// Shows Google's account picker and signs in to Firebase. Returns false
  /// if the student closed the picker.
  Future<bool> signIn() async {
    final GoogleSignInAccount account;
    try {
      await _ready();
      account = await _google.authenticate();
    } on GoogleSignInException catch (e) {
      debugPrint('Google sign-in failed: ${e.code} ${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      throw LoginException(
        switch (e.code) {
          GoogleSignInExceptionCode.clientConfigurationError ||
          GoogleSignInExceptionCode.providerConfigurationError => LoginError.notSetUp,
          _ => LoginError.unknown,
        },
        e.code.name,
      );
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw const LoginException(LoginError.notSetUp, 'no-id-token');
    try {
      await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase sign-in failed: ${e.code} ${e.message}');
      throw LoginException(mapLoginError(e.code), e.code);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await _ready();
      // Next sign-in shows the account picker again instead of reusing
      // the last account silently.
      await _google.signOut();
    } catch (e) {
      debugPrint('Google sign-out: $e');
    }
  }
}

LoginError mapLoginError(String code) => switch (code) {
        'too-many-requests' || 'quota-exceeded' => LoginError.tooManyRequests,
        'network-request-failed' => LoginError.network,
        'operation-not-allowed' ||
        'app-not-authorized' ||
        'invalid-credential' ||
        'invalid-app-credential' => LoginError.notSetUp,
        _ => LoginError.unknown,
      };

final googleLoginProvider = Provider((ref) => GoogleLogin());

/// What to show for the signed-in account: email, else name, else phone.
String accountLabel(User u) => u.email ?? u.displayName ?? u.phoneNumber ?? '';
