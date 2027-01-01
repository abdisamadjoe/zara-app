import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../core/utils/dates.dart';
import '../core/utils/money.dart';
import '../core/utils/pricing.dart';
import '../models/address.dart';
import '../models/app_user.dart';
import '../models/category.dart';
import '../models/food.dart';
import '../models/offer.dart';
import '../models/order.dart';
import '../models/restaurant_settings.dart';
import '../models/stats.dart';
import '../services/menu_repository.dart';
import '../services/order_repository.dart';
import '../services/settings_repository.dart';
import '../services/storage_service.dart';
import '../services/user_repository.dart';
import 'demo_data.dart';
import 'local_db.dart';

/// The repositories of lib/services on [LocalDb], and what the Cloud Functions do after each write.

class LocalMenuRepository implements MenuRepository {
  LocalMenuRepository(this._db);
  final LocalDb _db;

  List<FoodCategory> get _categories =>
      _db.all('categories').map(FoodCategory.fromDoc).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  List<Food> get _foods =>
      _db.all('foods').map(Food.fromDoc).toList()..sort((a, b) => a.name.compareTo(b.name));

  @override
  Stream<List<FoodCategory>> watchCategories() => _db.watch(() => _categories);

  @override
  Future<void> saveCategory(FoodCategory c) => c.id.isEmpty
      ? _db.write({
          ('categories', _db.newId()): {...c.toMap(), 'sortOrder': _categories.length},
        })
      : _db.write({('categories', c.id): c.toMap()});

  @override
  Future<void> reorderCategories(List<FoodCategory> ordered) => _db.write({
    for (final (i, c) in ordered.indexed) ('categories', c.id): {'sortOrder': i},
  });

  @override
  Future<void> deleteCategory(String id) async {
    if (_foods.any((f) => f.categoryId == id)) throw Exception('Move or delete the foods in this category first.');
    await _db.write({('categories', id): null});
  }

  @override
  Stream<List<Food>> watchAllFoods() => _db.watch(() => _foods);

  @override
  Stream<List<Food>> watchAvailableFoods() => _db.watch(() => _foods.where((f) => f.isAvailable).toList());

  @override
  Stream<Food?> watchFood(String id) =>
      _db.watch(() => _db.has('foods', id) ? Food.fromDoc(_db.doc('foods', id)) : null);

  @override
  Future<void> saveFood(Food f) => f.id.isEmpty
      ? _db.write({
          ('foods', _db.newId()): {...f.toMap(), 'createdAt': DateTime.now()},
        })
      : _db.write({('foods', f.id): f.toMap()});

  @override
  Future<void> setFoodAvailable(String id, bool available) => _db.write({
    ('foods', id): {'isAvailable': available},
  });

  @override
  Future<void> deleteFood(String id) => _db.write({('foods', id): null});

  @override
  Stream<List<Offer>> watchOffers() => _db.watch(
    () => _db.all('offers').map(Offer.fromDoc).toList()..sort((a, b) => b.endsAt.compareTo(a.endsAt)),
  );

  @override
  Future<void> saveOffer(Offer o) => _db.write({('offers', o.id.isEmpty ? _db.newId() : o.id): o.toMap()});

  @override
  Future<void> deleteOffer(String id) => _db.write({('offers', id): null});
}

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._db);
  final LocalDb _db;

  @override
  Stream<RestaurantSettings> watch() => _db.watch(() => RestaurantSettings.fromDoc(_db.doc('settings', 'restaurant')));

  @override
  Future<void> save(RestaurantSettings s) => _db.write({('settings', 'restaurant'): s.toMap()});

  @override
  Future<void> setOpen(bool open) => _db.write({
    ('settings', 'restaurant'): {'isOpen': open},
  });
}

class LocalUserRepository implements UserRepository {
  LocalUserRepository(this._db);
  final LocalDb _db;

  Future<void> _update(String uid, Json fields) => _db.write({('users', uid): fields});

  @override
  Stream<AppUser?> watchUser(String uid) =>
      _db.watch(() => _db.has('users', uid) ? AppUser.fromDoc(_db.doc('users', uid)) : null);

  @override
  Future<void> updateProfile(String uid, {required String name, required String phone, required String email}) =>
      _update(uid, {'name': name.trim(), 'phone': phone.trim(), 'email': email.trim()});

  @override
  Future<void> setAvatar(String uid, String avatar) => _update(uid, {'avatar': avatar});

  @override
  Future<void> setBlocked(String uid, bool blocked) => _update(uid, {'isBlocked': blocked});

  List<Address> _addresses(String uid) => _db.all(LocalDb.addressesOf(uid)).map(Address.fromDoc).toList()
    ..sort((a, b) => (b.isDefault ? 1 : 0) - (a.isDefault ? 1 : 0));

  @override
  Stream<List<Address>> watchAddresses(String uid) => _db.watch(() => _addresses(uid));

  @override
  Future<String> saveAddress(String uid, Address address) async {
    final table = LocalDb.addressesOf(uid);
    final existing = _addresses(uid);
    final id = address.id.isEmpty ? _db.newId() : address.id;
    final makeDefault = address.isDefault || existing.isEmpty;
    await _db.write({
      if (makeDefault)
        for (final a in existing)
          if (a.isDefault && a.id != id) (table, a.id): {'isDefault': false},
      (table, id): {...address.toMap(), 'isDefault': makeDefault},
    });
    return id;
  }

  @override
  Future<void> deleteAddress(String uid, String id) => _db.write({(LocalDb.addressesOf(uid), id): null});

  @override
  Stream<Set<String>> watchFavoriteIds(String uid) =>
      _db.watch(() => {for (final d in _db.all(LocalDb.favoritesOf(uid))) d.id});

  @override
  Future<void> setFavorite(String uid, String foodId, bool favorite) =>
      _db.write({(LocalDb.favoritesOf(uid), foodId): favorite ? const {} : null});

  @override
  Stream<List<AppUser>> watchCustomers() => _db.watch(
    () => _db.all('users').map(AppUser.fromDoc).where((u) => !u.isAdmin).toList()
      ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0))),
  );

  /// Creating accounts and push tokens are not part of the demo.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class LocalOrderRepository implements OrderRepository {
  LocalOrderRepository(this._db);
  final LocalDb _db;

  List<AppOrder> get _orders => _db.all('orders').map(AppOrder.fromDoc).toList()
    ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));

  /// Prices the order from the menu and refuses it for the same reasons as onOrderCreated in functions/src/index.ts.
  @override
  Future<String> placeOrder({
    required String userId,
    required String customerName,
    required String customerPhone,
    required Address address,
    required List<OrderItem> items,
    required int subtotal,
    required int discount,
    required int deliveryFee,
    required int serviceFee,
    required String promoCode,
    required String paymentMethod,
    required String note,
  }) async {
    final settings = RestaurantSettings.fromDoc(_db.doc('settings', 'restaurant'));
    final user = AppUser.fromDoc(_db.doc('users', userId));
    final offers = _db.all('offers').map(Offer.fromDoc).toList();
    final now = DateTime.now();

    String? reason;
    if (!settings.isOpen) {
      reason = 'The restaurant is closed right now.';
    } else if (user.isBlocked) {
      reason = 'This account cannot place orders.';
    } else if (items.isEmpty) {
      reason = 'The order had no items.';
    }

    final priced = <OrderItem>[];
    var foodTotal = 0, off = 0;
    for (final i in items) {
      final food = _db.has('foods', i.foodId) ? Food.fromDoc(_db.doc('foods', i.foodId)) : null;
      if (food == null || !food.isAvailable) {
        reason ??= '${food?.name ?? i.name} is no longer available.';
        continue;
      }
      final unit = Pricing.unitPrice(food, size: i.size, extras: i.extras);
      if (unit == null) {
        reason ??= '${food.name} no longer comes the way you chose it. Please order it again.';
        continue;
      }
      foodTotal += unit * i.qty;
      off += Pricing.percentOf(unit, Pricing.offerPercent(food, offers, at: now, code: promoCode)) * i.qty;
      priced.add(
        OrderItem(
          foodId: food.id,
          name: food.name,
          price: unit,
          qty: i.qty,
          size: i.size,
          extras: i.extras,
          imageUrl: food.imageUrl,
        ),
      );
    }
    final totals = OrderTotals.of(subtotal: foodTotal, discount: off, settings: settings);
    if (settings.minOrder > 0 && totals.foodTotal < settings.minOrder) {
      reason ??= 'The minimum order is ${Money.format(settings.minOrder)}.';
    }

    final id = _db.newId();
    final last = _orders.fold(0, (top, o) => (o.orderNumber ?? 0) > top ? o.orderNumber! : top);
    await _db.write({
      ('orders', id): {
        'orderNumber': last + 1,
        'userId': userId,
        'customerName': customerName.trim(),
        'customerPhone': customerPhone.trim(),
        'address': address.toOrderMap(),
        'items': [for (final i in priced) i.toMap()],
        'subtotal': totals.subtotal,
        'discount': totals.discount,
        'deliveryFee': totals.deliveryFee,
        'serviceFee': totals.serviceFee,
        'promoCode': promoCode,
        'total': totals.total,
        'paymentMethod': paymentMethod,
        'status': (reason == null ? OrderStatus.placed : OrderStatus.cancelled).value,
        'statusHistory': [
          {'status': OrderStatus.placed.value, 'at': now},
          if (reason != null) {'status': OrderStatus.cancelled.value, 'at': now},
        ],
        'note': note.trim(),
        'cancelReason': reason ?? '',
        'createdAt': now,
      },
      ('users', userId): {'orderCount': user.orderCount + 1},
    });
    return id;
  }

  @override
  Stream<AppOrder?> watchOrder(String id) => _db.watch(
    () => _db.has('orders', id)
        ? AppOrder.fromDoc(_db.doc('orders', id))
        : (id == DemoData.refused.id ? DemoData.refused : null),
  );

  @override
  Stream<List<AppOrder>> watchUserOrders(String uid) =>
      _db.watch(() => _orders.where((o) => o.userId == uid).toList());

  @override
  Stream<List<AppOrder>> watchCustomerOrders(String uid) => watchUserOrders(uid);

  @override
  Stream<List<AppOrder>> watchOrders({OrderStatus? status, int limit = 100}) =>
      _db.watch(() => _orders.where((o) => status == null || o.status == status).take(limit).toList());

  @override
  Future<void> cancelByCustomer(String id) async {
    if (!AppOrder.fromDoc(_db.doc('orders', id)).canCustomerCancel) {
      throw Exception('The kitchen has started, so this order can no longer be cancelled.');
    }
    await setStatus(id, OrderStatus.cancelled, reason: AppOrder.byCustomer);
  }

  @override
  Future<void> setStatus(String id, OrderStatus status, {String? reason}) {
    final history = _db.doc('orders', id).data()?['statusHistory'] as List? ?? const [];
    return _db.write({
      ('orders', id): {
        'status': status.value,
        'cancelReason': ?reason,
        'statusHistory': [
          ...history,
          {'status': status.value, 'at': DateTime.now()},
        ],
      },
    });
  }
}

/// The sample history plus what was done in the demo: orders count when placed, sales when delivered.
class LocalStatsRepository implements StatsRepository {
  LocalStatsRepository(this._db);
  final LocalDb _db;

  static final _sampleStatus = {for (final o in DemoData.orders) o.id: o.status};

  List<AppOrder> get _orders => _db.all('orders').map(AppOrder.fromDoc).toList();
  static bool _isNew(AppOrder o) => !_sampleStatus.containsKey(o.id);
  static bool _newlyDelivered(AppOrder o) =>
      o.status == OrderStatus.delivered && _sampleStatus[o.id] != OrderStatus.delivered;

  StatsSummary _summary() {
    final base = DemoData.summary;
    final byStatus = {...base.ordersByStatus};
    void count(OrderStatus? s, int n) {
      if (s != null) byStatus[s.value] = (byStatus[s.value] ?? 0) + n;
    }

    final orders = _orders;
    for (final o in orders) {
      count(_sampleStatus[o.id], -1);
      count(o.status, 1);
    }
    return StatsSummary(
      totalOrders: base.totalOrders + orders.where(_isNew).length,
      totalSales: base.totalSales + orders.where(_newlyDelivered).fold(0, (s, o) => s + o.total),
      totalCustomers: base.totalCustomers,
      ordersByStatus: byStatus,
    );
  }

  DailyStats _day(DailyStats base, List<AppOrder> orders) {
    bool on(DateTime? at) => at != null && Dates.dayKey(at) == base.dateKey;
    final delivered = orders.where((o) => _newlyDelivered(o) && on(o.timeOf(OrderStatus.delivered))).toList();
    final items = {for (final i in base.items) i.foodId: i};
    for (final line in delivered.expand((o) => o.items)) {
      final sold = items[line.foodId];
      items[line.foodId] = ItemSales(
        foodId: line.foodId,
        name: line.name,
        qty: (sold?.qty ?? 0) + line.qty,
        sales: (sold?.sales ?? 0) + line.lineTotal,
      );
    }
    return DailyStats(
      dateKey: base.dateKey,
      orders: base.orders + orders.where((o) => _isNew(o) && on(o.createdAt)).length,
      sales: base.sales + delivered.fold(0, (s, o) => s + o.total),
      items: items.values.toList(),
    );
  }

  /// The last [count] days, oldest first.
  List<DailyStats> days(int count) {
    final orders = _orders;
    return [for (final d in DemoData.days(count)) _day(d, orders)];
  }

  @override
  Stream<StatsSummary> watchSummary() => _db.watch(_summary);

  @override
  Stream<DailyStats> watchDay(String key) => _db.watch(
    () => days(1).firstWhere((d) => d.dateKey == key, orElse: () => DailyStats(dateKey: key)),
  );

  @override
  Future<List<DailyStats>> dailyRange(String fromKey, String toKey) async => [
    for (final d in days(DemoData.historyDays))
      if (d.dateKey.compareTo(fromKey) >= 0 && d.dateKey.compareTo(toKey) <= 0) d,
  ];
}

/// Photos the admin picks are copied into the app's own folder.
class LocalStorageService implements StorageService {
  final _picker = ImagePicker();

  @override
  Future<XFile?> pickImage() =>
      _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, maxHeight: 1600, imageQuality: 82);

  @override
  Future<String> uploadImage(String folder, XFile file) async {
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/$folder');
    await dir.create(recursive: true);
    final dot = file.path.lastIndexOf('.');
    final ext = dot < 0 ? '.jpg' : file.path.substring(dot);
    final copy = await File(file.path).copy('${dir.path}/${DateTime.now().millisecondsSinceEpoch}$ext');
    return copy.uri.toString();
  }
}

/// The one function the app calls itself: making a customer staff.
class LocalFunctions implements FirebaseFunctions {
  LocalFunctions(this._db);
  final LocalDb _db;

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) => _SetAdminRole(_db);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SetAdminRole implements HttpsCallable {
  _SetAdminRole(this._db);
  final LocalDb _db;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    final {'uid': String uid, 'admin': bool admin} = parameters as Map;
    // Otherwise nobody could log in to the customer side any more.
    if (uid == DemoData.customer.uid) throw Exception('The demo customer has to stay a customer. Try another one.');
    await _db.write({
      ('users', uid): {'role': (admin ? UserRole.admin : UserRole.customer).name},
    });
    return _Done<T>();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Done<T> implements HttpsCallableResult<T> {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
