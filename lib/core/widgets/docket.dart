import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// The kitchen docket: names on the left, figures on the right, hairlines between.
/// Cart, checkout, orders, dashboard and reports all use it, so money reads the same everywhere.
class Docket extends StatelessWidget {
  const Docket({super.key, required this.groups, this.color = AppColors.raised});

  /// Rows, in groups separated by a hairline.
  final List<List<Widget>> groups;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final filled = groups.where((g) => g.isNotEmpty).toList();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.x16, vertical: Space.x8),
      decoration: BoxDecoration(color: color, borderRadius: Corner.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < filled.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: Space.x4),
                child: Divider(),
              ),
            ...filled[i],
          ],
        ],
      ),
    );
  }
}

class DocketRow extends StatelessWidget {
  const DocketRow(
    this.label,
    this.value, {
    super.key,
    this.total = false,
    this.valueColor,
    this.lead,
    this.leadWidth = Space.x24,
    this.note = '',
  });

  final String label;
  final String value;

  /// The one row that matters most.
  final bool total;
  final Color? valueColor;

  /// Quantity in front of a dish name.
  final String? lead;

  /// Room for the quantity, so dish names line up. Grows with the text size.
  final double leadWidth;

  /// Smaller, under the label: the size and extras of a dish.
  final String note;

  @override
  Widget build(BuildContext context) {
    final labelStyle = total
        ? AppText.figureTotal
        : AppText.body.copyWith(color: lead == null ? AppColors.textSecondary : AppColors.text);
    final valueStyle = (total ? AppText.figureTotal : AppText.figure).copyWith(color: valueColor);
    final name = [
      if (lead != null)
        Padding(
          padding: const EdgeInsets.only(right: Space.x8),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: MediaQuery.textScalerOf(context).scale(leadWidth)),
            child: Text(lead!, style: AppText.figure.copyWith(color: AppColors.textSecondary)),
          ),
        ),
      Expanded(
        child: note.isEmpty
            ? Text(label, style: labelStyle)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: labelStyle),
                  Text(note, style: AppText.support),
                ],
              ),
      ),
    ];
    final amount = Text(value, textAlign: TextAlign.end, style: valueStyle);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.x8),
      child: MergeSemantics(
        child: LayoutBuilder(
          builder: (_, box) {
            // Three columns stop fitting at the largest text sizes, so the figure moves to its own line.
            if (lead != null && box.maxWidth < MediaQuery.textScalerOf(context).scale(200)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: name),
                  amount,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...name,
                const SizedBox(width: Space.x16),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                  child: amount,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
