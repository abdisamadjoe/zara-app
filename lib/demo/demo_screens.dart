import '../features/auth/providers/auth_providers.dart';
import '../features/auth/screens/otp_screen.dart';

/// Every screen in the app and how to reach it with the demo data.
/// The screenshot tour and the screen tests both walk this list.
class DemoScreen {
  const DemoScreen(this.name, this.stage, this.go, {this.push, this.extra, this.tap});
  final String name;
  final SessionStage stage;
  final String go;
  final String? push;
  final Object? extra;

  /// A label or tooltip to tap once the page is open, for pages that have more than one state. The tour skips these.
  final String? tap;
}

const demoScreens = [
  DemoScreen('01_splash', SessionStage.loading, '/splash'),
  DemoScreen('02_onboarding', SessionStage.signedOut, '/onboarding'),
  DemoScreen('03_login', SessionStage.signedOut, '/login'),
  DemoScreen('03b_login_phone', SessionStage.signedOut, '/login', tap: 'Use Phone Number'),
  DemoScreen('04_register', SessionStage.signedOut, '/login', push: '/register'),
  DemoScreen(
    '05_code',
    SessionStage.signedOut,
    '/login',
    push: '/otp',
    extra: OtpArgs(phone: '+252615550101', verificationId: 'demo'),
  ),
  DemoScreen('05b_your_name', SessionStage.needsProfile, '/complete-profile'),
  DemoScreen('06_home', SessionStage.customer, '/home'),
  DemoScreen('07_menu', SessionStage.customer, '/home', push: '/menu'),
  DemoScreen('08_dish', SessionStage.customer, '/home', push: '/food/zara'),
  DemoScreen('09_cart', SessionStage.customer, '/home', push: '/cart'),
  DemoScreen('10_checkout', SessionStage.customer, '/cart', push: '/checkout'),
  DemoScreen('11_order_placed', SessionStage.customer, '/order-success/o1030'),
  DemoScreen('11b_order_refused', SessionStage.customer, '/order-success/refused'),
  DemoScreen('12_order_tracking', SessionStage.customer, '/orders', push: '/order/o1030'),
  DemoScreen('12b_tracking_placed', SessionStage.customer, '/orders', push: '/order/o1031'),
  DemoScreen('12c_tracking_preparing', SessionStage.customer, '/orders', push: '/order/o1029'),
  DemoScreen('12d_tracking_delivered', SessionStage.customer, '/orders', push: '/order/o1021'),
  DemoScreen('12e_tracking_cancelled', SessionStage.customer, '/orders', push: '/order/o1012'),
  DemoScreen('13_orders', SessionStage.customer, '/orders'),
  DemoScreen('13b_orders_past', SessionStage.customer, '/orders', tap: 'Past'),
  DemoScreen('14_profile', SessionStage.customer, '/profile'),
  DemoScreen('14b_choose_picture', SessionStage.customer, '/profile', tap: 'Change Picture'),
  DemoScreen('15_edit_details', SessionStage.customer, '/profile', push: '/profile/edit'),
  DemoScreen('16_addresses', SessionStage.customer, '/profile', push: '/profile/addresses'),
  DemoScreen('16b_add_address', SessionStage.customer, '/profile', push: '/profile/addresses', tap: 'Add Address'),
  DemoScreen('17_favorites', SessionStage.customer, '/favorites'),
  DemoScreen('18_help', SessionStage.customer, '/profile', push: '/profile/help'),
  DemoScreen('19_about', SessionStage.customer, '/profile', push: '/profile/about'),
  DemoScreen('20_admin_dashboard', SessionStage.admin, '/admin/dashboard'),
  DemoScreen('21_admin_orders', SessionStage.admin, '/admin/orders'),
  DemoScreen('22_admin_order', SessionStage.admin, '/admin/orders', push: '/admin/order/o1032'),
  DemoScreen('23_admin_menu', SessionStage.admin, '/admin/menu'),
  DemoScreen('24_admin_edit_dish', SessionStage.admin, '/admin/menu', push: '/admin/food/zara'),
  DemoScreen('25_admin_categories', SessionStage.admin, '/admin/more', push: '/admin/categories'),
  DemoScreen('26_admin_offers', SessionStage.admin, '/admin/more', push: '/admin/offers'),
  DemoScreen('27_admin_edit_offer', SessionStage.admin, '/admin/more', push: '/admin/offers/burgerweek'),
  DemoScreen('28_admin_customers', SessionStage.admin, '/admin/more', push: '/admin/customers'),
  DemoScreen('29_admin_customer', SessionStage.admin, '/admin/more', push: '/admin/customers/c1'),
  DemoScreen('30_admin_reports', SessionStage.admin, '/admin/more', push: '/admin/reports'),
  DemoScreen('31_admin_settings', SessionStage.admin, '/admin/more', push: '/admin/settings'),
  DemoScreen('32_admin_more', SessionStage.admin, '/admin/more'),
];
