import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:zara/core/providers/catalog_providers.dart';
import 'package:zara/demo/demo_data.dart';
import 'package:zara/features/admin/providers/admin_providers.dart';
import 'package:zara/features/auth/providers/auth_providers.dart';
import 'package:zara/features/customer/orders/providers/order_providers.dart';
import 'package:zara/features/customer/profile/providers/profile_providers.dart';
import 'package:zara/models/address.dart';
import 'package:zara/models/app_user.dart';
import 'package:zara/models/food.dart';
import 'package:zara/models/order.dart';
import 'package:zara/models/stats.dart';

const _longDish = 'Slow-cooked Bariis Iskukaris with Lamb Shoulder, Raisins and Toasted Cashews';
const _longName = 'Abdirahmaan Maxamed Cabdullaahi Sheekh-Cumar';

final _foods = [
  for (final f in DemoData.foods)
    Food(
      id: f.id,
      name: _longDish,
      description: '${f.description} ${f.description} ${f.description}',
      price: 12345678,
      discountPrice: 11999999,
      categoryId: f.categoryId,
      imageUrl: '',
      isPopular: f.isPopular,
      rating: 4.9,
      calories: 12345,
      sizes: const [
        FoodOption('Regular'),
        FoodOption('Large enough for two hungry people', 1234567),
        FoodOption('Extra Large', 2345678),
        FoodOption('Family', 3456789),
      ],
      extras: const [FoodOption('Slow-cooked lamb shoulder with toasted cashews', 1234567), FoodOption('Cheese', 100)],
    ),
];

const _user = AppUser(
  uid: 'c1',
  name: _longName,
  phone: '+252615550101',
  email: 'abdirahmaan.maxamed.cabdullaahi.sheekh-cumar@example.com',
  orderCount: 12345,
);

const _address = Address(
  id: 'home',
  label: 'My parents’ house in the city',
  details: 'Hodan district, Taleex street, behind the second fuel station, white gate, house 14, third floor',
  landmark: 'opposite the big mosque next to the old market entrance',
  isDefault: true,
);

final _orders = [
  for (final o in DemoData.orders)
    AppOrder(
      id: o.id,
      orderNumber: 1234567,
      userId: 'c1',
      customerName: _longName,
      customerPhone: o.customerPhone,
      address: _address,
      items: [
        for (final i in o.items)
          OrderItem(
            foodId: i.foodId,
            name: _longDish,
            price: 12345678,
            qty: 99,
            size: 'Large enough for two hungry people',
            extras: const ['Slow-cooked lamb shoulder with toasted cashews', 'Cheese'],
          ),
      ],
      subtotal: 1234567890,
      deliveryFee: 1234567,
      discount: 123456789,
      total: 1112345678,
      paymentMethod: 'cash',
      status: o.status,
      statusHistory: o.statusHistory,
      note: 'Please leave it with the guard at the white gate and call twice, the bell does not work. ' * 2,
      cancelReason: 'The kitchen ran out of lamb and could not reach you on the phone number you gave us.',
      createdAt: DateTime(2026, 11, 28, 23, 59),
    ),
];

/// Names, notes and amounts far longer than the demo's, with no photos.
/// Replaces the demo content rather than adding to it: a provider can only be overridden once.
List<Override> stressContent() => [
  settingsProvider.overrideWith((ref) => Stream.value(DemoData.settings)),
  categoriesProvider.overrideWith((ref) => Stream.value(DemoData.categories)),
  offersProvider.overrideWith((ref) => Stream.value(DemoData.offers)),
  favoriteIdsProvider.overrideWith((ref) => Stream.value(DemoData.favoriteIds)),
  menuFoodsProvider.overrideWith((ref) => Stream.value(_foods)),
  allFoodsProvider.overrideWith((ref) => Stream.value(_foods)),
  foodProvider.overrideWith((ref, id) => Stream.value(_foods.firstWhere((f) => f.id == id))),
  currentUserProvider.overrideWith((ref) => Stream.value(_user)),
  addressesProvider.overrideWith((ref) => Stream.value([_address])),
  myOrdersProvider.overrideWith((ref) => Stream.value(_orders)),
  orderProvider.overrideWith((ref, id) => Stream.value(_orders.firstWhere((o) => o.id == id))),
  adminOrdersProvider.overrideWith((ref, s) => Stream.value(_orders.where((o) => s == null || o.status == s).toList())),
  customersProvider.overrideWith((ref) => Stream.value([_user])),
  customerOrdersProvider.overrideWith((ref, uid) => Stream.value(_orders)),
  statsSummaryProvider.overrideWith(
    (ref) => Stream.value(
      const StatsSummary(
        totalOrders: 1234567,
        totalSales: 123456789012,
        totalCustomers: 987654,
        ordersByStatus: {'placed': 1234, 'preparing': 567, 'on_the_way': 89, 'delivered': 1200000, 'cancelled': 34567},
      ),
    ),
  ),
  todayStatsProvider.overrideWith((ref) => Stream.value(_busy(DemoData.days(1).first))),
  recentDaysProvider.overrideWith((ref, days) async => DemoData.days(days).map(_busy).toList()),
];

DailyStats _busy(DailyStats d) => DailyStats(
  dateKey: d.dateKey,
  orders: d.orders * 1000,
  sales: d.sales * 1000,
  items: [
    for (final i in d.items) ItemSales(foodId: i.foodId, name: _longDish, qty: i.qty * 1000, sales: i.sales * 1000),
  ],
);
