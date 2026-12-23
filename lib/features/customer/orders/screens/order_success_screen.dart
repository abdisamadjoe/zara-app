import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/arrival.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/phone.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/green_page.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../models/order.dart';
import '../providers/order_providers.dart';

class OrderSuccessScreen extends ConsumerWidget {
  const OrderSuccessScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderProvider(orderId)).value;
    // The server can refuse an order right after it is placed, for example when a dish sold out.
    final refused = order?.status == OrderStatus.cancelled;
    final side = PageLayout.margin(context);
    final settings = ref.watch(settingsProvider).value;
    final phone = settings?.phone ?? '';
    final arrival = Arrival.of(order?.createdAt, settings?.deliveryTime ?? '');

    return GreenPage(
      showBack: false,
      trouble: refused,
      header: Padding(
        padding: EdgeInsets.fromLTRB(side, Space.x16, side, Space.x32),
        child: Column(
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: refused ? AppColors.danger : AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0x80FFFFFF),
                  width: 10,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
              ),
              child: Icon(refused ? LucideIcons.x : LucideIcons.check, size: 48, color: AppColors.onAccent),
            ),
            const SizedBox(height: Space.x32),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                refused ? 'Order Not Accepted' : 'Order Placed',
                textAlign: TextAlign.center,
                style: AppText.display,
              ),
            ),
            const SizedBox(height: Space.x4),
            Text(
              refused ? order!.cancelledBecause : 'You get a notification each time it moves forward.',
              textAlign: TextAlign.center,
              style: AppText.support,
            ),
          ],
        ),
      ),
      bottom: BottomBar(
        line: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: refused ? 'See the Order' : 'Track Your Order',
              endIcon: LucideIcons.arrowRight,
              onPressed: () {
                context.go('/orders');
                context.push('/order/$orderId');
              },
            ),
            const SizedBox(height: Space.x8),
            SecondaryButton(label: 'Back to Home', onPressed: () => context.go('/home')),
          ],
        ),
      ),
      children: [
        if (order != null && refused)
          RowCard(
            rows: [
              const ActionRow(
                padding: RowCard.inset,
                icon: LucideIcons.banknote,
                title: 'Nothing to pay',
                subtitle: 'You only pay in cash, when food arrives',
              ),
              if (phone.isNotEmpty)
                ActionRow(
                  padding: RowCard.inset,
                  icon: LucideIcons.phone,
                  title: 'Call the restaurant',
                  subtitle: phone,
                  onTap: () => callPhone(context, phone),
                ),
            ],
          )
        else if (order != null)
          RowCard(
            rows: [
              _Fact(
                LucideIcons.receiptText,
                'Order number',
                order.orderNumber == null ? 'Being confirmed' : order.displayNumber,
              ),
              if (arrival != null)
                _Fact(
                  LucideIcons.clock,
                  'Expected arrival',
                  arrival.isOneTime
                      ? 'Around ${Dates.time(arrival.to)}'
                      : '${Dates.time(arrival.from)} – ${Dates.time(arrival.to)}',
                ),
              _Fact(LucideIcons.mapPin, 'Deliver to', order.address.label),
              _Fact(LucideIcons.banknote, 'Pay in cash', Money.format(order.total)),
            ],
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    // Large text puts the value on its own line.
    final large = MediaQuery.textScalerOf(context).scale(10) > 14;
    final amount = Text(value, textAlign: large ? TextAlign.start : TextAlign.end, style: AppText.name);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(Space.x16),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: Space.x12),
            if (large)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppText.support),
                    amount,
                  ],
                ),
              )
            else ...[
              Text(label, style: AppText.support),
              const SizedBox(width: Space.x12),
              Expanded(child: amount),
            ],
          ],
        ),
      ),
    );
  }
}
