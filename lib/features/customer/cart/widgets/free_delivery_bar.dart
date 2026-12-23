import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/zara_icons.dart';
import '../../../../core/utils/money.dart';

/// How much more food makes delivery free.
class FreeDeliveryBar extends StatelessWidget {
  const FreeDeliveryBar({super.key, required this.missing, required this.from});

  /// Cents still to go. 0 once delivery is free.
  final int missing;
  final int from;

  @override
  Widget build(BuildContext context) {
    const strong = TextStyle(fontWeight: FontWeight.w600);
    return Container(
      padding: const EdgeInsets.all(Space.x16),
      decoration: const BoxDecoration(color: AppColors.green50, borderRadius: Corner.card),
      child: Column(
        children: [
          Row(
            children: [
              const Stack(
                children: [
                  Icon(ZaraIcons.scooter, size: 44, color: AppColors.leaf),
                  Icon(ZaraIcons.scooterDark, size: 44, color: AppColors.text),
                ],
              ),
              const SizedBox(width: Space.x16),
              Expanded(
                child: Text.rich(
                  missing > 0
                      ? TextSpan(
                          text: 'You are ',
                          children: [
                            TextSpan(text: Money.format(missing), style: strong),
                            const TextSpan(text: ' away from\n'),
                            const TextSpan(text: 'FREE delivery!', style: strong),
                          ],
                        )
                      : const TextSpan(
                          text: 'This order gets ',
                          children: [TextSpan(text: 'FREE delivery!', style: strong)],
                        ),
                  style: AppText.support.copyWith(color: AppColors.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.x8),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: Corner.tag,
              child: TweenAnimationBuilder<double>(
                duration: Motion.of(context),
                curve: Motion.curve,
                tween: Tween(end: ((from - missing) / from).clamp(0, 1).toDouble()),
                builder: (_, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  color: AppColors.leaf,
                  backgroundColor: AppColors.track,
                  borderRadius: Corner.tag,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
