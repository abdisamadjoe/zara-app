import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/zara_icons.dart';

/// Rating, delivery time and calories. Each one shows only when the restaurant has filled it in.
class DishFacts extends StatelessWidget {
  const DishFacts({super.key, required this.rating, required this.deliveryTime, required this.calories});
  final double rating;
  final String deliveryTime;
  final int calories;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      if (rating > 0) _Fact(ZaraIcons.star, AppColors.star, rating.toStringAsFixed(1), 'Rating'),
      if (deliveryTime.isNotEmpty) _Fact(LucideIcons.clock, AppColors.text, deliveryTime, 'Delivery'),
      if (calories > 0) _Fact(ZaraIcons.flame, AppColors.text, '$calories Kcal', 'Calories'),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();
    // Three across needs ordinary text; larger text gets one per line.
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 12;
    return Padding(
      padding: const EdgeInsets.only(top: Space.x16),
      child: stacked
          ? Column(
              children: [
                for (final (i, t) in tiles.indexed) ...[if (i > 0) const SizedBox(height: Space.x8), t],
              ],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, t) in tiles.indexed) ...[
                    if (i > 0) const SizedBox(width: Space.x8),
                    Expanded(child: t),
                  ],
                ],
              ),
            ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.color, this.value, this.label);
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.all(Space.x8),
      decoration: BoxDecoration(
        borderRadius: Corner.tile,
        border: Border.all(color: AppColors.cardLine),
      ),
      child: Row(
        children: [
          const SizedBox(width: Space.x4),
          Icon(icon, size: 22, color: color),
          const SizedBox(width: Space.x8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: AppColors.text),
                ),
                Text(label, style: AppText.small),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
