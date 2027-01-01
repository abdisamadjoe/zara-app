import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../features/admin/providers/admin_providers.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/auth/screens/onboarding_screen.dart';
import '../features/customer/cart/providers/cart_providers.dart';
import '../features/customer/orders/providers/order_providers.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/service_providers.dart';
import 'demo_auth.dart';
import 'demo_data.dart';
import 'local_db.dart';
import 'local_repositories.dart';

const _role = String.fromEnvironment('ROLE');

/// Which kind of user the demo is showing. Without a ROLE it remembers who logged in last.
class DemoStage extends Notifier<SessionStage> {
  static const _key = 'demo_session_v1';

  @override
  SessionStage build() => switch (_role) {
    'admin' => SessionStage.admin,
    'customer' => SessionStage.customer,
    _ => switch (ref.read(sharedPrefsProvider).getString(_key)) {
      'admin' => SessionStage.admin,
      'customer' => SessionStage.customer,
      _ => SessionStage.signedOut,
    },
  };
  void set(SessionStage s) => state = s;

  void logInAs(SessionStage s) {
    set(s);
    ref.read(sharedPrefsProvider).setString(_key, s.name);
  }
}

final demoStageProvider = NotifierProvider<DemoStage, SessionStage>(DemoStage.new);

final localDbProvider = Provider<LocalDb>((ref) {
  final db = LocalDb(ref.watch(sharedPrefsProvider));
  ref.onDispose(db.dispose);
  return db;
});

/// On the first start: a cart with a few dishes in it. The tour skips the welcome page.
Future<void> seedDemoPrefs(SharedPreferences prefs) async {
  if (const bool.fromEnvironment('TOUR')) await prefs.setBool(onboardingSeenKey, true);
  if (prefs.containsKey(cartKey)) return;
  await prefs.setString(
    cartKey,
    jsonEncode([
      for (final (id, qty) in DemoData.cart)
        CartItem(
          foodId: id,
          name: DemoData.food(id).name,
          unitPrice: DemoData.food(id).basePrice,
          qty: qty,
          size: DemoData.food(id).normalSize,
          imageUrl: DemoData.food(id).imageUrl,
        ).toJson(),
    ]),
  );
}

/// Runs the real screens without Firebase, on sample data that can be changed and is kept on the phone.
/// Used by lib/main.dart and the screen tests.
List<Override> demoOverrides(SharedPreferences prefs) => [...demoSession(prefs), ...demoContent()];

/// Who is signed in, without Firebase Auth.
List<Override> demoSession(SharedPreferences prefs) => [
  sharedPrefsProvider.overrideWithValue(prefs),
  sessionProvider.overrideWith((ref) => ref.watch(demoStageProvider)),
  uidProvider.overrideWith(
    (ref) => switch (ref.watch(demoStageProvider)) {
      SessionStage.admin => DemoData.admin.uid,
      SessionStage.customer => DemoData.customer.uid,
      _ => null,
    },
  ),
  authStateProvider.overrideWith((ref) => Stream.value(null)),
  authServiceProvider.overrideWith((ref) => DemoAuthService(ref.read(demoStageProvider.notifier).logInAs)),
  messagingServiceProvider.overrideWith((ref) => DemoMessagingService()),
  signInEmailProvider.overrideWithValue(DemoData.customer.email),
];

/// Everything the screens show and save. [order] puts one order on every order page, for tests.
List<Override> demoContent({AppOrder? Function(String id)? order}) => [
  menuRepositoryProvider.overrideWith((ref) => LocalMenuRepository(ref.watch(localDbProvider))),
  orderRepositoryProvider.overrideWith((ref) => LocalOrderRepository(ref.watch(localDbProvider))),
  settingsRepositoryProvider.overrideWith((ref) => LocalSettingsRepository(ref.watch(localDbProvider))),
  statsRepositoryProvider.overrideWith((ref) => LocalStatsRepository(ref.watch(localDbProvider))),
  userRepositoryProvider.overrideWith((ref) => LocalUserRepository(ref.watch(localDbProvider))),
  storageServiceProvider.overrideWith((ref) => LocalStorageService()),
  functionsProvider.overrideWith((ref) => LocalFunctions(ref.watch(localDbProvider))),
  // Reports follow the demo's own orders while the app stays open.
  recentDaysProvider.overrideWith((ref, days) async {
    ref.watch(statsSummaryProvider);
    return LocalStatsRepository(ref.watch(localDbProvider)).days(days);
  }),
  if (order != null) orderProvider.overrideWith((ref, id) => Stream.value(order(id))),
];
