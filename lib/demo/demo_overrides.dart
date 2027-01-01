import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/providers/catalog_providers.dart';
import '../features/admin/providers/admin_providers.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/auth/screens/onboarding_screen.dart';
import '../features/customer/cart/providers/cart_providers.dart';
import '../features/customer/orders/providers/order_providers.dart';
import '../features/customer/profile/providers/profile_providers.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/service_providers.dart';
import 'demo_auth.dart';
import 'demo_data.dart';

/// Which kind of user the demo is showing.
class DemoStage extends Notifier<SessionStage> {
  @override
  SessionStage build() => switch (const String.fromEnvironment('ROLE')) {
    'admin' => SessionStage.admin,
    'guest' => SessionStage.signedOut,
    _ => SessionStage.customer,
  };
  void set(SessionStage s) => state = s;
}

final demoStageProvider = NotifierProvider<DemoStage, SessionStage>(DemoStage.new);

/// Hearts work in the demo too, until it is closed.
class DemoFavorites extends Notifier<Set<String>> {
  @override
  Set<String> build() => DemoData.favoriteIds;
  void set(String id, bool on) => state = on ? {...state, id} : ({...state}..remove(id));
}

final demoFavoritesProvider = NotifierProvider<DemoFavorites, Set<String>>(DemoFavorites.new);

/// The picture chosen in the demo, until it is closed.
class DemoAvatar extends Notifier<String> {
  @override
  String build() => DemoData.customer.avatar;
  void set(String id) => state = id;
}

final demoAvatarProvider = NotifierProvider<DemoAvatar, String>(DemoAvatar.new);

/// A cart with a few dishes in it, and onboarding already seen.
Future<void> seedDemoPrefs(SharedPreferences prefs) async {
  await prefs.setBool(onboardingSeenKey, const String.fromEnvironment('ROLE') != 'guest');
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

/// Points every data provider at [DemoData], so the real screens run without Firebase.
/// Used by lib/main_demo.dart and the screen tests.
List<Override> demoOverrides(SharedPreferences prefs) => [...demoSession(prefs), ...demoContent()];

/// Who is signed in, without Firebase Auth.
List<Override> demoSession(SharedPreferences prefs) => [
  sharedPrefsProvider.overrideWithValue(prefs),
  sessionProvider.overrideWith((ref) => ref.watch(demoStageProvider)),
  uidProvider.overrideWith(
    (ref) => ref.watch(demoStageProvider) == SessionStage.admin ? DemoData.admin.uid : DemoData.customer.uid,
  ),
  authStateProvider.overrideWith((ref) => Stream.value(null)),
  authServiceProvider.overrideWith((ref) => DemoAuthService((s) => ref.read(demoStageProvider.notifier).set(s))),
  messagingServiceProvider.overrideWith((ref) => DemoMessagingService()),
  signInEmailProvider.overrideWithValue(DemoData.customer.email),
];

/// Everything the screens show.
List<Override> demoContent({AppOrder? Function(String id) order = DemoData.order}) => [
  currentUserProvider.overrideWith(
    (ref) => Stream.value(switch (ref.watch(demoStageProvider)) {
      SessionStage.admin => DemoData.admin,
      SessionStage.customer => DemoData.customerWith(ref.watch(demoAvatarProvider)),
      _ => null,
    }),
  ),
  settingsProvider.overrideWith((ref) => Stream.value(DemoData.settings)),
  categoriesProvider.overrideWith((ref) => Stream.value(DemoData.categories)),
  menuFoodsProvider.overrideWith((ref) => Stream.value(DemoData.foods.where((f) => f.isAvailable).toList())),
  allFoodsProvider.overrideWith((ref) => Stream.value(DemoData.foods)),
  foodProvider.overrideWith((ref, id) => Stream.value(DemoData.foods.where((f) => f.id == id).firstOrNull)),
  offersProvider.overrideWith((ref) => Stream.value(DemoData.offers)),
  favoriteIdsProvider.overrideWith((ref) => Stream.value(ref.watch(demoFavoritesProvider))),
  setFavoriteProvider.overrideWith(
    (ref) =>
        (id, on) async => ref.read(demoFavoritesProvider.notifier).set(id, on),
  ),
  setAvatarProvider.overrideWith(
    (ref) =>
        (id) async => ref.read(demoAvatarProvider.notifier).set(id),
  ),
  addressesProvider.overrideWith((ref) => Stream.value(DemoData.addresses)),
  myOrdersProvider.overrideWith((ref) => Stream.value(DemoData.ordersFor(DemoData.customer.uid))),
  orderProvider.overrideWith((ref, id) => Stream.value(order(id))),
  adminOrdersProvider.overrideWith(
    (ref, status) => Stream.value(DemoData.orders.where((o) => status == null || o.status == status).toList()),
  ),
  statsSummaryProvider.overrideWith((ref) => Stream.value(DemoData.summary)),
  todayStatsProvider.overrideWith((ref) => Stream.value(DemoData.days(1).first)),
  recentDaysProvider.overrideWith((ref, days) async => DemoData.days(days)),
  customersProvider.overrideWith((ref) => Stream.value(DemoData.customers)),
  customerOrdersProvider.overrideWith((ref, uid) => Stream.value(DemoData.ordersFor(uid))),
];
