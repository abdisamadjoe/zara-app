import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../core/widgets/round_button.dart';
import '../../../../core/widgets/rows.dart';
import '../providers/cart_providers.dart';
import '../widgets/bill_card.dart';
import '../widgets/cart_line_card.dart';
import '../widgets/free_delivery_bar.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pricing = ref.watch(cartPricingProvider);
    final cart = ref.read(cartProvider.notifier);

    if (pricing.lines.isEmpty) {
      return Scaffold(
        appBar: const PageBar('My Cart', alwaysBack: true),
        body: EmptyState(
          icon: LucideIcons.shoppingBag,
          title: 'Your cart is empty',
          message: 'Tap the plus on any dish to add it.',
          actionLabel: 'See the menu',
          onAction: () => context.pushReplacement('/menu'),
        ),
      );
    }

    final minOrder = pricing.settings.minOrder;
    final missing = minOrder - pricing.totals.foodTotal;
    final belowMin = minOrder > 0 && missing > 0;
    final toFree = pricing.toFreeDelivery;

    return Scaffold(
      appBar: PageBar(
        'My Cart',
        alwaysBack: true,
        actions: [
          RoundButton(
            tooltip: 'Empty cart',
            icon: LucideIcons.trash2,
            onPressed: () async {
              if (await confirm(
                context,
                title: 'Empty your cart?',
                message: 'This removes every dish in it.',
                confirmLabel: 'Empty Cart',
                danger: true,
              )) {
                cart.clear();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: PageLayout.insets(context, bottom: Space.x16),
        children: [
          if (pricing.hasUnavailable)
            const Padding(
              padding: EdgeInsets.only(bottom: Space.x8),
              child: Notice('Some dishes are no longer available. Remove them to check out.', danger: true),
            ),
          if (toFree != null) FreeDeliveryBar(missing: toFree, from: pricing.settings.freeDeliveryFrom),
          for (final line in pricing.lines)
            Padding(
              key: ValueKey(line.item.key),
              padding: const EdgeInsets.only(top: Space.x8),
              child: CartLineCard(
                line: line,
                onQty: (v) => cart.setQty(line.item.key, v),
                onRemove: () => cart.remove(line.item.key),
              ),
            ),
          const SizedBox(height: Space.x8),
          BillCard(pricing: pricing),
        ],
      ),
      bottomNavigationBar: BottomBar(
        line: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (belowMin)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.x12),
                child: Text(
                  'Orders start at ${Money.format(minOrder)}. Add ${Money.format(missing)} more to check out.',
                  style: AppText.support,
                ),
              ),
            PrimaryButton(
              label: 'Checkout',
              endIcon: LucideIcons.arrowRight,
              onPressed: (pricing.hasUnavailable || belowMin || !pricing.ready)
                  ? null
                  : () => context.push('/checkout'),
            ),
          ],
        ),
      ),
    );
  }
}
