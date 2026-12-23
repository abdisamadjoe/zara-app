import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// An order's status in words. Colour only marks the ones that need attention or are moving.
class StatusText extends StatelessWidget {
  const StatusText(this.status, {super.key});
  final OrderStatus status;

  static Color colorOf(OrderStatus s) => switch (s) {
    OrderStatus.placed => AppColors.warning,
    OrderStatus.preparing || OrderStatus.onTheWay => AppColors.accent,
    OrderStatus.delivered => AppColors.textSecondary,
    OrderStatus.cancelled => AppColors.danger,
  };

  @override
  Widget build(BuildContext context) => Text(status.label, style: AppText.label.copyWith(color: colorOf(status)));
}

/// Four steps from placed to delivered. Fills as the order moves.
class OrderProgress extends StatelessWidget {
  const OrderProgress(this.status, {super.key});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final reached = OrderStatus.flow.indexOf(status) + 1;
    return Semantics(
      label: 'Step $reached of ${OrderStatus.flow.length}, ${status.label}',
      child: Row(
        children: [
          for (var i = 0; i < OrderStatus.flow.length; i++) ...[
            if (i > 0) const SizedBox(width: Space.x4),
            Expanded(
              child: AnimatedContainer(
                duration: Motion.of(context),
                curve: Motion.curve,
                height: Space.x4,
                decoration: BoxDecoration(
                  color: i < reached ? AppColors.accent : AppColors.sunken,
                  borderRadius: const BorderRadius.all(Radius.circular(2)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
