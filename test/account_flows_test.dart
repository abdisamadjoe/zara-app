import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zara/core/widgets/buttons.dart';
import 'package:zara/core/widgets/cards.dart';
import 'package:zara/core/widgets/user_photo.dart';
import 'package:zara/demo/demo_auth.dart';
import 'package:zara/demo/demo_data.dart';
import 'package:zara/demo/demo_overrides.dart';
import 'package:zara/demo/demo_screens.dart';
import 'package:zara/features/admin/dashboard/screens/dashboard_screen.dart';
import 'package:zara/features/auth/screens/login_screen.dart';
import 'package:zara/features/customer/cart/providers/cart_providers.dart';
import 'package:zara/features/customer/home/screens/home_screen.dart';
import 'package:zara/features/customer/profile/widgets/picture_picker.dart';
import 'package:zara/models/order.dart';
import 'package:zara/services/service_providers.dart';

import 'support/screen_harness.dart';

/// Welcome, sign-in, profile and order pages, used the way a customer does.
void main() {
  setUpAll(loadFonts);
  DemoScreen screen(String name) => demoScreens.firstWhere((s) => s.name.endsWith(name));

  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await wait(tester);
  }

  AppOrder order({OrderStatus status = OrderStatus.placed, Duration ago = Duration.zero, String reason = ''}) {
    final o = DemoData.order('o1030')!;
    return AppOrder(
      id: o.id,
      orderNumber: o.orderNumber,
      userId: o.userId,
      customerName: o.customerName,
      customerPhone: o.customerPhone,
      address: o.address,
      items: o.items,
      subtotal: o.subtotal,
      deliveryFee: o.deliveryFee,
      serviceFee: o.serviceFee,
      discount: o.discount,
      total: o.total,
      paymentMethod: o.paymentMethod,
      status: status,
      statusHistory: const [],
      note: '',
      cancelReason: reason,
      createdAt: DateTime.now().subtract(ago),
    );
  }

  Future<void> track(WidgetTester tester, AppOrder o) =>
      openScreen(tester, screen('_order_tracking'), content: () => demoContent(order: (_) => o));

  testWidgets('the welcome page leads to login', (tester) async {
    await openScreen(tester, screen('02_onboarding'));
    expect(find.text('From Our Oven\nto Your Door', findRichText: true), findsOneWidget);
    await tap(tester, find.text('Get Started'));
    expect(find.text('Forgot Password?'), findsOneWidget);
  });

  testWidgets('login switches between email and phone', (tester) async {
    await openScreen(tester, screen('03_login'));
    await tap(tester, find.text('Use Phone Number'));
    expect(find.text('Password'), findsNothing);
    expect(find.text('Send Code'), findsOneWidget);
    await tap(tester, find.text('Use Email'));
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('login says what is missing', (tester) async {
    await openScreen(tester, screen('03_login'));
    await tap(tester, find.widgetWithText(PrimaryButton, 'Log In'));
    expect(find.textContaining('mail', skipOffstage: false), findsWidgets);
    expect(
      tester
          .widgetList<TextField>(find.byType(TextField))
          .where((f) => f.decoration?.errorText != null || f.decoration?.error != null),
      isNotEmpty,
    );
  });

  Future<void> logIn(WidgetTester tester, String email, String password) async {
    await tester.enterText(find.byType(TextField).first, email);
    await tester.enterText(find.byType(TextField).last, password);
    await tap(tester, find.widgetWithText(PrimaryButton, 'Log In'));
  }

  testWidgets('the demo admin account opens the admin side, and logs out', (tester) async {
    await openScreen(tester, screen('03_login'));
    await logIn(tester, 'admin@example.com', DemoAccounts.adminPassword);
    expect(find.byType(DashboardScreen), findsOneWidget);
    await tap(tester, find.text('More'));
    await tap(tester, find.text('Log out'));
    await tap(tester, find.text('Log out').last);
    await wait(tester);
    expect(find.byType(DashboardScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('the demo customer account opens the customer side', (tester) async {
    await openScreen(tester, screen('03_login'));
    await logIn(tester, 'Customer@example.com ', DemoAccounts.customerPassword);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a customer orders, and the admin sees it', (tester) async {
    await openScreen(tester, screen('10_checkout'));
    await tap(tester, find.widgetWithText(PrimaryButton, 'Place order'));
    final c = ProviderScope.containerOf(tester.element(find.byType(Navigator).first));
    final db = c.read(localDbProvider);
    final placed = AppOrder.fromDoc(db.all('orders').singleWhere((o) => DemoData.order(o.id) == null));
    expect(placed.status, OrderStatus.placed);
    expect(c.read(cartProvider), isEmpty);

    await c.read(authServiceProvider).signOut();
    await wait(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    await logIn(tester, 'admin@example.com', DemoAccounts.adminPassword);
    await tap(tester, find.text('Orders').last);
    expect(find.textContaining(placed.displayNumber, findRichText: true), findsWidgets);
  });

  testWidgets('a wrong password stays on login and says so', (tester) async {
    await openScreen(tester, screen('03_login'));
    await logIn(tester, 'admin@example.com', DemoAccounts.customerPassword);
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('the code boxes fill from one field, digits only', (tester) async {
    await openScreen(tester, screen('05_code'));
    await tester.enterText(find.byType(EditableText), '12a34');
    await wait(tester);
    for (final digit in ['1', '2', '3', '4']) {
      expect(find.text(digit), findsOneWidget);
    }
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, '1234');
  });

  testWidgets('profile counts are the real ones and open their pages', (tester) async {
    await openScreen(tester, screen('14_profile'));
    final mine = DemoData.ordersFor(DemoData.customer.uid).length;
    expect(
      find.descendant(of: find.widgetWithText(OutlineCard, 'Orders'), matching: find.text('$mine')),
      findsOneWidget,
    );
    await tap(tester, find.widgetWithText(OutlineCard, 'Addresses'));
    expect(find.text('Add Address'), findsOneWidget);
  });

  testWidgets('the last order can be ordered again from the profile', (tester) async {
    await openScreen(tester, screen('14_profile'));
    await tap(tester, find.text('Order Again'));
    expect(find.text('Subtotal', skipOffstage: false), findsOneWidget);
  });

  testWidgets('logging out asks first', (tester) async {
    await openScreen(tester, screen('14_profile'));
    await scrollThrough(tester);
    await tap(tester, find.text('Log Out'));
    expect(find.text('Log out?'), findsOneWidget);
  });

  UserPhoto mine(WidgetTester tester) =>
      tester.widget(find.descendant(of: find.byType(PictureButton), matching: find.byType(UserPhoto)));

  testWidgets('a portrait can be chosen, shows everywhere, and can be taken off again', (tester) async {
    await openScreen(tester, screen('14_profile'));
    await tap(tester, find.byTooltip('Change Picture'));
    expect(find.text('Choose Your Picture'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel(Portrait.all[2].label));
    expect(find.text('Choose Your Picture'), findsNothing);
    expect(mine(tester).avatar, '03');

    await tap(tester, find.text('Home'));
    expect(find.byWidgetPredicate((w) => w is UserPhoto && w.avatar == '03'), findsOneWidget);

    await tap(tester, find.text('Profile'));
    await tap(tester, find.byTooltip('Change Picture'));
    await tester.scrollUntilVisible(find.text('Use My Initials'), 200, scrollable: find.byType(Scrollable).last);
    await tap(tester, find.text('Use My Initials'));
    expect(mine(tester).avatar, isEmpty);
    expect(find.text('HA'), findsOneWidget);
  });

  test('there are thirty portraits, each with its own file and description', () {
    expect(Portrait.all, hasLength(30));
    expect({for (final p in Portrait.all) p.id}, hasLength(30));
    expect({for (final p in Portrait.all) p.label}, hasLength(30));
    for (final p in Portrait.all) {
      expect(File(p.asset).existsSync(), isTrue, reason: p.asset);
    }
  });

  testWidgets('a portrait this version does not know falls back to the initials', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: UserPhoto(name: 'Amina Said Noor', avatar: '99'),
      ),
    );
    expect(find.text('AN'), findsOneWidget);
  });

  testWidgets('the initials follow the name while it is typed', (tester) async {
    await openScreen(tester, screen('14b_choose_picture'));
    await tester.scrollUntilVisible(find.text('Use My Initials'), 200, scrollable: find.byType(Scrollable).last);
    await tap(tester, find.text('Use My Initials'));
    await tap(tester, find.text('Edit Details'));
    await tester.enterText(find.byType(EditableText).first, 'Amina Said Noor');
    await tester.pump();
    expect(find.text('AN'), findsOneWidget);
  });

  testWidgets('a new order shows its arrival time and can be cancelled', (tester) async {
    await track(tester, order());
    expect(find.text('Expected arrival'), findsOneWidget);
    await scrollThrough(tester);
    await tap(tester, find.text('Cancel Order'));
    expect(find.text('Cancel this order?'), findsOneWidget);
    await tap(tester, find.text('Keep Order'));
    expect(find.text('Cancel this order?'), findsNothing);
  });

  testWidgets('once the kitchen has started it cannot be cancelled', (tester) async {
    await track(tester, order(status: OrderStatus.preparing));
    expect(find.text('Cancel Order', skipOffstage: false), findsNothing);
  });

  testWidgets('a late order says so instead of showing a time that has passed', (tester) async {
    await track(tester, order(status: OrderStatus.onTheWay, ago: const Duration(hours: 2)));
    expect(find.text('Expected arrival'), findsNothing);
    expect(find.text('Later than the usual 30-45 min'), findsOneWidget);
  });

  testWidgets('a cancelled order gives the reason and no arrival time', (tester) async {
    await track(tester, order(status: OrderStatus.cancelled, reason: 'The restaurant is closed right now.'));
    expect(find.text('The restaurant is closed right now.'), findsOneWidget);
    expect(find.text('Expected arrival'), findsNothing);
    expect(find.text('Order Again'), findsOneWidget);
  });
}
