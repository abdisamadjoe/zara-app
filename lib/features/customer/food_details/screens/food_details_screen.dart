import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/zara_icons.dart';
import '../../../../core/utils/pricing.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/green_page.dart';
import '../../../../core/widgets/net_image.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../core/widgets/round_button.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../models/food.dart';
import '../../cart/providers/cart_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../widgets/dish_facts.dart';
import '../widgets/dish_options.dart';
import '../widgets/price_pill.dart';

class FoodDetailsScreen extends ConsumerStatefulWidget {
  const FoodDetailsScreen({super.key, required this.foodId});
  final String foodId;
  @override
  ConsumerState<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends ConsumerState<FoodDetailsScreen> {
  int _qty = 1;
  String? _size;
  final _extras = <String>{};

  @override
  Widget build(BuildContext context) {
    final food = ref.watch(foodProvider(widget.foodId));
    final loaded = food.value;
    if (loaded != null) return _buildFood(loaded);
    return Scaffold(
      appBar: const PageBar('Dish', alwaysBack: true),
      body: AsyncView<Food?>(
        value: food,
        onRetry: () => ref.invalidate(foodProvider(widget.foodId)),
        builder: (_) => EmptyState(
          icon: LucideIcons.utensils,
          title: 'This dish is no longer on the menu',
          actionLabel: 'See the menu',
          onAction: () => context.push('/menu'),
        ),
      ),
    );
  }

  void _add(Food food, String size, List<String> extras) {
    ref.read(cartProvider.notifier).add(food, qty: _qty, size: size, extras: extras);
    showSnack(context, '$_qty × ${food.name} in your cart');
    context.pop();
  }

  Widget _buildFood(Food food) {
    final percent = Pricing.offerPercent(food, ref.watch(liveOffersProvider));
    int afterOffer(int price) => price - Pricing.percentOf(price, percent);

    // The owner can change sizes and extras while this page is open, so only keep choices that still exist.
    final size = food.sizes.any((s) => s.name == _size) ? _size! : food.normalSize;
    final extras = [
      for (final e in food.extras)
        if (_extras.contains(e.name)) e.name,
    ];
    final full = Pricing.unitPrice(food, size: size, extras: extras) ?? food.basePrice;
    final favorite = ref.watch(favoriteIdsProvider).value?.contains(food.id) ?? false;
    final side = PageLayout.margin(context);
    final screen = MediaQuery.sizeOf(context);
    final deliveryTime = ref.watch(settingsProvider).value?.deliveryTime ?? '';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            // A whole number, so the photo and the sheet meet without a seam.
            expandedHeight: (screen.width * 0.79).clamp(200, screen.height * 0.4).roundToDouble(),
            pinned: true,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.green200,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            titleSpacing: side - 2,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const RoundBack(),
                RoundButton(
                  tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
                  icon: favorite ? ZaraIcons.heart : LucideIcons.heart,
                  color: favorite ? AppColors.leaf : AppColors.text,
                  onPressed: () => attempt(context, () => toggleFavorite(ref, food.id)),
                ),
              ],
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.green200, AppColors.green300],
                  ),
                ),
                child: NetImage(
                  food.imageUrl,
                  cutoutPadding: EdgeInsets.fromLTRB(
                    Space.x32,
                    MediaQuery.paddingOf(context).top + Space.x24,
                    Space.x32,
                    Space.x32,
                  ),
                ),
              ),
            ),
            // The white sheet's rounded top, over the end of the photo.
            bottom: const PreferredSize(preferredSize: Size.fromHeight(SheetTop.height), child: SheetTop()),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, Space.x4, side, Space.x24),
            sliver: SliverList.list(
              children: [
                _TitleAndPrice(
                  food: food,
                  price: PricePill(
                    price: afterOffer(full) * _qty,
                    original: (full + food.price - food.basePrice) * _qty,
                    quantity: _qty,
                  ),
                ),
                DishFacts(rating: food.rating, deliveryTime: deliveryTime, calories: food.calories),
                if (food.sizes.isNotEmpty) ...[
                  const SizedBox(height: Space.x16),
                  const SectionTitle('Choose Size'),
                  const SizedBox(height: Space.x4),
                  SizeTiles(
                    sizes: [for (final s in food.sizes) (s.name, afterOffer(food.basePrice + s.adds))],
                    selected: size,
                    onSelected: (s) => setState(() => _size = s),
                  ),
                ],
                if (food.extras.isNotEmpty) ...[
                  const SizedBox(height: Space.x16),
                  const SectionTitle('Add Extras'),
                  for (final e in food.extras)
                    ExtraRow(
                      name: e.name,
                      price: afterOffer(e.adds),
                      selected: extras.contains(e.name),
                      onChanged: (on) => setState(() => on ? _extras.add(e.name) : _extras.remove(e.name)),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        line: false,
        child: Row(
          children: [
            QuantityStepper(value: _qty, onChanged: (v) => setState(() => _qty = v)),
            const SizedBox(width: Space.x16),
            Expanded(
              child: PrimaryButton(
                label: 'Add to Cart',
                icon: LucideIcons.shoppingCart,
                onPressed: () => _add(food, size, extras),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleAndPrice extends StatelessWidget {
  const _TitleAndPrice({required this.food, required this.price});
  final Food food;
  final Widget price;

  @override
  Widget build(BuildContext context) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(food.name, style: AppText.title)),
        if (food.description.isNotEmpty) ...[
          const SizedBox(height: Space.x4),
          Text(food.description, style: AppText.support),
        ],
      ],
    );
    // Side by side while the name has room; at large text sizes the price goes underneath.
    if (MediaQuery.textScalerOf(context).scale(10) > 14) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          words,
          const SizedBox(height: Space.x12),
          price,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: words),
        const SizedBox(width: Space.x16),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.4),
          child: price,
        ),
      ],
    );
  }
}
