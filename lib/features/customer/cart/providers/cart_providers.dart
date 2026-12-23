import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/utils/pricing.dart';
import '../../../../models/cart_item.dart';
import '../../../../models/food.dart';
import '../../../../models/offer.dart';
import '../../../../models/restaurant_settings.dart';
import '../../../../services/service_providers.dart';

const cartKey = 'cart_v1';
const promoKey = 'promo_v1';

/// The cart lives on the device (SharedPreferences), so it survives restarts.
class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    final raw = ref.read(sharedPrefsProvider).getString(cartKey);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List).map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return const [];
    }
  }

  void _save(List<CartItem> items) {
    state = items;
    ref.read(sharedPrefsProvider).setString(cartKey, jsonEncode(items.map((i) => i.toJson()).toList()));
  }

  int quantityOf(String foodId) => state.where((i) => i.foodId == foodId).fold(0, (s, i) => s + i.qty);

  /// Same dish, same choices: one line. Anything else starts its own.
  void add(Food food, {int qty = 1, String? size, List<String> extras = const []}) {
    final line = CartItem(
      foodId: food.id,
      name: food.name,
      unitPrice: Pricing.unitPrice(food, size: size ?? '', extras: extras) ?? food.basePrice,
      qty: qty,
      size: size ?? food.normalSize,
      extras: extras,
      imageUrl: food.imageUrl,
    );
    final items = [...state];
    final index = items.indexWhere((i) => i.key == line.key);
    if (index >= 0) {
      items[index] = line.copyWith(qty: (items[index].qty + qty).clamp(1, 99));
    } else {
      items.add(line);
    }
    _save(items);
  }

  void setQty(String key, int qty) {
    if (qty <= 0) return remove(key);
    _save([for (final i in state) i.key == key ? i.copyWith(qty: qty.clamp(1, 99)) : i]);
  }

  void remove(String key) => _save(state.where((i) => i.key != key).toList());

  void clear() {
    _save(const []);
    ref.read(promoCodeProvider.notifier).clear();
  }
}

/// The promo code the customer applied to this cart, or empty.
class PromoCodeNotifier extends Notifier<String> {
  @override
  String build() => ref.read(sharedPrefsProvider).getString(promoKey) ?? '';

  void _save(String code) {
    state = code;
    ref.read(sharedPrefsProvider).setString(promoKey, code);
  }

  void clear() => _save('');

  void use(String code) => _save(code);
}

final promoCodeProvider = NotifierProvider<PromoCodeNotifier, String>(PromoCodeNotifier.new);

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

final cartCountProvider = Provider<int>((ref) => ref.watch(cartProvider).fold(0, (s, i) => s + i.qty));

class PricedLine {
  const PricedLine({required this.item, required this.food, required this.unitPrice, required this.unitDiscount});
  final CartItem item;

  /// Null when the dish was removed from the menu, or no longer comes with these choices.
  final Food? food;

  /// With its size and extras, before offers.
  final int unitPrice;
  final int unitDiscount;

  bool get available => food != null;
  int get finalUnit => unitPrice - unitDiscount;
  int get lineTotal => finalUnit * item.qty;
}

class CartPricing {
  const CartPricing({
    required this.lines,
    required this.totals,
    required this.ready,
    required this.settings,
    this.promoCode = '',
  });
  final List<PricedLine> lines;
  final OrderTotals totals;
  final RestaurantSettings settings;

  /// The applied code, once it is known to be running. Empty when it has ended.
  final String promoCode;

  /// False until the live menu has loaded; prices may be stale until then.
  final bool ready;

  List<PricedLine> get availableLines => lines.where((l) => l.available).toList();
  bool get hasUnavailable => lines.any((l) => !l.available);

  /// Cents of food still needed for free delivery: 0 once reached, null when the restaurant does not offer it.
  int? get toFreeDelivery => settings.freeDeliveryFrom <= 0 || settings.deliveryFee <= 0
      ? null
      : math.max(0, settings.freeDeliveryFrom - totals.foodTotal);
}

/// Applies a typed code to the cart, or says why it cannot be used.
String? applyPromoCode(WidgetRef ref, String typed) {
  final code = Offer.cleanCode(typed);
  if (code.isEmpty) return 'Type a code first';
  final offers = ref.read(liveOffersProvider);
  if (!offers.any((o) => o.code == code)) return 'This code is not valid';
  int total(String code) => priceCart(
    cart: ref.read(cartProvider),
    foods: ref.read(visibleFoodsProvider).value,
    offers: offers,
    settings: ref.read(settingsProvider).value,
    code: code,
  ).totals.total;
  if (total(code) >= total('')) return 'This code does not lower the price of this cart';
  ref.read(promoCodeProvider.notifier).use(code);
  return null;
}

final cartPricingProvider = Provider<CartPricing>(
  (ref) => priceCart(
    cart: ref.watch(cartProvider),
    foods: ref.watch(visibleFoodsProvider).value,
    offers: ref.watch(liveOffersProvider),
    settings: ref.watch(settingsProvider).value,
    code: ref.watch(promoCodeProvider),
  ),
);

/// Re-prices the cart from the live menu, offers and fees, the same way the server will.
/// [foods] is null until the menu has loaded.
CartPricing priceCart({
  required List<CartItem> cart,
  required List<Food>? foods,
  required List<Offer> offers,
  required RestaurantSettings? settings,
  required String code,
}) {
  final running = offers.any((o) => o.code == code) ? code : '';
  final byId = {for (final f in foods ?? const <Food>[]) f.id: f};
  final ready = foods != null;

  var subtotal = 0, discount = 0;
  final lines = <PricedLine>[];
  for (final item in cart) {
    final food = byId[item.foodId];
    final unit = food == null ? null : Pricing.unitPrice(food, size: item.size, extras: item.extras);
    if (food == null || unit == null) {
      lines.add(
        PricedLine(item: item, food: ready ? null : _placeholder(item), unitPrice: item.unitPrice, unitDiscount: 0),
      );
      if (!ready) subtotal += item.unitPrice * item.qty;
      continue;
    }
    final off = Pricing.percentOf(unit, Pricing.offerPercent(food, offers, code: running));
    lines.add(PricedLine(item: item, food: food, unitPrice: unit, unitDiscount: off));
    subtotal += unit * item.qty;
    discount += off * item.qty;
  }
  final rules = settings ?? const RestaurantSettings();
  return CartPricing(
    lines: lines,
    ready: ready,
    settings: rules,
    promoCode: running,
    totals: OrderTotals.of(subtotal: subtotal, discount: discount, settings: rules),
  );
}

Food _placeholder(CartItem i) =>
    Food(id: i.foodId, name: i.name, description: '', price: i.unitPrice, categoryId: '', imageUrl: i.imageUrl);
