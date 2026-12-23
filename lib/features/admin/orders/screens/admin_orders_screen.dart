import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/tabs.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/order.dart';
import '../../../customer/orders/widgets/order_tile.dart';
import '../../providers/admin_providers.dart';

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});
  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  OrderStatus? _filter = OrderStatus.placed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageBar('Orders'),
      body: Column(
        children: [
          FilterTabs<OrderStatus?>(
            items: [for (final s in OrderStatus.values) (s, s.label), (null, 'All')],
            selected: _filter,
            onSelected: (s) => setState(() => _filter = s),
          ),
          Expanded(
            child: AsyncView<List<AppOrder>>(
              value: ref.watch(adminOrdersProvider(_filter)),
              onRetry: () => ref.invalidate(adminOrdersProvider(_filter)),
              builder: (list) => list.isEmpty
                  ? EmptyState(
                      icon: LucideIcons.receiptText,
                      title: switch (_filter) {
                        null => 'No orders yet',
                        OrderStatus.placed => 'No orders waiting',
                        OrderStatus.preparing => 'Nothing being prepared',
                        OrderStatus.onTheWay => 'Nothing on the way',
                        OrderStatus.delivered => 'No delivered orders yet',
                        OrderStatus.cancelled => 'No cancelled orders',
                      },
                      message: _filter == OrderStatus.placed
                          ? 'New orders show up here as soon as customers place them.'
                          : null,
                    )
                  : OrderList(orders: list, showCustomer: true, onTap: (o) => context.push('/admin/order/${o.id}')),
            ),
          ),
        ],
      ),
    );
  }
}
