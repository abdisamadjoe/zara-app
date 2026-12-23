import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/address.dart';
import '../../../../services/service_providers.dart';
import '../../../auth/providers/auth_providers.dart';

final favoriteIdsProvider = StreamProvider<Set<String>>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(const {});
  return ref.watch(userRepositoryProvider).watchFavoriteIds(uid);
});

final addressesProvider = StreamProvider<List<Address>>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(userRepositoryProvider).watchAddresses(uid);
});

/// Saves or clears one favorite for the signed-in customer.
final setFavoriteProvider = Provider<Future<void> Function(String foodId, bool on)>((ref) {
  return (foodId, on) async {
    final uid = ref.read(uidProvider);
    if (uid != null) await ref.read(userRepositoryProvider).setFavorite(uid, foodId, on);
  };
});

/// Saves the portrait the signed-in customer chose. Empty goes back to their initials.
final setAvatarProvider = Provider<Future<void> Function(String avatar)>((ref) {
  return (avatar) async {
    final uid = ref.read(uidProvider);
    if (uid != null) await ref.read(userRepositoryProvider).setAvatar(uid, avatar);
  };
});

Future<void> toggleFavorite(WidgetRef ref, String foodId) {
  final isFav = ref.read(favoriteIdsProvider).value?.contains(foodId) ?? false;
  return ref.read(setFavoriteProvider)(foodId, !isFav);
}
