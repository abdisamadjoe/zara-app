import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/order.dart';
import '../../../../services/service_providers.dart';
import '../../../auth/providers/auth_providers.dart';

final myOrdersProvider = StreamProvider<List<AppOrder>>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(orderRepositoryProvider).watchUserOrders(uid);
});

final orderProvider = StreamProvider.family<AppOrder?, String>(
  (ref, id) => ref.watch(orderRepositoryProvider).watchOrder(id),
);
