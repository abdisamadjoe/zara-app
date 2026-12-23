import 'package:flutter_test/flutter_test.dart';
import 'package:zara/core/utils/money.dart';
import 'package:zara/core/utils/pricing.dart';
import 'package:zara/models/cart_item.dart';
import 'package:zara/models/food.dart';
import 'package:zara/models/offer.dart';
import 'package:zara/models/restaurant_settings.dart';

void main() {
  final now = DateTime.now();
  Offer offer(
    int pct, {
    List<String> foodIds = const [],
    String? categoryId,
    String code = '',
    bool active = true,
    int endsInDays = 3,
  }) => Offer(
    id: 'o$pct',
    title: 'Offer',
    subtitle: '',
    discountPercent: pct,
    foodIds: foodIds,
    categoryId: categoryId,
    code: code,
    isActive: active,
    startsAt: now.subtract(const Duration(days: 1)),
    endsAt: now.add(Duration(days: endsInDays)),
  );

  const burger = Food(id: 'burger', name: 'Burger', description: '', price: 1000, categoryId: 'mains');
  const juice = Food(id: 'juice', name: 'Juice', description: '', price: 300, discountPrice: 250, categoryId: 'drinks');

  // These cases mirror functions/src/pricing.test.ts so the app and server agree.
  test('sale price wins only when lower', () {
    expect(juice.basePrice, 250);
    expect(
      const Food(id: 'x', name: 'x', description: '', price: 300, discountPrice: 400, categoryId: 'c').basePrice,
      300,
    );
  });

  test('best live offer applies; paused and ended ones do not', () {
    final offers = [
      offer(10, foodIds: ['burger']),
      offer(20, categoryId: 'mains'),
      offer(50, categoryId: 'mains', active: false),
      offer(60, categoryId: 'mains', endsInDays: -1),
    ];
    expect(Pricing.offerPercent(burger, offers), 20);
    expect(Pricing.finalUnitPrice(burger, offers), 800);
    expect(Pricing.offerPercent(juice, offers), 0);
  });

  test('order totals', () {
    final offers = [
      offer(10, foodIds: ['burger']),
    ];
    final subtotal = burger.basePrice * 2 + juice.basePrice;
    int off(Food f) => Pricing.percentOf(f.basePrice, Pricing.offerPercent(f, offers));
    final discount = off(burger) * 2 + off(juice);
    final t = OrderTotals(subtotal: subtotal, discount: discount, deliveryFee: 150);
    expect([t.subtotal, t.discount, t.total], [2250, 200, 2200]);
  });

  const pizza = Food(
    id: 'pizza',
    name: 'Pizza',
    description: '',
    price: 820,
    categoryId: 'pizza',
    sizes: [FoodOption('Regular'), FoodOption('Large', 200)],
    extras: [FoodOption('Cheese', 100), FoodOption('Bacon', 150)],
  );

  test('size and extras add to the dish price, and unknown ones are refused', () {
    expect(Pricing.unitPrice(pizza), 820);
    expect(Pricing.unitPrice(pizza, size: 'Large', extras: ['Cheese', 'Bacon']), 1270);
    expect(Pricing.unitPrice(pizza, size: 'Huge'), isNull);
    expect(Pricing.unitPrice(pizza, size: 'Regular', extras: ['Gold']), isNull);
    expect(Pricing.unitPrice(burger, size: 'Large'), isNull);
  });

  test('delivery is free from the set food total, counted after the discount', () {
    const settings = RestaurantSettings(deliveryFee: 280, freeDeliveryFrom: 2000, serviceFee: 100);
    OrderTotals of(int subtotal, int discount) =>
        OrderTotals.of(subtotal: subtotal, discount: discount, settings: settings);
    expect(of(1000, 0).total, 1380);
    expect(of(2000, 0).deliveryFee, 0);
    expect(of(2000, 200).deliveryFee, 280);
    expect(of(0, 0).total, 0);
  });

  test('a code counts only when it is typed, and covers the whole menu when it names no dishes', () {
    final offers = [offer(15, code: 'ZARA15'), offer(30, code: 'GRILL', categoryId: 'mains')];
    expect(Pricing.offerPercent(juice, offers), 0);
    expect(Pricing.offerPercent(juice, offers, code: 'ZARA15'), 15);
    expect(Pricing.offerPercent(juice, offers, code: 'GRILL'), 0);
    expect(Pricing.offerPercent(burger, offers, code: 'GRILL'), 30);
    expect(Offer.cleanCode(' zara 15 '), 'ZARA15');
  });

  test('the same choices in another order are the same cart line', () {
    expect(CartItem.keyFor('p', 'Large', ['b', 'a']), CartItem.keyFor('p', 'Large', ['a', 'b']));
    expect(CartItem.keyFor('p', 'Large', []), isNot(CartItem.keyFor('p', 'Regular', [])));
  });

  test('a cart saved before sizes existed still opens', () {
    final old = CartItem.fromJson({'foodId': 'p', 'name': 'Pizza', 'unitPrice': 820, 'qty': 2, 'imageUrl': ''});
    expect([old.size, old.extras, old.choices, old.qty], ['', <String>[], '', 2]);
    expect(CartItem.fromJson(old.toJson()).key, old.key);
  });

  test('money parsing and formatting', () {
    expect(Money.parse('12.5'), 1250);
    expect(Money.parse('1,200'), 120000);
    expect(Money.parse('-1'), isNull);
    expect(Money.toInput(1250), '12.50');
    expect(Money.format(1250), r'$12.50');
  });
}
