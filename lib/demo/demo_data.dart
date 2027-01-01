import '../core/utils/pricing.dart';
import '../models/address.dart';
import '../models/app_user.dart';
import '../models/category.dart';
import '../models/food.dart';
import '../models/offer.dart';
import '../models/order.dart';
import '../models/restaurant_settings.dart';
import '../models/stats.dart';

/// Sample data for demo mode (lib/main_demo.dart). Photos: Unsplash, with the background removed by its image service.
abstract final class DemoData {
  /// [zoom] closes in on ([x], [y]), both from 0 to 1, for photos with more than the dish in them.
  static String _img(String id, {double zoom = 1, double x = 0.5, double y = 0.5}) =>
      'https://images.unsplash.com/photo-$id?w=800&bg-remove=true&fm=png'
      '${zoom == 1 ? '' : '&h=800&fit=crop&crop=focalpoint&fp-x=$x&fp-y=$y&fp-z=$zoom'}';

  static const _burger = '1571091718767-18b5b1457add';
  static const _pizza = '1628840042765-356cda07504e';
  static const _platter = '1653983194833-7a10838b12f4';

  static final now = DateTime.now();

  static const settings = RestaurantSettings(
    name: 'Zara Restaurant',
    phone: '+252612345678',
    openingHours: 'Every day, 10:00 to 23:30',
    isOpen: true,
    deliveryFee: 200,
    minOrder: 500,
    freeDeliveryFrom: 3050,
    serviceFee: 130,
    deliveryTime: '30-45 min',
    currency: 'USD',
    exists: true,
  );

  static final categories = [
    FoodCategory(id: 'burgers', name: 'Burgers', imageUrl: _img(_burger), sortOrder: 0),
    FoodCategory(id: 'pizza', name: 'Pizza', imageUrl: _img(_pizza), sortOrder: 1),
    FoodCategory(id: 'bowls', name: 'Salads', imageUrl: _img('1512621776951-a57141f2eefd'), sortOrder: 2),
    FoodCategory(id: 'snacks', name: 'Snacks', imageUrl: _img('1585109649139-366815a0d713'), sortOrder: 3),
    FoodCategory(id: 'rice', name: 'Grills', imageUrl: _img(_platter), sortOrder: 4),
    FoodCategory(id: 'desserts', name: 'Desserts', imageUrl: _img('1695234502937-dfde7a076b82'), sortOrder: 5),
    FoodCategory(
      id: 'drinks',
      name: 'Drinks',
      imageUrl: _img('1497534446932-c925b458314e', zoom: 1.25, x: 0.42, y: 0.62),
      sortOrder: 6,
    ),
  ];

  static const _pizzaSizes = [FoodOption('Regular'), FoodOption('Large', 250), FoodOption('Family', 500)];
  static const _burgerSizes = [FoodOption('Regular'), FoodOption('Large', 200), FoodOption('Extra Large', 400)];
  static const _burgerExtras = [
    FoodOption('Cheese', 100),
    FoodOption('Fried egg', 150),
    FoodOption('Extra patty', 200),
  ];
  static const _pizzaExtras = [FoodOption('Extra cheese', 150), FoodOption('Mushrooms', 100), FoodOption('Olives', 75)];

  static Food _f(
    String id,
    String name,
    String cat,
    int price,
    String img, {
    int? sale,
    bool popular = false,
    bool available = true,
    String? desc,
    double rating = 0,
    int kcal = 0,
    List<FoodOption> sizes = const [],
    List<FoodOption> extras = const [],
    (double, double, double)? crop,
  }) => Food(
    id: id,
    name: name,
    description: desc ?? '',
    price: price,
    discountPrice: sale,
    categoryId: cat,
    imageUrl: crop == null ? _img(img) : _img(img, zoom: crop.$1, x: crop.$2, y: crop.$3),
    isPopular: popular,
    isAvailable: available,
    rating: rating,
    calories: kcal,
    sizes: sizes,
    extras: extras,
  );

  static final foods = [
    _f(
      'zara',
      'Zara Burger',
      'burgers',
      820,
      _burger,
      popular: true,
      rating: 4.6,
      kcal: 640,
      sizes: _burgerSizes,
      extras: _burgerExtras,
      desc: 'Flame-grilled beef, melted cheese, crisp lettuce and house sauce.',
    ),
    _f(
      'pepperoni',
      'Pepperoni Pizza',
      'pizza',
      750,
      _pizza,
      popular: true,
      rating: 4.7,
      kcal: 890,
      sizes: _pizzaSizes,
      extras: _pizzaExtras,
      desc: 'Beef pepperoni and mozzarella on a slow-risen base.',
    ),
    _f(
      'fries',
      'French Fries',
      'snacks',
      300,
      '1585109649139-366815a0d713',
      rating: 4.4,
      kcal: 380,
      sizes: const [FoodOption('Regular'), FoodOption('Large', 150)],
      desc: 'Thin, salted and fried twice.',
    ),
    _f(
      'bariis',
      'Bariis Iskukaris with Lamb',
      'rice',
      950,
      '1631515243349-e0cb75fb8d3a',
      popular: true,
      rating: 4.9,
      kcal: 720,
      sizes: const [FoodOption('Regular'), FoodOption('To share', 700)],
      extras: const [FoodOption('Extra lamb', 350), FoodOption('Banana', 50)],
      desc: 'Fragrant spiced rice slow-cooked with tender lamb, raisins and toasted cashews. Served with green chilli sauce and a wedge of lime.',
    ),
    _f(
      'grill',
      'Zara Mixed Grill',
      'rice',
      1400,
      _platter,
      popular: true,
      desc: 'Grilled lamb, fries, salad and slaw on warm flatbread, with a wedge of lemon.',
    ),
    _f(
      'steak',
      'Steak & Fries',
      'rice',
      1350,
      '1600891964092-4316c288032e',
      sale: 1200,
      desc: 'Char-grilled sirloin with herb fries and pepper sauce.',
    ),
    _f(
      'ribs',
      'BBQ Beef Ribs',
      'rice',
      1500,
      '1544025162-d76694265947',
      desc: 'Slow-smoked ribs glazed in house barbecue sauce, with fresh tomato.',
    ),
    _f(
      'curry',
      'Creamy Chicken & Rice',
      'rice',
      1050,
      '1705991706295-4a506071cf34',
      desc: 'Creamy chicken over basmati rice.',
    ),
    _f(
      'prawns',
      'Prawn Stew',
      'rice',
      1300,
      '1559847844-5315695dadae',
      desc: 'Coastal-style prawn stew with rice and coriander.',
    ),
    _f(
      'double',
      'Double Burger',
      'burgers',
      850,
      '1568901346375-23c9450c58cd',
      sizes: _burgerSizes,
      extras: _burgerExtras,
      rating: 4.8,
      kcal: 780,
      desc: 'Two beef patties, pickles, onion and Zara sauce in a toasted brioche bun.',
    ),
    _f(
      'classic',
      'Stacked Cheeseburger',
      'burgers',
      650,
      '1599155253646-7989e08c05c1',
      sizes: _burgerSizes,
      extras: _burgerExtras,
      rating: 4.5,
      kcal: 560,
      desc: 'Two beef patties, two cheeses, lettuce, tomato and pickles.',
    ),
    _f(
      'tikka',
      'Chicken Tikka Pizza',
      'pizza',
      1100,
      '1734769484424-36b99dd84818',
      popular: true,
      sizes: _pizzaSizes,
      extras: _pizzaExtras,
      rating: 4.6,
      desc: 'Spiced chicken, red onion, peppers and fresh coriander on a crisp base.',
    ),
    _f(
      'margherita',
      'Garden Pizza',
      'pizza',
      900,
      '1655673654158-9f7285b7d1ea',
      sizes: _pizzaSizes,
      extras: _pizzaExtras,
      desc: 'Tomato, mozzarella, red onion, peppers and olives.',
    ),
    _f(
      'penne',
      'Penne Arrabbiata',
      'pizza',
      850,
      '1621996346565-e3dbc646d9a9',
      desc: 'Penne in a spicy garlic tomato sauce with parmesan.',
    ),
    _f(
      'powerbowl',
      'Chicken Power Bowl',
      'bowls',
      800,
      '1546069901-ba9599a7e63c',
      desc: 'Grilled chicken, egg, sweetcorn, red cabbage and greens.',
    ),
    _f(
      'garden',
      'Avocado Garden Bowl',
      'bowls',
      750,
      '1512621776951-a57141f2eefd',
      desc: 'Avocado, chickpeas, roasted sweet potato, tomato and radish.',
    ),
    _f(
      'beefsalad',
      'Thai Beef Salad',
      'bowls',
      900,
      '1504674900247-0877df9cc836',
      crop: (1.5, 0.5, 0.66),
      desc: 'Seared beef, chilli, lime, cashews and fresh herbs.',
    ),
    _f(
      'sambuusa',
      'Sambuusa (3 pcs)',
      'snacks',
      350,
      '1601050690294-397f3c324515',
      popular: true,
      rating: 4.7,
      desc: 'Crisp pastry triangles filled with spiced minced beef and onion. Served with green chilli.',
    ),
    _f(
      'chicken',
      'Crispy Fried Chicken',
      'snacks',
      750,
      '1626082927389-6cd097cdc6ec',
      desc: 'Four pieces of golden, crunchy chicken.',
    ),
    _f(
      'kebab',
      'Beef Kebab Plate',
      'snacks',
      600,
      '1644364935906-792b2245a2c0',
      desc: 'Spiced beef kebab with rice, grilled tomato and onion.',
    ),
    _f(
      'brownie',
      'Caramel Sundae',
      'desserts',
      600,
      '1695234502937-dfde7a076b82',
      desc: 'Vanilla ice cream, caramel, sprinkles and a chocolate biscuit.',
    ),
    _f(
      'pancakes',
      'Honey Pancakes',
      'desserts',
      550,
      '1567620905732-2d1ec7ab7445',
      crop: (1.7, 0.5, 0.8),
      desc: 'A stack of fluffy pancakes with honey and butter.',
    ),
    _f(
      'cooler',
      'Strawberry Lime Cooler',
      'drinks',
      300,
      '1497534446932-c925b458314e',
      crop: (1.25, 0.42, 0.62),
      rating: 4.8,
      desc: 'Fresh strawberries, lime and mint over ice.',
    ),
  ];

  static Food food(String id) => foods.firstWhere((f) => f.id == id);

  static final offers = [
    Offer(
      id: 'burgerweek',
      title: 'SPECIAL OFFER',
      subtitle: 'On the Double Burger',
      imageUrl: _img('1568901346375-23c9450c58cd'),
      discountPercent: 20,
      foodIds: const ['double'],
      startsAt: now.subtract(const Duration(days: 2)),
      endsAt: now.add(const Duration(days: 5)),
    ),
    Offer(
      id: 'welcome',
      title: 'Welcome code',
      subtitle: '',
      discountPercent: 15,
      code: 'ZARA15',
      startsAt: now.subtract(const Duration(days: 1)),
      endsAt: now.add(const Duration(days: 30)),
    ),
    Offer(
      id: 'ramadan',
      title: 'Iftar family platter',
      subtitle: '',
      discountPercent: 25,
      categoryId: 'rice',
      isActive: false,
      startsAt: now.subtract(const Duration(days: 300)),
      endsAt: now.subtract(const Duration(days: 270)),
    ),
  ];

  static final customer = customerWith('01');

  static AppUser customerWith(String avatar) => AppUser(
    uid: 'c1',
    name: 'Hodan Ali',
    phone: '+252615550101',
    email: 'customer@example.com',
    avatar: avatar,
    orderCount: 4,
    createdAt: now.subtract(const Duration(days: 64)),
  );

  static final admin = AppUser(
    uid: 'a1',
    name: 'Zahra Ahmed',
    phone: '+252612345678',
    email: 'admin@example.com',
    role: UserRole.admin,
  );

  static final customers = [
    customer,
    AppUser(
      uid: 'c2',
      name: 'Abdirahman Yusuf',
      phone: '+252617770202',
      email: '',
      orderCount: 31,
      createdAt: now.subtract(const Duration(days: 120)),
    ),
    AppUser(
      uid: 'c3',
      name: 'Faadumo Warsame',
      phone: '+252619990303',
      email: 'faadumo@example.com',
      orderCount: 7,
      createdAt: now.subtract(const Duration(days: 30)),
    ),
    AppUser(
      uid: 'c4',
      name: 'Mohamed Farah',
      phone: '+252613330404',
      email: '',
      orderCount: 4,
      createdAt: now.subtract(const Duration(days: 12)),
    ),
    AppUser(
      uid: 'c5',
      name: 'Ayaan Hassan',
      phone: '+252614440505',
      email: 'ayaan@example.com',
      orderCount: 2,
      isBlocked: true,
      createdAt: now.subtract(const Duration(days: 9)),
    ),
    AppUser(
      uid: 'c6',
      name: 'Liban Omar',
      phone: '+252618880606',
      email: '',
      orderCount: 1,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
  ];

  static final addresses = [
    const Address(
      id: 'home',
      label: 'Home',
      details: 'Taleex Street, Hodan, house 14',
      landmark: 'opposite Hodan mosque',
      isDefault: true,
    ),
    const Address(
      id: 'work',
      label: 'Work',
      details: 'KM4, Makka Al-Mukarama road, 2nd floor',
      landmark: 'above the pharmacy',
    ),
  ];

  static const favoriteIds = {'bariis', 'sambuusa', 'double', 'cooler'};

  /// Cart lines for the demo (foodId, qty).
  static const cart = [('zara', 1), ('pepperoni', 1), ('fries', 1)];

  /// How past orders were made: large with cheese where the dish allows it.
  static String _sizeOf(String id) => id == 'double' ? 'Large' : food(id).normalSize;
  static List<String> _extrasOf(String id) => id == 'double' ? const ['Cheese'] : const [];

  static AppOrder _order(
    String id,
    int number,
    AppUser who,
    List<(String, int)> lines,
    OrderStatus status,
    Duration ago, {
    String note = '',
    String cancelReason = '',
  }) {
    final created = now.subtract(ago);
    final items = [
      for (final (fid, qty) in lines)
        OrderItem(
          foodId: fid,
          name: food(fid).name,
          price: Pricing.unitPrice(food(fid), size: _sizeOf(fid), extras: _extrasOf(fid))!,
          size: _sizeOf(fid),
          extras: _extrasOf(fid),
          qty: qty,
          imageUrl: food(fid).imageUrl,
        ),
    ];
    final subtotal = items.fold<int>(0, (s, i) => s + i.lineTotal);
    final discount = items.fold<int>(
      0,
      (s, i) => s + Pricing.percentOf(i.price, Pricing.offerPercent(food(i.foodId), offers, at: created)) * i.qty,
    );
    final totals = OrderTotals.of(subtotal: subtotal, discount: discount, settings: settings);
    final history = <StatusEntry>[StatusEntry(OrderStatus.placed, created)];
    var t = created;
    for (final s in OrderStatus.flow.skip(1)) {
      if (status == OrderStatus.cancelled) break;
      if (OrderStatus.flow.indexOf(s) > OrderStatus.flow.indexOf(status)) break;
      t = t.add(const Duration(minutes: 9));
      history.add(StatusEntry(s, t));
    }
    if (status == OrderStatus.cancelled) {
      history.add(
        StatusEntry(
          OrderStatus.cancelled,
          created.add(ago > const Duration(minutes: 4) ? const Duration(minutes: 4) : ago),
        ),
      );
    }
    return AppOrder(
      id: id,
      orderNumber: 1000 + summary.totalOrders - (1032 - number),
      userId: who.uid,
      customerName: who.name,
      customerPhone: who.phone,
      address: addresses.first,
      items: items,
      subtotal: subtotal,
      deliveryFee: totals.deliveryFee,
      serviceFee: totals.serviceFee,
      discount: discount,
      total: totals.total,
      paymentMethod: 'cash',
      status: status,
      statusHistory: history,
      note: note,
      cancelReason: cancelReason,
      createdAt: created,
    );
  }

  static final orders = [
    _order(
      'o1032',
      1032,
      customers[3],
      [('grill', 1), ('cooler', 2)],
      OrderStatus.placed,
      const Duration(minutes: 2),
      note: 'Extra chilli sauce please',
    ),
    _order(
      'o1031',
      1031,
      customers[1],
      [('double', 2), ('chicken', 1)],
      OrderStatus.placed,
      const Duration(minutes: 6),
    ),
    _order(
      'o1030',
      1030,
      customer,
      [('bariis', 2), ('sambuusa', 1), ('cooler', 1)],
      OrderStatus.onTheWay,
      const Duration(minutes: 24),
      note: 'Please call when you arrive',
    ),
    _order(
      'o1029',
      1029,
      customers[2],
      [('tikka', 1), ('penne', 1)],
      OrderStatus.preparing,
      const Duration(minutes: 15),
    ),
    _order('o1028', 1028, customers[5], [('powerbowl', 1)], OrderStatus.preparing, const Duration(minutes: 19)),
    _order('o1027', 1027, customers[1], [('ribs', 1), ('brownie', 2)], OrderStatus.delivered, const Duration(hours: 2)),
    _order('o1021', 1021, customer, [('double', 1), ('cooler', 1)], OrderStatus.delivered, const Duration(days: 3)),
    _order('o1015', 1015, customer, [('grill', 1), ('kebab', 1)], OrderStatus.delivered, const Duration(days: 9)),
    _order(
      'o1012',
      1012,
      customer,
      [('margherita', 1)],
      OrderStatus.cancelled,
      const Duration(days: 12),
      cancelReason: AppOrder.byCustomer,
    ),
  ];

  /// One the restaurant could not take. In no list, only on its own page.
  static final refused = _order(
    'refused',
    1032,
    customer,
    [('grill', 1), ('cooler', 1)],
    OrderStatus.cancelled,
    const Duration(minutes: 1),
    cancelReason: 'The restaurant is closed right now.',
  );

  static AppOrder? order(String id) => [...orders, refused].where((o) => o.id == id).firstOrNull;

  static List<AppOrder> ordersFor(String uid) => orders.where((o) => o.userId == uid).toList();

  /// Everything since the restaurant opened, added up from [days] so the pages agree with each other.
  static final summary = () {
    final all = days(historyDays);
    final orders = all.fold(0, (s, d) => s + d.orders);
    const placed = 2, preparing = 2, onTheWay = 1;
    final cancelled = (orders * 0.03).round();
    return StatsSummary(
      totalOrders: orders,
      totalSales: all.fold(0, (s, d) => s + d.sales),
      totalCustomers: 486,
      ordersByStatus: {
        'placed': placed,
        'preparing': preparing,
        'on_the_way': onTheWay,
        'cancelled': cancelled,
        'delivered': orders - placed - preparing - onTheWay - cancelled,
      },
    );
  }();

  static const historyDays = 186;

  /// Deterministic daily history: busier on Thursdays and Fridays, growing slowly.
  static List<DailyStats> days(int count) {
    final today = DateTime(now.year, now.month, now.day);
    // Average number of each dish per order.
    const perOrder = {
      'bariis': 0.34,
      'sambuusa': 0.31,
      'double': 0.24,
      'cooler': 0.22,
      'grill': 0.18,
      'tikka': 0.15,
      'chicken': 0.12,
      'curry': 0.09,
    };
    return [
      for (var i = count - 1; i >= 0; i--)
        () {
          final d = DateTime(today.year, today.month, today.day - i);
          final busy = d.weekday == DateTime.friday || d.weekday == DateTime.thursday;
          final base = 32 - (i * 0.08).round() + ((d.day * 7 + d.month * 3) % 9);
          final orders = busy ? (base * 1.45).round() : base;
          final items = [
            for (final MapEntry(key: id, value: rate) in perOrder.entries)
              () {
                final qty = (orders * rate).round() + d.day % 2;
                return ItemSales(foodId: id, name: food(id).name, qty: qty, sales: qty * food(id).basePrice);
              }(),
          ];
          return DailyStats(
            dateKey: '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}',
            orders: orders,
            sales: items.fold(0, (s, i) => s + i.sales) + orders * settings.deliveryFee,
            items: items,
          );
        }(),
    ];
  }
}
