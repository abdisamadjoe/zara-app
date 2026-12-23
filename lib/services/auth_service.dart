import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'user_repository.dart';

class PhoneCodeSentResult {
  const PhoneCodeSentResult(this.verificationId, this.resendToken);
  final String verificationId;
  final int? resendToken;
}

class AuthService {
  AuthService(this._auth, this._users);

  final FirebaseAuth _auth;
  final UserRepository _users;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> registerWithEmail({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    await _users.createCustomer(AppUser(uid: user.uid, name: name.trim(), phone: phone.trim(), email: email.trim()));
  }

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());

  /// Starts phone verification. Completes with the verification id once the SMS is sent,
  /// or with null if Android verified the number automatically and the user is already signed in.
  Future<PhoneCodeSentResult?> startPhoneVerification(String phone, {int? resendToken}) {
    final completer = Completer<PhoneCodeSentResult?>();
    _auth.verifyPhoneNumber(
      phoneNumber: phone.replaceAll(' ', ''),
      forceResendingToken: resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        try {
          await _auth.signInWithCredential(credential);
          if (!completer.isCompleted) completer.complete(null);
        } catch (e) {
          if (!completer.isCompleted) completer.completeError(e);
        }
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) completer.completeError(e);
      },
      codeSent: (id, token) {
        if (!completer.isCompleted) completer.complete(PhoneCodeSentResult(id, token));
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    return completer.future;
  }

  Future<void> confirmSmsCode(String verificationId, String code) =>
      _auth.signInWithCredential(PhoneAuthProvider.credential(verificationId: verificationId, smsCode: code.trim()));

  /// Creates the user document for someone who signed in by phone for the first time.
  Future<void> completeProfile({required String name, String email = ''}) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    await user.updateDisplayName(name.trim());
    await _users.createCustomer(
      AppUser(
        uid: user.uid,
        name: name.trim(),
        phone: user.phoneNumber ?? '',
        email: email.trim().isNotEmpty ? email.trim() : (user.email ?? ''),
      ),
    );
  }

  Future<void> signOut() => _auth.signOut();
}

/// Turns Firebase errors into sentences a customer can act on.
String authErrorMessage(Object e) {
  if (e is FirebaseAuthException) {
    return switch (e.code) {
      'invalid-email' => 'That email address is not valid.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email or password is incorrect.',
      'email-already-in-use' => 'An account already exists with this email. Try logging in.',
      'weak-password' => 'Choose a longer password, at least 6 characters.',
      'invalid-phone-number' => 'That phone number is not valid. Start with the country code, like +252612345678.',
      'invalid-verification-code' => 'That code is not right. Check the SMS and try again.',
      'session-expired' => 'The code expired. Request a new one.',
      'too-many-requests' => 'Too many attempts. Wait a few minutes and try again.',
      'network-request-failed' => 'No internet connection. Check your network and try again.',
      _ => e.message ?? 'Something went wrong. Try again in a moment.',
    };
  }
  return 'Something went wrong. Try again in a moment.';
}
