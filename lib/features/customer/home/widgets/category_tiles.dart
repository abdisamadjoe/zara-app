import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/net_image.dart';
import '../../../../models/category.dart';

/// Categories as small tiles in one row that scrolls sideways. The chosen one is green.
class CategoryTiles extends StatelessWidget {
  const CategoryTiles({super.key, required this.categories, required this.selected, required this.onSelected});
  final List<FoodCategory> categories;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    // Wider for larger text, so ordinary words still fit on one line.
    final width = MediaQuery.textScalerOf(context).scale(64).clamp(64.0, 128.0);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: PageLayout.margin(context)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, c) in categories.indexed) ...[
              if (i > 0) const SizedBox(width: Space.x12),
              SizedBox(
                width: width,
                child: _Tile(category: c, selected: c.id == selected, onTap: () => onSelected(c.id)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.category, required this.selected, required this.onTap});
  final FoodCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: AnimatedContainer(
      duration: Motion.of(context),
      decoration: BoxDecoration(
        color: selected ? AppColors.chosen : AppColors.page,
        borderRadius: Corner.tile,
        border: Border.all(color: selected ? AppColors.chosen : AppColors.cardLine),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: Corner.tile,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(top: Space.x12, bottom: Space.x8),
            child: Column(
              children: [
                SizedBox(width: 48, height: 40, child: NetImage(category.imageUrl, radius: Corner.tag)),
                const SizedBox(height: Space.x4),
                Text(
                  category.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppText.small.copyWith(fontWeight: FontWeight.w600, color: AppColors.text),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
