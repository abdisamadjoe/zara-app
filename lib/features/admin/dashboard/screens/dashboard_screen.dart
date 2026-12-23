import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/docket.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/order.dart';
import '../../../../models/stats.dart';
import '../../../../services/service_providers.dart';
import '../../../customer/orders/widgets/order_tile.dart';
import '../../providers/admin_providers.dart';
import '../../widgets/sales_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    final summary = ref.watch(statsSummaryProvider).value ?? const StatsSummary();
    final today = ref.watch(todayStatsProvider).value;
    final week = ref.watch(recentDaysProvider(7));
    final waiting = ref.watch(adminOrdersProvider(OrderStatus.placed)).value ?? const <AppOrder>[];
    final recent = ref.watch(adminOrdersProvider(null));
    final open = settings?.isOpen ?? false;
    final ready = settings?.exists ?? false;
    const gap = SizedBox(height: Space.x24);

    void openOrder(AppOrder o) => context.push('/admin/order/${o.id}');
    int count(OrderStatus s) => summary.ordersByStatus[s.value] ?? 0;

    return Scaffold(
      appBar: PageBar(settings?.name ?? 'Dashboard'),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(recentDaysProvider(7)),
        child: ListView(
          padding: PageLayout.insets(context, top: 0),
          children: [
            if (settings != null && !ready) ...[
              const Notice('Save the restaurant settings once before customers can order.'),
              ActionRow(title: 'Open restaurant settings', onTap: () => context.push('/admin/settings')),
            ] else
              SwitchRow(
                title: open ? 'Open for orders' : 'Closed for orders',
                subtitle: open ? 'Customers can order now' : 'Customers can look at the menu but not order',
                value: open,
                onChanged: ready
                    ? (v) => attempt(context, () => ref.read(settingsRepositoryProvider).setOpen(v))
                    : null,
              ),
            const Divider(),
            if (waiting.isNotEmpty) ...[
              const SizedBox(height: Space.x16),
              SectionTitle(
                waiting.length == 1 ? '1 order to start' : '${waiting.length} orders to start',
                actionLabel: waiting.length > 3 ? 'See all' : null,
                onAction: () => context.go('/admin/orders'),
              ),
              for (final (i, o) in waiting.take(3).indexed) ...[
                if (i > 0) const Divider(),
                OrderTile(order: o, showCustomer: true, onTap: () => openOrder(o)),
              ],
              const Divider(),
            ],
            const SizedBox(height: Space.x16),
            const SectionTitle('Today'),
            const SizedBox(height: Space.x4),
            Docket(
              groups: [
                [
                  DocketRow('Orders', '${today?.orders ?? 0}'),
                  DocketRow('Sales', Money.format(today?.sales ?? 0), total: true),
                ],
              ],
            ),
            gap,
            const SectionTitle('Sales, last 7 days'),
            week.when(
              loading: () => const SkeletonBox(height: 248, radius: Corner.photo),
              error: (e, _) => Text(friendlyError(e), style: AppText.support),
              data: (days) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Money.format(days.fold(0, (s, d) => s + d.sales)), style: AppText.figureLarge),
                  const SizedBox(height: Space.x16),
                  SalesChart(
                    points: [
                      for (final d in days)
                        ChartPoint(
                          DateFormat('E').format(d.date),
                          d.sales,
                          fullLabel: DateFormat('EEE d MMM').format(d.date),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            gap,
            const SectionTitle('Since opening'),
            const SizedBox(height: Space.x4),
            Docket(
              groups: [
                [for (final s in OrderStatus.values) DocketRow(s.label, _whole(count(s)))],
                [
                  DocketRow('All orders', _whole(summary.totalOrders)),
                  DocketRow('Customers', _whole(summary.totalCustomers)),
                  DocketRow('Sales', Money.format(summary.totalSales), total: true),
                ],
              ],
            ),
            gap,
            SectionTitle('Recent orders', actionLabel: 'See all', onAction: () => context.go('/admin/orders')),
            recent.when(
              loading: () => const SkeletonBox(height: 96, radius: Corner.photo),
              error: (e, _) => Text(friendlyError(e), style: AppText.support),
              data: (list) => list.isEmpty
                  ? const Text('Orders show up here as soon as customers place them.', style: AppText.support)
                  : Column(
                      children: [
                        for (final (i, o) in list.take(5).indexed) ...[
                          if (i > 0) const Divider(),
                          OrderTile(order: o, showCustomer: true, onTap: () => openOrder(o)),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static String _whole(int n) => NumberFormat.decimalPattern().format(n);
}
