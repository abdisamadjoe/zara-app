import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../utils/money.dart';

/// What the customer pays. When it is reduced, it turns green next to the old price.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.price, this.original, this.style = AppText.figure});

  final int price;
  final int? original;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final reduced = original != null && original! > price;
    return Semantics(
      label: reduced ? '${Money.format(price)}, was ${Money.format(original!)}' : Money.format(price),
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Space.x8,
        children: [
          Text(Money.format(price), style: style.copyWith(color: reduced ? AppColors.accent : null)),
          if (reduced)
            Text(
              Money.format(original!),
              style: AppText.small.copyWith(
                color: AppColors.textMuted,
                decoration: TextDecoration.lineThrough,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }
}
