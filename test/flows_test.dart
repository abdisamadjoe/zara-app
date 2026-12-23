import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zara/demo/demo_screens.dart';

import 'support/screen_harness.dart';

/// Uses the app the way a customer does. The demo cart starts with a burger ($8.20), a pizza ($7.50) and
/// fries ($3.00). Delivery is $2.00 below $30.50 of food, service is $1.30, so the total is $22.00.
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

  /// The amount next to a label on the bill.
  String bill(WidgetTester tester, String label) => tester
      .widgetList<Text>(
        find.descendant(
          of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
          matching: find.byType(Text),
        ),
      )
      .last
      .data!;

  testWidgets('changing a quantity changes every total', (tester) async {
    await openScreen(tester, screen('09_cart'));
    expect(bill(tester, 'Subtotal'), r'$18.70');
    expect(bill(tester, 'Total'), r'$22.00');

    await tap(tester, find.byTooltip('One more').first); // a second burger
    expect(find.text(r'$16.40'), findsOneWidget);
    expect(bill(tester, 'Subtotal'), r'$26.90');
    expect(bill(tester, 'Total'), r'$30.20');

    await tap(tester, find.byTooltip('One less').first);
    expect(bill(tester, 'Total'), r'$22.00');

    await tap(tester, find.byTooltip('Remove French Fries'));
    expect(find.text('French Fries'), findsNothing);
    expect(bill(tester, 'Total'), r'$19.00');
  });

  testWidgets('delivery becomes free once there is enough food', (tester) async {
    await openScreen(tester, screen('09_cart'));
    expect(find.textContaining(r'$11.80', findRichText: true), findsOneWidget);
    expect(bill(tester, 'Delivery Fee'), r'$2.00');

    await tap(tester, find.byTooltip('One more').first);
    expect(find.textContaining(r'$3.60', findRichText: true), findsOneWidget);
    await tap(tester, find.byTooltip('One more').first); // $35.10 of food
    expect(find.textContaining('This order gets FREE delivery!', findRichText: true), findsOneWidget);
    expect(bill(tester, 'Delivery Fee'), 'Free');
    expect(bill(tester, 'Total'), r'$36.40');
  });

  testWidgets('a promo code is checked, applied and removed', (tester) async {
    await openScreen(tester, screen('09_cart'));
    await tester.ensureVisible(find.text('Apply'));
    await tap(tester, find.text('Apply'));
    expect(find.text('Type a code first'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nope');
    await tap(tester, find.text('Apply'));
    expect(find.text('This code is not valid'), findsOneWidget);
    expect(bill(tester, 'Total'), r'$22.00');

    await tester.enterText(find.byType(TextField), 'zara15');
    await tap(tester, find.text('Apply'));
    expect(find.text('ZARA15 applied'), findsOneWidget);
    // 15% of each dish, rounded per dish: 1.23 + 1.13 + 0.45.
    expect(bill(tester, 'Discount'), '−\$2.81');
    expect(bill(tester, 'Total'), r'$19.19');

    await tap(tester, find.text('Remove'));
    expect(bill(tester, 'Total'), r'$22.00');
  });

  testWidgets('emptying the cart asks first', (tester) async {
    await openScreen(tester, screen('09_cart'));
    await tap(tester, find.byTooltip('Empty cart'));
    expect(find.text('Empty your cart?'), findsOneWidget);
    await tap(tester, find.text('Empty Cart'));
    expect(find.text('Zara Burger'), findsNothing);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('size and extras change the price, and make a line of their own', (tester) async {
    final semantics = tester.ensureSemantics();
    await openScreen(tester, screen('08_dish'));
    final pill = find.bySemanticsLabel(RegExp(r'^\$'));
    expect(pill, findsOneWidget);
    await tap(tester, find.text('Large'));
    await tap(tester, find.text('Cheese'));
    expect(find.text(r'$11.20'), findsOneWidget); // 8.20 + 2.00 + 1.00
    await tap(tester, find.byTooltip('One more'));
    expect(find.text(r'$22.40'), findsOneWidget);
    await tap(tester, find.text('Add to Cart'));

    await tap(tester, find.byTooltip('Cart, 5 dishes'));
    expect(find.text('Zara Burger'), findsNWidgets(2)); // the regular one is still there
    expect(find.text('Large, Cheese'), findsOneWidget);
    expect(bill(tester, 'Subtotal'), r'$41.10');
    semantics.dispose();
  });

  testWidgets('the plus on a card adds the normal size to the line that is there', (tester) async {
    final semantics = tester.ensureSemantics();
    await openScreen(tester, screen('06_home'));
    await tap(tester, find.bySemanticsLabel('Add another Zara Burger, 1 in cart'));
    await tester.pump(const Duration(seconds: 1));
    await tap(tester, find.byTooltip('Cart, 4 dishes'));
    expect(find.text('Zara Burger'), findsOneWidget);
    expect(find.text(r'$16.40'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('tapping a category puts its dishes first', (tester) async {
    await openScreen(tester, screen('06_home'));
    expect(find.text('Strawberry Lime Cooler'), findsNothing);
    await tap(tester, find.text('Drinks'));
    expect(find.text('Strawberry Lime Cooler'), findsOneWidget);
  });

  testWidgets('the heart on a card keeps the dish in favorites', (tester) async {
    final semantics = tester.ensureSemantics();
    await openScreen(tester, screen('06_home'));
    await tap(tester, find.bySemanticsLabel('Keep Zara Burger in favorites'));
    await tap(tester, find.text('Favorites'));
    expect(find.text('Zara Burger').hitTestable(), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('search finds a dish by part of its name', (tester) async {
    await openScreen(tester, screen('07_menu'));
    await tester.enterText(find.byType(TextField), 'sambu');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Sambuusa (3 pcs)'), findsOneWidget);
    expect(find.text('Steak & Fries'), findsNothing);
  });

  testWidgets('the menu can show only dishes on offer', (tester) async {
    await openScreen(tester, screen('07_menu'));
    await tap(tester, find.byTooltip('Sort and filter'));
    await tap(tester, find.text('Only dishes on offer'));
    await tap(tester, find.text('Show dishes'));
    expect(find.text('Double Burger'), findsOneWidget); // 20% off this week
    expect(find.text('Steak & Fries'), findsOneWidget); // has a sale price
    expect(find.text('Zara Burger'), findsNothing);
  });
}
