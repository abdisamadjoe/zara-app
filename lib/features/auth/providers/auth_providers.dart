import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/app_user.dart';
import '../../../services/messaging_service.dart';
import '../../../services/service_providers.dart';

final authStateProvider = StreamProvider<User?>((ref) => ref.watch(authServiceProvider).authStateChanges());

/// The signed-in user's id. Only changes on sign-in and sign-out.
final uidProvider = Provider<String?>((ref) => ref.watch(authStateProvider.select((a) => a.value?.uid)));

/// The email used to sign in, or null for phone accounts.
final signInEmailProvider = Provider<String?>((ref) => ref.watch(authStateProvider.select((a) => a.value?.email)));

/// The signed-in user's Firestore document, or null when signed out or not created yet.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

/// True while email registration is creating the account and then its document,
/// so the router does not flash the "complete profile" screen in between.
class RegisteringNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}

final registeringProvider = NotifierProvider<RegisteringNotifier, bool>(RegisteringNotifier.new);

enum SessionStage { loading, error, signedOut, needsProfile, blocked, customer, admin }

final sessionProvider = Provider<SessionStage>((ref) {
  final auth = ref.watch(authStateProvider);
  if (auth.isLoading && !auth.hasValue) return SessionStage.loading;
  if (auth.value == null) return SessionStage.signedOut;
  if (ref.watch(registeringProvider)) return SessionStage.loading;
  final doc = ref.watch(currentUserProvider);
  if (doc.isLoading) return SessionStage.loading;
  if (doc.hasError) return SessionStage.error;
  final user = doc.value;
  if (user == null) return SessionStage.needsProfile;
  if (user.isBlocked) return SessionStage.blocked;
  return user.isAdmin ? SessionStage.admin : SessionStage.customer;
});

final messagingServiceProvider = Provider((ref) => MessagingService(ref.watch(userRepositoryProvider)));

/// Signs out cleanly: stops pushes to this phone first, then ends the session.
Future<void> signOut(WidgetRef ref) async {
  await ref.read(messagingServiceProvider).unregister();
  await ref.read(authServiceProvider).signOut();
}
