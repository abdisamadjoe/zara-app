import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/status_text.dart';
import '../../../../models/order.dart';

/// One order in a list, for customers and staff.
class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order, required this.onTap, this.showCustomer = false});
  final AppOrder order;
  final VoidCallback onTap;
  final bool showCustomer;

  @override
  Widget build(BuildContext context) {
    final muted = AppText.support.copyWith(color: AppColors.textMuted);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.x16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _pair(
                Text(showCustomer ? order.customerName : 'Order ${order.displayNumber}', style: AppText.item),
                StatusText(order.status),
              ),
              const SizedBox(height: Space.x4),
              Text(order.itemsLine, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.support),
              const SizedBox(height: Space.x4),
              _pair(
                Text(
                  [
                    if (showCustomer && order.orderNumber != null) order.displayNumber,
                    if (order.createdAt != null) Dates.relative(order.createdAt!),
                  ].join(', '),
                  style: muted,
                ),
                Text(Money.format(order.total), style: AppText.figure),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pair(Widget left, Widget right) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Expanded(child: left),
      const SizedBox(width: Space.x12),
      right,
    ],
  );
}

/// Orders separated by hairlines.
class OrderList extends StatelessWidget {
  const OrderList({super.key, required this.orders, required this.onTap, this.showCustomer = false});
  final List<AppOrder> orders;
  final ValueChanged<AppOrder> onTap;
  final bool showCustomer;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: PageLayout.insets(context, top: 0),
    itemCount: orders.length,
    separatorBuilder: (_, _) => const Divider(),
    itemBuilder: (_, i) => OrderTile(order: orders[i], showCustomer: showCustomer, onTap: () => onTap(orders[i])),
  );
}
