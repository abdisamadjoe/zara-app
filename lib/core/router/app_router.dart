import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/categories/screens/categories_screen.dart';
import '../../features/admin/customers/screens/customer_details_screen.dart';
import '../../features/admin/customers/screens/customers_screen.dart';
import '../../features/admin/dashboard/screens/dashboard_screen.dart';
import '../../features/admin/foods/screens/admin_foods_screen.dart';
import '../../features/admin/foods/screens/food_form_screen.dart';
import '../../features/admin/more/screens/more_screen.dart';
import '../../features/admin/offers/screens/offer_form_screen.dart';
import '../../features/admin/offers/screens/offers_screen.dart';
import '../../features/admin/orders/screens/admin_order_details_screen.dart';
import '../../features/admin/orders/screens/admin_orders_screen.dart';
import '../../features/admin/reports/screens/reports_screen.dart';
import '../../features/admin/settings/screens/settings_screen.dart';
import '../../features/admin/shell/admin_shell.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/auth/screens/complete_profile_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/customer/cart/screens/cart_screen.dart';
import '../../features/customer/checkout/screens/checkout_screen.dart';
import '../../features/customer/food_details/screens/food_details_screen.dart';
import '../../features/customer/home/screens/home_screen.dart';
import '../../features/customer/menu/screens/menu_screen.dart';
import '../../features/customer/orders/screens/order_details_screen.dart';
import '../../features/customer/orders/screens/order_success_screen.dart';
import '../../features/customer/orders/screens/orders_screen.dart';
import '../../features/customer/profile/screens/about_screen.dart';
import '../../features/customer/profile/screens/addresses_screen.dart';
import '../../features/customer/profile/screens/edit_profile_screen.dart';
import '../../features/customer/profile/screens/favorites_screen.dart';
import '../../features/customer/profile/screens/help_screen.dart';
import '../../features/customer/profile/screens/profile_screen.dart';
import '../../features/customer/shell/customer_shell.dart';
import '../../services/service_providers.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

const _authPaths = {'/onboarding', '/login', '/register', '/otp'};

/// Where a user in [stage] may be. Returns null to stay, or the path to send them to.
/// Security rules enforce the same split on the data.
String? redirectFor(SessionStage stage, String location, {required bool onboarded}) {
  switch (stage) {
    case SessionStage.loading:
    case SessionStage.error:
      return location == '/splash' ? null : '/splash';
    case SessionStage.signedOut:
    case SessionStage.blocked:
      if (_authPaths.contains(location)) return null;
      return onboarded ? '/login' : '/onboarding';
    case SessionStage.needsProfile:
      return location == '/complete-profile' ? null : '/complete-profile';
    case SessionStage.admin:
      return location.startsWith('/admin/') ? null : '/admin/dashboard';
    case SessionStage.customer:
      final blocked =
          location.startsWith('/admin') ||
          _authPaths.contains(location) ||
          location == '/splash' ||
          location == '/complete-profile';
      return blocked ? '/home' : null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  final prefs = ref.read(sharedPrefsProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      ref.read(sessionProvider),
      state.matchedLocation,
      onboarded: prefs.getBool(onboardingSeenKey) ?? false,
    ),
    routes: [
      // Shared
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: '/otp',
        redirect: (_, state) => state.extra is OtpArgs ? null : '/login',
        builder: (_, state) => OtpScreen(args: state.extra! as OtpArgs),
      ),
      GoRoute(path: '/complete-profile', builder: (_, _) => const CompleteProfileScreen()),

      // Customer
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => CustomerShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/favorites', builder: (_, _) => const FavoritesScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(path: 'edit', builder: (_, _) => const EditProfileScreen()),
                  GoRoute(path: 'addresses', builder: (_, _) => const AddressesScreen()),
                  GoRoute(path: 'help', builder: (_, _) => const HelpScreen()),
                  GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/menu',
        builder: (_, state) => MenuScreen(
          initialCategory: state.uri.queryParameters['category'],
          focusSearch: state.uri.queryParameters['search'] == '1',
          filter: state.uri.queryParameters['filter'],
        ),
      ),
      GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
      GoRoute(
        path: '/food/:id',
        builder: (_, s) => FoodDetailsScreen(foodId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
      GoRoute(
        path: '/order-success/:id',
        builder: (_, s) => OrderSuccessScreen(orderId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/order/:id',
        builder: (_, s) => OrderDetailsScreen(orderId: s.pathParameters['id']!),
      ),

      // Admin
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AdminShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/dashboard', builder: (_, _) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/orders', builder: (_, _) => const AdminOrdersScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/menu', builder: (_, _) => const AdminFoodsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/more', builder: (_, _) => const MoreScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/admin/order/:id',
        builder: (_, s) => AdminOrderDetailsScreen(orderId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/admin/food/new', builder: (_, _) => const FoodFormScreen()),
      GoRoute(
        path: '/admin/food/:id',
        builder: (_, s) => FoodFormScreen(foodId: s.pathParameters['id']),
      ),
      GoRoute(path: '/admin/categories', builder: (_, _) => const CategoriesScreen()),
      GoRoute(path: '/admin/offers', builder: (_, _) => const OffersScreen()),
      GoRoute(path: '/admin/offers/new', builder: (_, _) => const OfferFormScreen()),
      GoRoute(
        path: '/admin/offers/:id',
        builder: (_, s) => OfferFormScreen(offerId: s.pathParameters['id']),
      ),
      GoRoute(path: '/admin/customers', builder: (_, _) => const CustomersScreen()),
      GoRoute(
        path: '/admin/customers/:id',
        builder: (_, s) => CustomerDetailsScreen(uid: s.pathParameters['id']!),
      ),
      GoRoute(path: '/admin/reports', builder: (_, _) => const ReportsScreen()),
      GoRoute(path: '/admin/settings', builder: (_, _) => const SettingsScreen()),
    ],
  );
});
