import 'package:flutter_test/flutter_test.dart';
import 'package:zara/core/router/app_router.dart';
import 'package:zara/features/auth/providers/auth_providers.dart';

void main() {
  String? go(SessionStage s, String loc, {bool onboarded = true}) => redirectFor(s, loc, onboarded: onboarded);

  test('signed-out users only reach the auth screens', () {
    expect(go(SessionStage.signedOut, '/home'), '/login');
    expect(go(SessionStage.signedOut, '/home', onboarded: false), '/onboarding');
    expect(go(SessionStage.signedOut, '/register'), isNull);
    expect(go(SessionStage.signedOut, '/admin/dashboard'), '/login');
  });

  test('customers can never open an admin route', () {
    expect(go(SessionStage.customer, '/admin/dashboard'), '/home');
    expect(go(SessionStage.customer, '/admin/order/abc'), '/home');
    expect(go(SessionStage.customer, '/login'), '/home');
    expect(go(SessionStage.customer, '/order/abc'), isNull);
  });

  test('admins stay in the admin area', () {
    expect(go(SessionStage.admin, '/home'), '/admin/dashboard');
    expect(go(SessionStage.admin, '/splash'), '/admin/dashboard');
    expect(go(SessionStage.admin, '/admin/order/abc'), isNull);
  });

  test('blocked users are sent back to login', () {
    expect(go(SessionStage.blocked, '/home'), '/login');
  });

  test('new phone users must complete their profile', () {
    expect(go(SessionStage.needsProfile, '/home'), '/complete-profile');
    expect(go(SessionStage.needsProfile, '/complete-profile'), isNull);
  });

  test('while loading, everyone waits on the splash screen', () {
    expect(go(SessionStage.loading, '/home'), '/splash');
    expect(go(SessionStage.loading, '/splash'), isNull);
  });
}
