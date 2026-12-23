import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';

/// What the dish costs the way it is chosen right now, for the chosen number.
class PricePill extends StatelessWidget {
  const PricePill({super.key, required this.price, required this.original, required this.quantity});
  final int price;
  final int original;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final reduced = original > price;
    final amount = Money.format(price);
    return Semantics(
      container: true,
      liveRegion: true,
      label: [
        quantity == 1 ? amount : '$amount for $quantity',
        if (reduced) 'was ${Money.format(original)}',
      ].join(', '),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: Space.x16, vertical: Space.x8),
        decoration: const BoxDecoration(color: AppColors.chosen, borderRadius: Corner.card),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(amount, style: AppText.price),
            ),
            if (reduced)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  Money.format(original),
                  style: AppText.small.copyWith(decoration: TextDecoration.lineThrough),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
