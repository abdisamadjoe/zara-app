import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/net_image.dart';
import '../providers/cart_providers.dart';

/// One dish in the cart, the way it was chosen.
class CartLineCard extends StatelessWidget {
  const CartLineCard({super.key, required this.line, required this.onQty, required this.onRemove});
  final PricedLine line;
  final ValueChanged<int> onQty;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final item = line.item;
    final large = MediaQuery.textScalerOf(context).scale(10) > 14;
    final photo = large ? 64.0 : 84.0;
    return Container(
      padding: const EdgeInsets.fromLTRB(Space.x8, Space.x12, Space.x4, 0),
      decoration: BoxDecoration(
        borderRadius: Corner.card,
        border: Border.all(color: AppColors.cardLine),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Space.x12),
            child: SizedBox.square(
              dimension: photo,
              child: NetImage(item.imageUrl, radius: Corner.photo),
            ),
          ),
          const SizedBox(width: Space.x12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: Space.x8),
                  child: large
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [_words(item.name, item.choices), if (line.available) _LineTotal(line)],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _words(item.name, item.choices)),
                            const SizedBox(width: Space.x12),
                            if (line.available) _LineTotal(line),
                          ],
                        ),
                ),
                const SizedBox(height: Space.x8),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: line.available
                            ? QuantityStepper(slim: true, value: item.qty, onChanged: onQty)
                            : Text('Not available right now', style: AppText.support.copyWith(color: AppColors.danger)),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove ${item.name}',
                      icon: const Icon(LucideIcons.trash2, size: 20),
                      onPressed: onRemove,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _words(String name, String choices) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(name, style: AppText.name),
      if (choices.isNotEmpty) Text(choices, style: AppText.small),
    ],
  );
}

/// What this line costs, over what it would cost without the offer. The old prices add up to the subtotal.
class _LineTotal extends StatelessWidget {
  const _LineTotal(this.line);
  final PricedLine line;

  @override
  Widget build(BuildContext context) {
    final before = line.unitPrice * line.item.qty;
    final reduced = before > line.lineTotal;
    return Semantics(
      label: reduced ? '${Money.format(line.lineTotal)}, was ${Money.format(before)}' : Money.format(line.lineTotal),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(Money.format(line.lineTotal), style: AppText.name.copyWith(color: reduced ? AppColors.accent : null)),
          if (reduced)
            Text(
              Money.format(before),
              style: AppText.small.copyWith(color: AppColors.textMuted, decoration: TextDecoration.lineThrough),
            ),
        ],
      ),
    );
  }
}
