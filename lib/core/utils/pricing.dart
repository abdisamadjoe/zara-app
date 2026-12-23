import 'dart:math' as math;

import '../../models/food.dart';
import '../../models/offer.dart';
import '../../models/restaurant_settings.dart';

/// Mirrors functions/src/pricing.ts. The server result always wins.
abstract final class Pricing {
  /// Highest live offer percentage that covers this food, or 0. Offers with a code count only when [code] matches.
  static int offerPercent(Food food, Iterable<Offer> offers, {DateTime? at, String code = ''}) {
    var best = 0;
    for (final o in offers) {
      if ((o.code.isEmpty || o.code == code) && o.isLive(at) && o.appliesTo(food)) {
        best = math.max(best, o.discountPercent);
      }
    }
    return math.min(best, 90);
  }

  /// One unit with its size and extras, before offers. Null when the dish no longer comes that way.
  /// No size means the normal one.
  static int? unitPrice(Food food, {String size = '', Iterable<String> extras = const []}) {
    var price = food.basePrice;
    if (size.isNotEmpty) {
      final found = food.sizes.where((s) => s.name == size).firstOrNull;
      if (found == null) return null;
      price += found.adds;
    }
    for (final name in extras) {
      final found = food.extras.where((e) => e.name == name).firstOrNull;
      if (found == null) return null;
      price += found.adds;
    }
    return price;
  }

  static int percentOf(int price, int percent) => (price * percent / 100).round();

  /// What one normal unit costs after offers.
  static int finalUnitPrice(Food food, Iterable<Offer> offers) =>
      food.basePrice - percentOf(food.basePrice, offerPercent(food, offers));

  static bool freeDelivery(int foodTotal, RestaurantSettings s) =>
      s.freeDeliveryFrom > 0 && foodTotal >= s.freeDeliveryFrom;
}

class OrderTotals {
  const OrderTotals({required this.subtotal, required this.discount, required this.deliveryFee, this.serviceFee = 0});

  /// Delivery and service are charged once, and only when there is food to bring.
  factory OrderTotals.of({required int subtotal, required int discount, required RestaurantSettings settings}) {
    final free = subtotal == 0 || Pricing.freeDelivery(subtotal - discount, settings);
    return OrderTotals(
      subtotal: subtotal,
      discount: discount,
      deliveryFee: free ? 0 : settings.deliveryFee,
      serviceFee: subtotal == 0 ? 0 : settings.serviceFee,
    );
  }

  final int subtotal;
  final int discount;
  final int deliveryFee;
  final int serviceFee;

  /// What the food costs after offers. The minimum order and free delivery look at this.
  int get foodTotal => subtotal - discount;
  int get total => foodTotal + deliveryFee + serviceFee;
}
