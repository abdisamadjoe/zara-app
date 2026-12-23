import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/catalog_providers.dart';
import '../../../core/utils/pricing.dart';
import '../../../core/widgets/dish_card.dart';
import '../../../core/widgets/feedback.dart';
import '../../../models/food.dart';
import '../../../models/order.dart';
import '../cart/providers/cart_providers.dart';
import '../profile/providers/profile_providers.dart';

/// Puts a past order back in the cart at today's prices, then opens the cart.
void orderAgain(BuildContext context, WidgetRef ref, AppOrder order) {
  final menu = {for (final f in ref.read(visibleFoodsProvider).value ?? const <Food>[]) f.id: f};
  final cart = ref.read(cartProvider.notifier);
  final missing = <String>[];
  for (final item in order.items) {
    final food = menu[item.foodId];
    // Gone from the menu, or no longer made in this size or with these extras.
    if (food == null || Pricing.unitPrice(food, size: item.size, extras: item.extras) == null) {
      missing.add(item.name);
    } else {
      cart.add(food, qty: item.qty, size: item.size.isEmpty ? null : item.size, extras: item.extras);
    }
  }
  if (missing.length == order.items.length) {
    showSnack(context, 'These dishes are not on the menu right now', error: true);
    return;
  }
  if (missing.isNotEmpty) showSnack(context, 'Not on the menu right now: ${missing.join(', ')}');
  context.push('/cart');
}

/// A [DishCard] wired to the cart, live offers and favorites.
class LiveDishCard extends ConsumerWidget {
  const LiveDishCard({super.key, required this.food});
  final Food food;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offers = ref.watch(liveOffersProvider);
    final inCart = ref.watch(
      cartProvider.select((c) => c.where((i) => i.foodId == food.id).fold(0, (s, i) => s + i.qty)),
    );
    return DishCard(
      food: food,
      finalPrice: Pricing.finalUnitPrice(food, offers),
      inCart: inCart,
      favorite: ref.watch(favoriteIdsProvider.select((v) => v.value?.contains(food.id) ?? false)),
      onTap: () => context.push('/food/${food.id}'),
      onAdd: () => ref.read(cartProvider.notifier).add(food),
      onFavorite: () => attempt(context, () => toggleFavorite(ref, food.id)),
    );
  }
}
