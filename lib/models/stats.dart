import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/firestore_x.dart';

class StatsSummary {
  const StatsSummary({
    this.totalOrders = 0,
    this.totalSales = 0,
    this.totalCustomers = 0,
    this.ordersByStatus = const {},
  });

  final int totalOrders;
  final int totalSales;
  final int totalCustomers;
  final Map<String, int> ordersByStatus;

  factory StatsSummary.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final byStatus = <String, int>{};
    (d['ordersByStatus'] as Map? ?? const {}).forEach((k, v) => byStatus['$k'] = readInt(v));
    return StatsSummary(
      totalOrders: readInt(d['totalOrders']),
      totalSales: readInt(d['totalSales']),
      totalCustomers: readInt(d['totalCustomers']),
      ordersByStatus: byStatus,
    );
  }
}

class ItemSales {
  const ItemSales({required this.foodId, required this.name, required this.qty, required this.sales});
  final String foodId;
  final String name;
  final int qty;
  final int sales;
}

/// One document per day: stats/daily_yyyyMMdd. Orders count on creation; sales count on delivery.
class DailyStats {
  const DailyStats({required this.dateKey, this.orders = 0, this.sales = 0, this.items = const []});

  final String dateKey;
  final int orders;
  final int sales;
  final List<ItemSales> items;

  DateTime get date => DateTime(
    int.parse(dateKey.substring(0, 4)),
    int.parse(dateKey.substring(4, 6)),
    int.parse(dateKey.substring(6, 8)),
  );

  factory DailyStats.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final items = <ItemSales>[];
    (d['items'] as Map? ?? const {}).forEach((k, v) {
      if (v is Map) {
        items.add(
          ItemSales(foodId: '$k', name: v['name'] as String? ?? '', qty: readInt(v['qty']), sales: readInt(v['sales'])),
        );
      }
    });
    return DailyStats(
      dateKey: doc.id.replaceFirst('daily_', ''),
      orders: readInt(d['orders']),
      sales: readInt(d['sales']),
      items: items,
    );
  }
}
