import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/docket.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/tabs.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/stats.dart';
import '../../providers/admin_providers.dart';
import '../../widgets/sales_chart.dart';

enum _Period { day, week, month }

class _Bucket {
  _Bucket(this.label, this.tooltip);
  final String label;
  final String tooltip;
  int orders = 0;
  int sales = 0;
  final List<DailyStats> days = [];
}

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});
  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  static const _historyDays = 186;
  _Period _period = _Period.day;

  List<_Bucket> _buckets(List<DailyStats> days) {
    final buckets = <String, _Bucket>{};
    Iterable<DailyStats> source;
    switch (_period) {
      case _Period.day:
        source = days.skip(days.length - 14);
        for (final d in source) {
          buckets[d.dateKey] = _Bucket(DateFormat('d').format(d.date), DateFormat('EEE d MMM').format(d.date));
        }
      case _Period.week:
        source = days.skip(days.length - 7 * 8);
        for (final d in source) {
          final monday = d.date.subtract(Duration(days: d.date.weekday - 1));
          final key = DateFormat('yyyyMMdd').format(monday);
          buckets.putIfAbsent(
            key,
            () => _Bucket(DateFormat('d/M').format(monday), 'Week of ${DateFormat('d MMM').format(monday)}'),
          );
        }
      case _Period.month:
        source = days;
        for (final d in source) {
          final key = DateFormat('yyyyMM').format(d.date);
          buckets.putIfAbsent(
            key,
            () => _Bucket(DateFormat('MMM').format(d.date), DateFormat('MMMM yyyy').format(d.date)),
          );
        }
    }
    for (final d in source) {
      final key = switch (_period) {
        _Period.day => d.dateKey,
        _Period.week => DateFormat('yyyyMMdd').format(d.date.subtract(Duration(days: d.date.weekday - 1))),
        _Period.month => DateFormat('yyyyMM').format(d.date),
      };
      final b = buckets[key]!;
      b.orders += d.orders;
      b.sales += d.sales;
      b.days.add(d);
    }
    final list = buckets.values.toList();
    return _period == _Period.month && list.length > 6 ? list.sublist(list.length - 6) : list;
  }

  /// Dishes sold in the period, best first.
  List<ItemSales> _topDishes(List<_Bucket> buckets) {
    final items = <String, ItemSales>{};
    for (final i in buckets.expand((b) => b.days).expand((d) => d.items)) {
      final prev = items[i.foodId];
      items[i.foodId] = ItemSales(
        foodId: i.foodId,
        name: i.name,
        qty: (prev?.qty ?? 0) + i.qty,
        sales: (prev?.sales ?? 0) + i.sales,
      );
    }
    return items.values.toList()..sort((a, b) => b.qty.compareTo(a.qty));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageBar('Reports'),
      body: AsyncView<List<DailyStats>>(
        value: ref.watch(recentDaysProvider(_historyDays)),
        onRetry: () => ref.invalidate(recentDaysProvider(_historyDays)),
        builder: (days) {
          final buckets = _buckets(days);
          final orders = buckets.fold<int>(0, (s, b) => s + b.orders);
          final sales = buckets.fold<int>(0, (s, b) => s + b.sales);
          final top = _topDishes(buckets);
          final period = switch (_period) {
            _Period.day => 'last 14 days',
            _Period.week => 'last 8 weeks',
            _Period.month => 'last 6 months',
          };

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(recentDaysProvider(_historyDays)),
            child: ListView(
              padding: PageLayout.insets(context, top: 0),
              children: [
                SegmentTabs<_Period>(
                  items: const [(_Period.day, 'Daily'), (_Period.week, 'Weekly'), (_Period.month, 'Monthly')],
                  selected: _period,
                  onSelected: (p) => setState(() => _period = p),
                ),
                const SizedBox(height: Space.x24),
                Text('Sales, $period', style: AppText.support),
                Text(Money.format(sales), style: AppText.figureLarge),
                const SizedBox(height: Space.x16),
                SalesChart(
                  height: 224,
                  points: [for (final b in buckets) ChartPoint(b.label, b.sales, fullLabel: b.tooltip)],
                ),
                const SizedBox(height: Space.x16),
                Docket(
                  groups: [
                    [DocketRow('Orders placed', NumberFormat.decimalPattern().format(orders))],
                  ],
                ),
                const SizedBox(height: Space.x8),
                const Text(
                  'Sales count when an order is delivered. Orders count when they are placed.',
                  style: AppText.caption,
                ),
                const SizedBox(height: Space.x24),
                const SectionTitle('Best sellers'),
                if (top.isEmpty)
                  const Text('No delivered orders in this period', style: AppText.support)
                else ...[
                  const SizedBox(height: Space.x4),
                  Docket(
                    groups: [
                      [
                        for (final i in top.take(10))
                          DocketRow(
                            i.name,
                            Money.format(i.sales),
                            lead: NumberFormat.decimalPattern().format(i.qty),
                            leadWidth: 40,
                          ),
                      ],
                    ],
                  ),
                  const SizedBox(height: Space.x8),
                  const Text('Number sold on the left, sales on the right', style: AppText.caption),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
