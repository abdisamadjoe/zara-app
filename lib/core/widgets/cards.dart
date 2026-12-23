import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// The outlined white card used for dishes, cart lines, orders and addresses.
class OutlineCard extends StatelessWidget {
  const OutlineCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.x16),
    this.color = AppColors.page,
    this.onTap,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: Corner.card,
      side: BorderSide(color: color == AppColors.page ? AppColors.cardLine : color),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Rows in one card, with a hairline between them. Give each [ActionRow] the padding from [inset].
class RowCard extends StatelessWidget {
  const RowCard({super.key, required this.rows});
  final List<Widget> rows;

  static const inset = EdgeInsets.symmetric(horizontal: Space.x16);

  @override
  Widget build(BuildContext context) => OutlineCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(indent: Space.x16, endIndent: Space.x16, color: AppColors.sunken),
          row,
        ],
      ],
    ),
  );
}

/// One or two words on a tint: a status, or "Default" on an address.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.color = AppColors.chosen, this.textColor = AppColors.green800});
  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: Space.x4),
    decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
    child: Text(
      label,
      style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: textColor),
    ),
  );
}
