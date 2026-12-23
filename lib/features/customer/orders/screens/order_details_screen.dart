import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/phone.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/green_page.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../models/order.dart';
import '../../../../services/service_providers.dart';
import '../../menu/food_actions.dart';
import '../providers/order_providers.dart';
import '../widgets/order_cards.dart';
import '../widgets/order_tracker.dart';

class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({super.key, required this.orderId});
  final String orderId;

  Future<void> _cancel(BuildContext context, WidgetRef ref, AppOrder order) async {
    final ok = await confirm(
      context,
      title: 'Cancel this order?',
      message: 'The kitchen has not started on it yet.',
      confirmLabel: 'Cancel Order',
      cancelLabel: 'Keep Order',
      danger: true,
    );
    if (!ok) return;
    try {
      await ref.read(orderRepositoryProvider).cancelByCustomer(order.id);
    } catch (_) {
      if (context.mounted) {
        showSnack(context, 'This order could not be cancelled. The kitchen may have started on it.', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderProvider(orderId));
    final loaded = order.value;
    if (loaded != null) return _order(context, ref, loaded);
    return Scaffold(
      appBar: const PageBar('Order', alwaysBack: true),
      body: AsyncView<AppOrder?>(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        builder: (_) => const EmptyState(icon: LucideIcons.receiptText, title: 'This order was not found'),
      ),
    );
  }

  Widget _order(BuildContext context, WidgetRef ref, AppOrder o) {
    final settings = ref.watch(settingsProvider).value;
    final phone = settings?.phone ?? '';
    final cancelled = o.status == OrderStatus.cancelled;
    final why = cancelled ? o.cancelledBecause : o.status.sentence;
    final at = cancelled ? o.timeOf(OrderStatus.cancelled) : null;
    final side = PageLayout.margin(context);

    return GreenPage(
      showBack: true,
      trouble: cancelled,
      title: Text('Order ${o.displayNumber}'),
      header: cancelled
          ? Padding(
              padding: EdgeInsets.fromLTRB(side, Space.x8, side, Space.x24),
              child: Column(
                children: [
                  const Icon(LucideIcons.circleX, size: 40, color: AppColors.danger),
                  const SizedBox(height: Space.x8),
                  Text(at == null ? 'No longer active' : 'Stopped ${Dates.stamp(at)}', style: AppText.support),
                ],
              ),
            )
          : TrackerHeader(order: o, deliveryTime: settings?.deliveryTime ?? ''),
      bottom: o.status.isFinal
          ? BottomBar(
              line: false,
              child: PrimaryButton(
                label: 'Order Again',
                icon: LucideIcons.shoppingCart,
                onPressed: () => orderAgain(context, ref, o),
              ),
            )
          : null,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(o.status.label, style: AppText.title.copyWith(color: cancelled ? AppColors.danger : null)),
        ),
        Text(why, style: AppText.support),
        if (!cancelled) ...[const SizedBox(height: Space.x24), StepTracker(order: o)],
        const SizedBox(height: Space.x24),
        const SectionTitle('Your Order'),
        const SizedBox(height: Space.x8),
        OrderBill(order: o),
        const SizedBox(height: Space.x24),
        const SectionTitle('Delivery'),
        const SizedBox(height: Space.x8),
        DeliveryCard(order: o, onCall: phone.isEmpty ? null : () => callPhone(context, phone)),
        if (o.canCustomerCancel) ...[
          const SizedBox(height: Space.x24),
          SecondaryButton(label: 'Cancel Order', danger: true, onPressed: () => _cancel(context, ref, o)),
        ],
      ],
    );
  }
}
