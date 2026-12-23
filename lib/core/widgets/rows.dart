import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// Heading for a part of a page, with an optional text action.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(header: true, child: Text(title, style: AppText.section));
    if (actionLabel == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x4),
        child: heading,
      );
    }
    return Row(
      children: [
        Expanded(child: heading),
        TextButton(
          style: flushRight.copyWith(
            foregroundColor: const WidgetStatePropertyAll(AppColors.textSecondary),
            textStyle: WidgetStatePropertyAll(AppText.caption.copyWith(fontWeight: FontWeight.w500)),
          ),
          onPressed: onAction,
          child: Text(actionLabel!),
        ),
      ],
    );
  }
}

/// A text button whose words end on the page margin.
final flushRight = TextButton.styleFrom(
  padding: const EdgeInsets.only(left: Space.x12),
  alignment: Alignment.centerRight,
);

/// One line in a list: optional icon, text, something on the right. Separate rows with a [Divider].
class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.color,
    this.padding = EdgeInsets.zero,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;

  /// Defaults to a chevron when the row opens something.
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: padding.add(const EdgeInsets.symmetric(vertical: Space.x12)),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: color ?? AppColors.textSecondary),
                const SizedBox(width: Space.x12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppText.body.copyWith(color: color)),
                    if (subtitle != null && subtitle!.isNotEmpty) Text(subtitle!, style: AppText.support),
                  ],
                ),
              ),
              const SizedBox(width: Space.x12),
              trailing ??
                  (onTap == null || color != null
                      ? const SizedBox.shrink()
                      : const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A setting with a switch. The whole row toggles it.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ActionRow(
        title: title,
        subtitle: subtitle,
        padding: padding,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}

/// A short message the person needs to see before carrying on.
class Notice extends StatelessWidget {
  const Notice(this.message, {super.key, this.danger = false});
  final String message;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.warning;
    return Container(
      padding: const EdgeInsets.all(Space.x12),
      decoration: BoxDecoration(
        color: danger ? AppColors.dangerSoft : AppColors.warningSoft,
        borderRadius: Corner.control,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, size: 20, color: color),
          const SizedBox(width: Space.x12),
          Expanded(
            child: Text(message, style: AppText.support.copyWith(color: AppColors.text)),
          ),
        ],
      ),
    );
  }
}
