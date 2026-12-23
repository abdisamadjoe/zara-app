import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/arrival.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/widgets/delivery_scene.dart';
import '../../../../models/order.dart';

/// The first thing people look for: when the food comes. Then the street with the scooter at this step.
class TrackerHeader extends StatefulWidget {
  const TrackerHeader({super.key, required this.order, required this.deliveryTime});
  final AppOrder order;

  /// The usual delivery time from settings, or empty.
  final String deliveryTime;

  @override
  State<TrackerHeader> createState() => _TrackerHeaderState();
}

class _TrackerHeaderState extends State<TrackerHeader> {
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // The expected time can pass while the page is open.
    _clock = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final (small, big) = _words(order);
    final side = PageLayout.margin(context);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(side, Space.x8, side, Space.x4),
          child: MergeSemantics(
            child: Column(
              children: [
                Text(small, textAlign: TextAlign.center, style: AppText.support),
                Text(big, textAlign: TextAlign.center, style: AppText.figureLarge),
              ],
            ),
          ),
        ),
        DeliveryScene(
          height: 168,
          at: switch (order.status) {
            OrderStatus.onTheWay => 0.5,
            OrderStatus.delivered => 1,
            _ => 0,
          },
          rider: order.status == OrderStatus.onTheWay,
          cooking: order.status == OrderStatus.preparing,
        ),
      ],
    );
  }

  (String, String) _words(AppOrder order) {
    if (order.status == OrderStatus.delivered) {
      final at = order.timeOf(OrderStatus.delivered);
      return ('Delivered', at == null ? 'At your door' : Dates.stamp(at));
    }
    final arrival = Arrival.of(order.createdAt, widget.deliveryTime);
    if (arrival == null) return ('Your order is', order.status.label);
    if (arrival.isPast(DateTime.now())) return ('Later than the usual ${widget.deliveryTime}', order.status.label);
    final to = Dates.time(arrival.to);
    return ('Expected arrival', arrival.isOneTime ? 'Around $to' : '${Dates.time(arrival.from)} – $to');
  }
}

/// Four steps with the time each was reached. Across the page, or down it when the text is large.
class StepTracker extends StatelessWidget {
  const StepTracker({super.key, required this.order});
  final AppOrder order;

  static const _icons = {
    OrderStatus.placed: LucideIcons.receiptText,
    OrderStatus.preparing: LucideIcons.chefHat,
    OrderStatus.onTheWay: LucideIcons.moped,
    OrderStatus.delivered: LucideIcons.house,
  };

  @override
  Widget build(BuildContext context) {
    const steps = OrderStatus.flow;
    final current = steps.indexOf(order.status);
    final down = MediaQuery.textScalerOf(context).scale(10) > 12;

    DateTime? timeOf(int i) =>
        i > current ? null : order.timeOf(steps[i]) ?? (steps[i] == OrderStatus.placed ? order.createdAt : null);
    Widget dot(int i) =>
        _StepDot(icon: _icons[steps[i]]!, done: i <= current, now: i == current && order.status.isActive);
    Widget name(int i, TextAlign align) => Text(
      steps[i].label,
      textAlign: align,
      style: AppText.small.copyWith(
        fontWeight: i == current ? FontWeight.w600 : FontWeight.w500,
        color: i <= current ? AppColors.text : AppColors.textMuted,
      ),
    );
    Widget time(int i) => Text(timeOf(i) == null ? '' : Dates.time(timeOf(i)!), style: AppText.small);
    Widget said(int i, Widget child) => MergeSemantics(
      child: Semantics(label: i > current ? 'Not yet' : null, child: child),
    );

    if (down) {
      return Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 3,
                  height: Space.x16,
                  margin: const EdgeInsets.only(left: _StepDot.size / 2 - 1.5),
                  color: i <= current ? AppColors.leaf : AppColors.sunken,
                ),
              ),
            said(
              i,
              Row(
                children: [
                  dot(i),
                  const SizedBox(width: Space.x12),
                  Expanded(child: name(i, TextAlign.start)),
                  time(i),
                ],
              ),
            ),
          ],
        ],
      );
    }
    return LayoutBuilder(
      builder: (_, box) {
        final column = box.maxWidth / steps.length;
        return Stack(
          children: [
            // Lines from the middle of one dot to the middle of the next, behind them.
            for (var i = 1; i < steps.length; i++)
              Positioned(
                left: column * (i - 0.5) + _StepDot.size / 2,
                width: column - _StepDot.size,
                top: _StepDot.size / 2 - 1.5,
                height: 3,
                child: AnimatedContainer(
                  duration: Motion.of(context),
                  color: i <= current ? AppColors.leaf : AppColors.sunken,
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                    child: said(
                      i,
                      Column(
                        children: [
                          dot(i),
                          const SizedBox(height: Space.x8),
                          name(i, TextAlign.center),
                          time(i),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.icon, required this.done, required this.now});
  final IconData icon;
  final bool done;

  /// The step the order is at has a pale ring around it.
  final bool now;

  static const double size = 48;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.of(context),
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: done ? AppColors.accent : AppColors.page,
      shape: BoxShape.circle,
      border: Border.all(
        color: now ? AppColors.chosen : (done ? AppColors.accent : AppColors.sunken),
        width: now ? 5 : (done ? 0 : 1.5),
      ),
    ),
    child: Icon(icon, size: 20, color: done ? AppColors.onAccent : AppColors.textMuted),
  );
}
