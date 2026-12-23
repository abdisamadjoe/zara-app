import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/pricing.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/net_image.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/status_text.dart';
import '../../../../models/order.dart';
import '../../cart/widgets/bill_card.dart';

/// A status on a tint of its own.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
    OrderStatus.delivered => Pill(status.label, color: AppColors.raised, textColor: AppColors.textSecondary),
    OrderStatus.cancelled => Pill(status.label, color: AppColors.dangerSoft, textColor: AppColors.danger),
    _ => Pill(status.label),
  };
}

/// The dishes of an order, side by side. A number stands for the ones that do not fit.
class _DishRow extends StatelessWidget {
  const _DishRow(this.items);
  final List<OrderItem> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      const size = 56.0;
      final fit = ((box.maxWidth + Space.x8) ~/ (size + Space.x8)).clamp(1, 4);
      final shown = items.length <= fit ? items.length : fit - 1;
      return Row(
        children: [
          for (final i in items.take(shown))
            Padding(
              padding: const EdgeInsets.only(right: Space.x8),
              child: SizedBox.square(
                dimension: size,
                child: NetImage(i.imageUrl, radius: Corner.tile),
              ),
            ),
          if (items.length > shown)
            Text('+${items.length - shown}', textScaler: TextScaler.noScaling, style: AppText.name),
        ],
      );
    },
  );
}

/// One of the customer's orders: what was in it, where it is, and what to do with it.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap, this.onAgain});
  final AppOrder order;
  final VoidCallback onTap;

  /// Offers to order the same again.
  final VoidCallback? onAgain;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(10) > 14;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order ${order.displayNumber}', style: AppText.name),
        if (order.createdAt != null) Text(Dates.relative(order.createdAt!), style: AppText.small),
      ],
    );
    final total = Text(Money.format(order.total), style: AppText.price);
    final action = onAgain != null
        ? FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(64, 40),
              padding: const EdgeInsets.symmetric(horizontal: Space.x16, vertical: Space.x8),
              tapTargetSize: MaterialTapTargetSize.padded,
              textStyle: AppText.label,
            ),
            onPressed: onAgain,
            child: const Text('Order Again'),
          )
        : null;
    return OutlineCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (large) ...[
            Align(alignment: Alignment.centerLeft, child: StatusPill(order.status)),
            const SizedBox(height: Space.x8),
            words,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: words),
                const SizedBox(width: Space.x12),
                StatusPill(order.status),
              ],
            ),
          const SizedBox(height: Space.x12),
          ExcludeSemantics(child: _DishRow(order.items)),
          const SizedBox(height: Space.x8),
          Text(order.itemsLine, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.support),
          if (order.status.isActive) ...[const SizedBox(height: Space.x12), OrderProgress(order.status)],
          const SizedBox(height: Space.x12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.x12,
            runSpacing: Space.x4,
            children: [
              total,
              if (action != null)
                action
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        order.status.isActive ? 'Track Order' : 'See Details',
                        style: AppText.label.copyWith(color: AppColors.accent),
                      ),
                    ),
                    const SizedBox(width: Space.x4),
                    const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.accent),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What was ordered with its photos, and the bill in the shape it had in the cart.
class OrderBill extends StatelessWidget {
  const OrderBill({super.key, required this.order});
  final AppOrder order;

  @override
  Widget build(BuildContext context) => OutlineCard(
    padding: const EdgeInsets.fromLTRB(Space.x16, Space.x8, Space.x16, Space.x12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final i in order.items) _Item(i),
        const SizedBox(height: Space.x8),
        const Divider(color: AppColors.sunken),
        const SizedBox(height: Space.x8),
        BillRows(
          OrderTotals(
            subtotal: order.subtotal,
            discount: order.discount,
            deliveryFee: order.deliveryFee,
            serviceFee: order.serviceFee,
          ),
        ),
      ],
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item(this.item);
  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(10) > 14;
    final amount = Text(Money.format(item.lineTotal), style: AppText.name);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x8),
        child: Row(
          children: [
            SizedBox.square(
              dimension: Space.x48,
              child: NetImage(item.imageUrl, radius: Corner.tile),
            ),
            const SizedBox(width: Space.x12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${item.qty} × ${item.name}', style: AppText.name),
                  if (item.choices.isNotEmpty) Text(item.choices, style: AppText.small),
                  if (large) amount,
                ],
              ),
            ),
            if (!large) ...[const SizedBox(width: Space.x12), amount],
          ],
        ),
      ),
    );
  }
}

/// Where it goes, how it is paid, and who to call.
class DeliveryCard extends StatelessWidget {
  const DeliveryCard({super.key, required this.order, this.onCall});
  final AppOrder order;

  /// Calls the restaurant.
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) => RowCard(
    rows: [
      ActionRow(
        padding: RowCard.inset,
        icon: LucideIcons.mapPin,
        title: order.address.label,
        subtitle: order.address.oneLine,
      ),
      if (order.note.isNotEmpty)
        ActionRow(
          padding: RowCard.inset,
          icon: LucideIcons.messageSquare,
          title: 'Note for the kitchen',
          subtitle: order.note,
        ),
      ActionRow(
        padding: RowCard.inset,
        icon: LucideIcons.banknote,
        title: 'Cash on delivery',
        subtitle: order.status.isActive ? 'Pay the rider when your food arrives' : null,
      ),
      if (onCall != null)
        ActionRow(
          padding: RowCard.inset,
          icon: LucideIcons.phone,
          title: 'Call the restaurant',
          subtitle: 'Have your order number ready',
          onTap: onCall,
        ),
    ],
  );
}
