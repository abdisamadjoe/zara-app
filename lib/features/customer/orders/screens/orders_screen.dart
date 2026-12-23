import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/tabs.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/order.dart';
import '../../menu/food_actions.dart';
import '../providers/order_providers.dart';
import '../widgets/order_cards.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});
  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  bool _past = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageBar('Orders'),
      body: Column(
        children: [
          FilterTabs<bool>(
            items: const [(false, 'Active'), (true, 'Past')],
            selected: _past,
            onSelected: (v) => setState(() => _past = v),
          ),
          Expanded(
            child: AsyncView<List<AppOrder>>(
              value: ref.watch(myOrdersProvider),
              onRetry: () => ref.invalidate(myOrdersProvider),
              builder: (all) {
                final list = all.where((o) => o.status.isFinal == _past).toList();
                if (list.isEmpty) {
                  return EmptyState(
                    icon: LucideIcons.receiptText,
                    title: _past ? 'No past orders' : 'No active orders',
                    message: _past
                        ? 'Delivered and cancelled orders are kept here.'
                        : 'Place an order and you can follow it here until it arrives.',
                    actionLabel: _past ? null : 'See the menu',
                    onAction: () => context.push('/menu'),
                  );
                }
                return ListView.separated(
                  padding: PageLayout.insets(context, top: Space.x16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Space.x12),
                  itemBuilder: (_, i) => OrderCard(
                    order: list[i],
                    onTap: () => context.push('/order/${list[i].id}'),
                    onAgain: list[i].status == OrderStatus.delivered ? () => orderAgain(context, ref, list[i]) : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
