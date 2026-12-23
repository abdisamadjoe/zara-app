import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/category.dart';
import '../../models/food.dart';
import '../../models/offer.dart';
import '../../models/restaurant_settings.dart';
import '../../services/service_providers.dart';
import '../utils/money.dart';

final settingsProvider = StreamProvider<RestaurantSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).watch().map((s) {
    Money.setCurrency(s.currency);
    return s;
  });
});

final categoriesProvider = StreamProvider<List<FoodCategory>>(
  (ref) => ref.watch(menuRepositoryProvider).watchCategories(),
);

final activeCategoriesProvider = Provider<AsyncValue<List<FoodCategory>>>(
  (ref) => ref.watch(categoriesProvider).whenData((l) => l.where((c) => c.isActive).toList()),
);

/// Foods customers can order (available, in an active category).
final menuFoodsProvider = StreamProvider<List<Food>>((ref) => ref.watch(menuRepositoryProvider).watchAvailableFoods());

final visibleFoodsProvider = Provider<AsyncValue<List<Food>>>((ref) {
  final foods = ref.watch(menuFoodsProvider);
  final cats = ref.watch(activeCategoriesProvider);
  if (!foods.hasValue || !cats.hasValue) {
    if (foods.hasError) return AsyncValue.error(foods.error!, foods.stackTrace ?? StackTrace.current);
    if (cats.hasError) return AsyncValue.error(cats.error!, cats.stackTrace ?? StackTrace.current);
    return const AsyncValue.loading();
  }
  final activeIds = cats.requireValue.map((c) => c.id).toSet();
  return AsyncValue.data(foods.requireValue.where((f) => activeIds.contains(f.categoryId)).toList());
});

final allFoodsProvider = StreamProvider<List<Food>>((ref) => ref.watch(menuRepositoryProvider).watchAllFoods());

final foodProvider = StreamProvider.family<Food?, String>((ref, id) => ref.watch(menuRepositoryProvider).watchFood(id));

final offersProvider = StreamProvider<List<Offer>>((ref) => ref.watch(menuRepositoryProvider).watchOffers());

/// Offers running right now. Used for pricing and the home banner.
final liveOffersProvider = Provider<List<Offer>>((ref) {
  final all = ref.watch(offersProvider).value ?? const [];
  final now = DateTime.now();
  return all.where((o) => o.isLive(now)).toList();
});
