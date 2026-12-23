import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/food.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';
import '../theme/zara_icons.dart';
import 'feedback.dart';
import 'net_image.dart';
import 'price_text.dart';

/// A dish on a card: food, name, price, a heart to keep it and a plus to add one to the cart.
class DishCard extends StatelessWidget {
  const DishCard({
    super.key,
    required this.food,
    required this.finalPrice,
    required this.inCart,
    required this.favorite,
    required this.onTap,
    required this.onAdd,
    required this.onFavorite,
  });

  final Food food;
  final int finalPrice;
  final int inCart;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MergeSemantics(
          child: Material(
            color: AppColors.page,
            shape: const RoundedRectangleBorder(
              borderRadius: Corner.tile,
              side: BorderSide(color: AppColors.cardLine),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 1.52,
                    child: NetImage(food.imageUrl, cutoutPadding: const EdgeInsets.fromLTRB(24, Space.x8, 24, 0)),
                  ),
                  Padding(
                    // Room on the right for the plus.
                    padding: const EdgeInsets.fromLTRB(Space.x12, Space.x8, 0, Space.x12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: Space.x12),
                          child: Text(food.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.name),
                        ),
                        const SizedBox(height: Space.x4),
                        Padding(
                          padding: const EdgeInsets.only(right: 44),
                          child: PriceText(price: finalPrice, original: food.price, style: AppText.name),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: _HeartButton(name: food.name, on: favorite, onTap: onFavorite),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: _AddButton(name: food.name, count: inCart, onAdd: onAdd),
        ),
      ],
    );
  }
}

class _HeartButton extends StatelessWidget {
  const _HeartButton({required this.name, required this.on, required this.onTap});
  final String name;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: on,
    label: 'Keep $name in favorites',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      // The white circle only shows over an ordinary photo.
      child: SizedBox.square(
        dimension: Space.x48,
        child: Align(
          alignment: const Alignment(0.5, -0.5),
          child: DecoratedBox(
            decoration: const BoxDecoration(color: AppColors.page, shape: BoxShape.circle),
            child: Padding(
              padding: const EdgeInsets.all(Space.x4),
              child: Icon(
                on ? ZaraIcons.heart : LucideIcons.heart,
                size: 20,
                color: on ? AppColors.leaf : AppColors.text,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Turns into a tick for a moment, so it is clear the dish went in.
class _AddButton extends StatefulWidget {
  const _AddButton({required this.name, required this.count, required this.onAdd});
  final String name;
  final int count;
  final VoidCallback onAdd;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _add() {
    HapticFeedback.selectionClick();
    widget.onAdd();
    _timer?.cancel();
    setState(() => _timer = Timer(const Duration(milliseconds: 900), () => setState(() => _timer = null)));
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.count > 0 ? 'Add another ${widget.name}, ${widget.count} in cart' : 'Add ${widget.name} to cart',
    excludeSemantics: true,
    onTap: _add,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _add,
      // 48 to touch, 26 to see.
      child: SizedBox.square(
        dimension: Space.x48,
        child: Align(
          alignment: const Alignment(0.1, 0.1),
          child: Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(color: AppColors.leaf, borderRadius: BorderRadius.all(Radius.circular(8))),
            child: AnimatedSwitcher(
              duration: Motion.of(context),
              child: Icon(
                _timer == null ? LucideIcons.plus : LucideIcons.check,
                key: ValueKey(_timer == null),
                size: 18,
                color: AppColors.onAccent,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Dishes in columns. Cards in a row are as tall as the one with the most text, so large text never clips.
class DishGrid extends StatelessWidget {
  const DishGrid({super.key, required this.count, required this.builder});
  final int count;
  final Widget Function(int index) builder;

  /// Two on phones, three from 600 wide.
  static int columnsFor(BuildContext context) => MediaQuery.sizeOf(context).width >= 600 ? 3 : 2;

  @override
  Widget build(BuildContext context) {
    final columns = columnsFor(context);
    final rows = (count / columns).ceil();
    return SliverList.separated(
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: Space.x12),
      itemBuilder: (_, r) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) const SizedBox(width: Space.x12),
              Expanded(child: r * columns + c < count ? builder(r * columns + c) : const SizedBox.shrink()),
            ],
          ],
        ),
      ),
    );
  }
}

class DishGridSkeleton extends StatelessWidget {
  const DishGridSkeleton({super.key, this.count = 4});
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Column(
      children: [
        for (var r = 0; r < count / 2; r++)
          const Padding(
            padding: EdgeInsets.only(bottom: Space.x12),
            child: Row(
              children: [
                Expanded(child: _CardSkeleton()),
                SizedBox(width: Space.x12),
                Expanded(child: _CardSkeleton()),
              ],
            ),
          ),
      ],
    ),
  );
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();
  @override
  Widget build(BuildContext context) => const AspectRatio(aspectRatio: 1, child: SkeletonBox(radius: Corner.tile));
}
