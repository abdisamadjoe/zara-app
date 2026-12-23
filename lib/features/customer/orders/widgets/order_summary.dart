import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/pricing.dart';
import '../../../../core/widgets/docket.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../models/order.dart';
import '../../cart/widgets/totals.dart';

/// Items, totals and delivery details. Shared by the customer and staff order screens.
class OrderSummary extends StatelessWidget {
  const OrderSummary({super.key, required this.order, this.onCall});
  final AppOrder order;

  /// Staff can call the customer from here.
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Items'),
        const SizedBox(height: Space.x4),
        Docket(
          groups: [
            [
              for (final i in order.items)
                DocketRow(i.name, Money.format(i.lineTotal), lead: '${i.qty}', note: i.choices),
            ],
            ...totalsGroups(
              OrderTotals(
                subtotal: order.subtotal,
                discount: order.discount,
                deliveryFee: order.deliveryFee,
                serviceFee: order.serviceFee,
              ),
            ),
          ],
        ),
        if (order.note.isNotEmpty) ...[
          const SizedBox(height: Space.x24),
          const SectionTitle('Note for the kitchen'),
          ActionRow(icon: LucideIcons.messageSquare, title: order.note),
        ],
        const SizedBox(height: Space.x24),
        const SectionTitle('Delivery'),
        ActionRow(icon: LucideIcons.mapPin, title: order.address.label, subtitle: order.address.oneLine),
        const Divider(),
        ActionRow(
          icon: LucideIcons.user,
          title: order.customerName,
          subtitle: order.customerPhone,
          trailing: onCall == null
              ? null
              : IconButton(
                  tooltip: 'Call ${order.customerName}',
                  icon: const Icon(LucideIcons.phone),
                  onPressed: onCall,
                ),
        ),
        const Divider(),
        const ActionRow(icon: LucideIcons.banknote, title: 'Cash on delivery'),
      ],
    );
  }
}
