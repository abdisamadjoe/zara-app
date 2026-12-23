import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// The one main action on a screen. Full width; ignores taps while [loading].
/// With [figure], the label sits left and the amount right, like a docket line.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.figure,
    this.icon,
    this.endIcon,
  });

  final String label;
  final String? figure;
  final VoidCallback? onPressed;
  final bool loading;

  /// In front of the label.
  final IconData? icon;

  /// At the far right, with the label still in the middle.
  final IconData? endIcon;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (loading) {
      child = Semantics(
        label: '$label, in progress',
        child: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.textMuted)),
      );
    } else if (figure != null) {
      // The amount drops below the label when both no longer fit on one line.
      child = SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: Space.x12,
          children: [
            Text(label),
            Text(figure!, style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
          ],
        ),
      );
    } else if (endIcon != null) {
      child = Row(
        children: [
          // As wide as the icon, so the label stays in the middle.
          const SizedBox(width: 22),
          Expanded(child: Text(label, textAlign: TextAlign.center)),
          Icon(endIcon, size: 22),
        ],
      );
    } else if (icon != null) {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: Space.x8),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      );
    } else {
      child = Text(label, textAlign: TextAlign.center);
    }
    return SizedBox(
      width: double.infinity,
      child: FilledButton(onPressed: loading ? null : onPressed, child: child),
    );
  }
}

/// A quieter full-width action.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.danger = false, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final bool danger;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      style: danger ? OutlinedButton.styleFrom(foregroundColor: AppColors.danger) : null,
      onPressed: onPressed,
      child: icon == null
          ? Text(label, textAlign: TextAlign.center)
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: Space.x8),
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    ),
  );
}

/// Holds the screen's main action at the bottom, above the system bar.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child, this.line = true});
  final Widget child;

  /// A hairline above it, for pages of plain rows. Pages made of cards do without.
  final bool line;

  @override
  Widget build(BuildContext context) {
    final side = PageLayout.margin(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.page,
        border: line ? const Border(top: BorderSide(color: AppColors.line)) : null,
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: EdgeInsets.fromLTRB(side, Space.x12, side, Space.x12), child: child),
      ),
    );
  }
}

/// Minus, a number, plus, in a pill. From 1 to 99.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({super.key, required this.value, required this.onChanged, this.slim = false});

  final int value;
  final ValueChanged<int> onChanged;

  /// A lower pill for cart lines. The buttons stay 48 to touch.
  final bool slim;

  @override
  Widget build(BuildContext context) {
    void set(int v) {
      HapticFeedback.selectionClick();
      onChanged(v);
    }

    IconButton button(String tooltip, IconData icon, int next, bool enabled) => IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: slim ? 16 : 18),
      style: IconButton.styleFrom(disabledForegroundColor: AppColors.textMuted),
      onPressed: enabled ? () => set(next) : null,
    );

    return Stack(
      children: [
        Positioned.fill(
          top: slim ? 6 : 0,
          bottom: slim ? 6 : 0,
          child: const DecoratedBox(
            decoration: ShapeDecoration(
              color: AppColors.page,
              shape: StadiumBorder(side: BorderSide(color: AppColors.sunken)),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: slim ? Space.x48 : 52),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              button('One less', LucideIcons.minus, value - 1, value > 1),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 20),
                child: Semantics(
                  label: 'Quantity $value',
                  excludeSemantics: true,
                  child: Text('$value', textAlign: TextAlign.center, style: slim ? AppText.name : AppText.item),
                ),
              ),
              button('One more', LucideIcons.plus, value + 1, value < 99),
            ],
          ),
        ),
      ],
    );
  }
}
