import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';

/// Pick one size. Three to a row; more sizes, or larger text, start another row.
class SizeTiles extends StatelessWidget {
  const SizeTiles({super.key, required this.sizes, required this.selected, required this.onSelected});

  /// Name and full price of each size.
  final List<(String, int)> sizes;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final factor = MediaQuery.textScalerOf(context).scale(10) / 10;
    final perRow = factor > 1.6 ? 1 : (factor > 1.2 ? 2 : 3);
    return Column(
      children: [
        for (var r = 0; r < sizes.length; r += perRow) ...[
          if (r > 0) const SizedBox(height: Space.x8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var c = 0; c < perRow; c++) ...[
                  if (c > 0) const SizedBox(width: Space.x12),
                  Expanded(
                    child: r + c < sizes.length
                        ? _SizeTile(
                            name: sizes[r + c].$1,
                            price: sizes[r + c].$2,
                            selected: sizes[r + c].$1 == selected,
                            onTap: () => onSelected(sizes[r + c].$1),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SizeTile extends StatelessWidget {
  const _SizeTile({required this.name, required this.price, required this.selected, required this.onTap});
  final String name;
  final int price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = AppText.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.text);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: AnimatedContainer(
        duration: Motion.of(context),
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          color: selected ? AppColors.chosen : AppColors.page,
          borderRadius: Corner.tile,
          border: Border.all(color: selected ? AppColors.chosen : AppColors.cardLine),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: Corner.tile,
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.all(Space.x8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(name, textAlign: TextAlign.center, style: style),
                  Text(Money.format(price), textAlign: TextAlign.center, style: style),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An extra to tick, and what it adds. The whole row is the button.
class ExtraRow extends StatelessWidget {
  const ExtraRow({super.key, required this.name, required this.price, required this.selected, required this.onChanged});
  final String name;
  final int price;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: selected,
      child: InkWell(
        borderRadius: Corner.control,
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(!selected);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Space.x48),
          child: Row(
            children: [
              AnimatedContainer(
                duration: Motion.of(context),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: selected ? AppColors.leaf : AppColors.page,
                  borderRadius: const BorderRadius.all(Radius.circular(5)),
                  border: Border.all(color: selected ? AppColors.leaf : AppColors.textMuted, width: 1.5),
                ),
                child: selected ? const Icon(LucideIcons.check, size: 15, color: AppColors.onAccent) : null,
              ),
              const SizedBox(width: Space.x12),
              Expanded(child: Text(name, style: AppText.support)),
              const SizedBox(width: Space.x12),
              Text(Money.format(price), style: AppText.support),
            ],
          ),
        ),
      ),
    ),
  );
}
