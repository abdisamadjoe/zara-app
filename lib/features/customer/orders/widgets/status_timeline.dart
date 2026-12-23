import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/widgets/status_text.dart';
import '../../../../models/order.dart';

/// Where the order is now, the progress bar, and the time each step was reached.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.order, this.forStaff = false});
  final AppOrder order;

  /// Staff know what each status means, so they only get the sentence when it carries a cancel reason.
  final bool forStaff;

  @override
  Widget build(BuildContext context) {
    final cancelled = order.status == OrderStatus.cancelled;
    final steps = [
      if (cancelled) ...[
        for (final s in OrderStatus.flow)
          if (s == OrderStatus.placed || order.timeOf(s) != null) s,
        OrderStatus.cancelled,
      ] else
        ...OrderStatus.flow,
    ];
    final current = steps.indexOf(order.status);
    final sentence = cancelled && order.cancelReason.isNotEmpty ? order.cancelReason : order.status.sentence;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(order.status.label, style: AppText.title.copyWith(color: cancelled ? AppColors.danger : null)),
        ),
        if (!forStaff || cancelled) Text(sentence, style: AppText.body.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: Space.x16),
        if (!cancelled) ...[OrderProgress(order.status), const SizedBox(height: Space.x12)],
        for (var i = 0; i < steps.length; i++)
          _StepRow(
            label: steps[i].label,
            time: i > current
                ? null
                : order.timeOf(steps[i]) ?? (steps[i] == OrderStatus.placed ? order.createdAt : null),
            done: i <= current,
            cancelled: steps[i] == OrderStatus.cancelled,
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.time, required this.done, required this.cancelled});
  final String label;
  final DateTime? time;
  final bool done;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        label: done ? null : 'Not yet',
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.x4),
          child: Row(
            children: [
              SizedBox(
                width: Space.x32,
                child: done
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Icon(
                          cancelled ? LucideIcons.x : LucideIcons.check,
                          size: 18,
                          color: cancelled ? AppColors.danger : AppColors.accent,
                        ),
                      )
                    : null,
              ),
              Expanded(
                child: Text(label, style: AppText.body.copyWith(color: done ? null : AppColors.textMuted)),
              ),
              if (time != null)
                Text(Dates.stamp(time!), style: AppText.figure.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
