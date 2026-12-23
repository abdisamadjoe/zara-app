import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/dates.dart';
import '../../../models/app_user.dart';
import '../../../models/order.dart';
import '../../../models/stats.dart';
import '../../../services/service_providers.dart';

/// Live orders for the admin, optionally filtered by status (null = all).
final adminOrdersProvider = StreamProvider.family<List<AppOrder>, OrderStatus?>(
  (ref, status) => ref.watch(orderRepositoryProvider).watchOrders(status: status),
);

final statsSummaryProvider = StreamProvider<StatsSummary>((ref) => ref.watch(statsRepositoryProvider).watchSummary());

final todayStatsProvider = StreamProvider<DailyStats>(
  (ref) => ref.watch(statsRepositoryProvider).watchDay(Dates.dayKey(DateTime.now())),
);

/// The last [days] days, oldest first, with empty days filled in.
final recentDaysProvider = FutureProvider.family<List<DailyStats>, int>((ref, days) async {
  final now = DateTime.now();
  final from = DateTime(now.year, now.month, now.day).subtract(Duration(days: days - 1));
  final docs = await ref.watch(statsRepositoryProvider).dailyRange(Dates.dayKey(from), Dates.dayKey(now));
  final byKey = {for (final d in docs) d.dateKey: d};
  return [
    for (var i = 0; i < days; i++)
      () {
        final key = Dates.dayKey(from.add(Duration(days: i)));
        return byKey[key] ?? DailyStats(dateKey: key);
      }(),
  ];
});

final customersProvider = StreamProvider<List<AppUser>>((ref) => ref.watch(userRepositoryProvider).watchCustomers());

final customerOrdersProvider = StreamProvider.family<List<AppOrder>, String>(
  (ref, uid) => ref.watch(orderRepositoryProvider).watchCustomerOrders(uid),
);
