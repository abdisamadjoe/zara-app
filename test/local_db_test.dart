import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zara/core/utils/dates.dart';
import 'package:zara/demo/demo_data.dart';
import 'package:zara/demo/demo_overrides.dart';
import 'package:zara/demo/local_db.dart';
import 'package:zara/demo/local_repositories.dart';
import 'package:zara/features/auth/providers/auth_providers.dart';
import 'package:zara/models/address.dart';
import 'package:zara/models/category.dart';
import 'package:zara/models/food.dart';
import 'package:zara/models/order.dart';

/// What the app saves on the phone without Firebase, and that it is still there after a restart.
void main() {
  late SharedPreferences prefs;
  late LocalDb db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = LocalDb(prefs);
  });

  /// The same phone, with the app opened again.
  LocalDb restarted() => LocalDb(prefs);

  Future<String> place(LocalDb db, {String food = 'zara', int qty = 2, String code = ''}) =>
      LocalOrderRepository(db).placeOrder(
        userId: DemoData.customer.uid,
        customerName: 'Hodan Ali',
        customerPhone: '+252615550101',
        address: DemoData.addresses.first,
        items: [OrderItem(foodId: food, name: 'x', price: 1, qty: qty)],
        subtotal: 1,
        discount: 0,
        deliveryFee: 0,
        serviceFee: 0,
        promoCode: code,
        paymentMethod: 'cash',
        note: 'Ring twice',
      );
  Future<AppOrder> order(LocalDb db, String id) async => (await LocalOrderRepository(db).watchOrder(id).first)!;

  test('starts as the sample data', () async {
    expect((await LocalMenuRepository(db).watchAllFoods().first).length, DemoData.foods.length);
    final orders = await LocalOrderRepository(db).watchOrders().first;
    expect(orders.map((o) => o.id).toSet(), DemoData.orders.map((o) => o.id).toSet());
    final sample = DemoData.order('o1030')!, read = await order(db, 'o1030');
    expect(read.total, sample.total);
    expect(read.statusHistory.length, sample.statusHistory.length);
    expect((await LocalStatsRepository(db).watchSummary().first).ordersByStatus, DemoData.summary.ordersByStatus);
  });

  test('an order is priced from the menu, moves along, counts, and survives a restart', () async {
    final before = await LocalStatsRepository(db).watchSummary().first;
    final id = await place(db);
    final placed = await order(db, id);
    expect(placed.status, OrderStatus.placed);
    expect(placed.items.single.price, DemoData.food('zara').basePrice);
    expect(placed.subtotal, DemoData.food('zara').basePrice * 2);
    expect(placed.orderNumber, greaterThan(DemoData.orders.first.orderNumber!));

    final again = restarted();
    final repo = LocalOrderRepository(again);
    expect((await repo.watchOrders().first).first.id, id);
    for (final s in OrderStatus.flow.skip(1)) {
      await repo.setStatus(id, s);
    }
    final done = await order(restarted(), id);
    expect(done.status, OrderStatus.delivered);
    expect(done.note, 'Ring twice');
    expect(done.statusHistory.map((h) => h.status), OrderStatus.flow);

    final stats = LocalStatsRepository(again);
    final after = await stats.watchSummary().first;
    expect(after.totalOrders, before.totalOrders + 1);
    expect(after.totalSales, before.totalSales + done.total);
    expect(after.ordersByStatus['delivered'], before.ordersByStatus['delivered']! + 1);
    final today = await stats.watchDay(Dates.dayKey(DateTime.now())).first;
    expect(today.orders, DemoData.days(1).single.orders + 1);
    expect(today.sales, DemoData.days(1).single.sales + done.total);
  });

  test('a promo code lowers the price', () async {
    expect((await order(db, await place(db))).discount, 0);
    expect((await order(db, await place(db, code: 'ZARA15'))).discount, greaterThan(0));
  });

  test('orders are refused with the reason when closed or sold out', () async {
    await LocalMenuRepository(db).setFoodAvailable('zara', false);
    final soldOut = await order(db, await place(db));
    expect(soldOut.status, OrderStatus.cancelled);
    expect(soldOut.cancelReason, contains('no longer available'));
    await LocalSettingsRepository(db).setOpen(false);
    expect((await order(db, await place(db, food: 'double'))).cancelReason, 'The restaurant is closed right now.');
  });

  test('a customer can only cancel before the kitchen starts', () async {
    final repo = LocalOrderRepository(db);
    final id = await place(db);
    await repo.cancelByCustomer(id);
    expect((await order(db, id)).cancelReason, AppOrder.byCustomer);
    final second = await place(db);
    await repo.setStatus(second, OrderStatus.preparing);
    await expectLater(repo.cancelByCustomer(second), throwsException);
  });

  test('menu, categories and offers are saved, changed and deleted', () async {
    final menu = LocalMenuRepository(db);
    await menu.saveCategory(const FoodCategory(id: '', name: 'Soups'));
    final soups = (await menu.watchCategories().first).last;
    expect(soups.name, 'Soups');
    await menu.saveFood(Food(id: '', name: 'Maraq', description: '', price: 400, categoryId: soups.id));
    await expectLater(menu.deleteCategory(soups.id), throwsException);
    await menu.deleteFood('fries');
    await menu.deleteOffer('burgerweek');

    final again = LocalMenuRepository(restarted());
    final foods = await again.watchAllFoods().first;
    final maraq = foods.singleWhere((f) => f.name == 'Maraq');
    expect(foods.any((f) => f.id == 'fries'), isFalse);
    expect((await again.watchOffers().first).any((o) => o.id == 'burgerweek'), isFalse);
    await again.deleteFood(maraq.id);
    await again.deleteCategory(soups.id);
    expect((await again.watchCategories().first).length, DemoData.categories.length);
  });

  test('addresses keep one default, and favorites and the picture are saved', () async {
    final uid = DemoData.customer.uid;
    final users = LocalUserRepository(db);
    final id = await users.saveAddress(
      uid,
      const Address(id: '', label: 'Mum', details: 'Lido road', isDefault: true),
    );
    await users.setFavorite(uid, 'zara', true);
    await users.setFavorite(uid, 'double', false);
    await users.setAvatar(uid, '03');
    final again = LocalUserRepository(restarted());
    expect((await again.watchAddresses(uid).first).where((a) => a.isDefault).single.id, id);
    final hearts = await again.watchFavoriteIds(uid).first;
    expect(hearts, contains('zara'));
    expect(hearts, isNot(contains('double')));
    expect((await again.watchUser(uid).first)!.avatar, '03');
  });

  test('staff can be added, but the demo customer stays one', () async {
    final call = LocalFunctions(db).httpsCallable('setAdminRole');
    await call.call<void>({'uid': 'c2', 'admin': true});
    expect((await LocalUserRepository(db).watchCustomers().first).any((u) => u.uid == 'c2'), isFalse);
    await expectLater(call.call<void>({'uid': DemoData.customer.uid, 'admin': true}), throwsException);
  });

  test('unreadable storage falls back to the sample data', () async {
    await prefs.setString(LocalDb.storageKey, '{broken');
    expect(restarted().all('foods').length, DemoData.foods.length);
  });

  test('the phone remembers who logged in, until they log out', () async {
    SessionStage stage() {
      final c = ProviderContainer(overrides: demoOverrides(prefs));
      addTearDown(c.dispose);
      return c.read(sessionProvider);
    }

    expect(stage(), SessionStage.signedOut);
    final c = ProviderContainer(overrides: demoOverrides(prefs));
    addTearDown(c.dispose);
    c.read(demoStageProvider.notifier).logInAs(SessionStage.admin);
    expect(stage(), SessionStage.admin);
    c.read(demoStageProvider.notifier).logInAs(SessionStage.signedOut);
    expect(stage(), SessionStage.signedOut);
  });
}
