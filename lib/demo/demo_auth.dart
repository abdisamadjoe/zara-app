import 'package:firebase_auth/firebase_auth.dart';

import '../features/auth/providers/auth_providers.dart';
import '../services/auth_service.dart';
import '../services/messaging_service.dart';
import 'demo_data.dart';

/// The two accounts that open the demo.
///
/// They only reach the sample data in this folder, and this repository is public: never give an
/// account on a real Firebase project these passwords. See functions/scripts/create-accounts.mjs.
abstract final class DemoAccounts {
  static final adminEmail = DemoData.admin.email;
  static const adminPassword = 'ZaraAdmin2027';
  static final customerEmail = DemoData.customer.email;
  static const customerPassword = 'ZaraCustomer2027';

  /// The side of the app these details open, or null when they are wrong.
  static SessionStage? match(String email, String password) => switch (email.trim().toLowerCase()) {
    final e when e == adminEmail && password == adminPassword => SessionStage.admin,
    final e when e == customerEmail && password == customerPassword => SessionStage.customer,
    _ => null,
  };
}

/// Logging in and out without Firebase.
class DemoAuthService implements AuthService {
  DemoAuthService(this._setStage);
  final void Function(SessionStage) _setStage;

  @override
  Future<void> signInWithEmail(String email, String password) async {
    final stage = DemoAccounts.match(email, password);
    if (stage == null) throw FirebaseAuthException(code: 'invalid-credential');
    _setStage(stage);
  }

  @override
  Future<void> signOut() async => _setStage(SessionStage.signedOut);

  /// Registering, phone codes and password resets need the real backend.
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw FirebaseAuthException(code: 'demo', message: 'Not part of the demo. Log in with a demo account.');
}

/// No pushes in the demo.
class DemoMessagingService implements MessagingService {
  @override
  Future<void> unregister() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
