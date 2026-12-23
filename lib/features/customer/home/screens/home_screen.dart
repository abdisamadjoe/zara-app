import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/dish_card.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../models/category.dart';
import '../../../../models/food.dart';
import '../../menu/food_actions.dart';
import '../widgets/category_tiles.dart';
import '../widgets/home_header.dart';
import '../widgets/offer_banner.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Null until a category is tapped.
  String? _categoryId;

  /// What is popular, in the order of the categories. Tapping a category puts all of its dishes in front.
  List<Food> _ordered(List<Food> foods, List<FoodCategory> categories) {
    final popular = [for (final c in categories) ...foods.where((f) => f.isPopular && f.categoryId == c.id)];
    final tapped = foods.where((f) => f.categoryId == _categoryId).toList();
    final list = [
      ...tapped.where((f) => f.isPopular),
      ...tapped.where((f) => !f.isPopular),
      ...popular.where((f) => f.categoryId != _categoryId),
    ];
    return list.isEmpty ? foods.take(6).toList() : list;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value;
    final offers = ref.watch(liveOffersProvider).where((o) => o.code.isEmpty).toList();
    final categories = ref.watch(activeCategoriesProvider).value ?? const <FoodCategory>[];
    final foods = ref.watch(visibleFoodsProvider);
    final side = PageLayout.margin(context);
    final closed = settings != null && (!settings.isOpen || !settings.exists);
    // Categories can disappear while this screen is open.
    final chosen = categories.where((c) => c.id == _categoryId).firstOrNull ?? categories.firstOrNull;

    Widget boxed(Widget child, {double top = 0}) => SliverToBoxAdapter(
      child: Padding(padding: EdgeInsets.fromLTRB(side, top, side, 0), child: child),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(menuFoodsProvider);
            ref.invalidate(categoriesProvider);
            ref.invalidate(offersProvider);
          },
          child: CustomScrollView(
            slivers: [
              // Stays in place, so the cart is always one tap away.
              PinnedHeaderSliver(
                child: ColoredBox(
                  color: AppColors.page,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(side, Space.x4, side, Space.x4),
                    child: const HomeHeader(),
                  ),
                ),
              ),
              boxed(top: Space.x8, const _Headline()),
              boxed(top: Space.x16, const HomeSearch()),
              if (closed)
                boxed(
                  top: Space.x16,
                  Notice(
                    settings.openingHours.isEmpty
                        ? 'Zara is closed right now. You can still look through the menu.'
                        : 'Zara is closed right now. Opening hours: ${settings.openingHours}',
                  ),
                ),
              if (offers.isNotEmpty) SliverToBoxAdapter(child: OfferBanners(offers: offers)),
              if (categories.isNotEmpty) ...[
                boxed(
                  top: Space.x8,
                  SectionTitle('Categories', actionLabel: 'See All', onAction: () => context.push('/menu')),
                ),
                SliverToBoxAdapter(
                  child: CategoryTiles(
                    categories: categories,
                    selected: chosen?.id,
                    onSelected: (id) => setState(() => _categoryId = id),
                  ),
                ),
              ],
              boxed(
                top: Space.x8,
                SectionTitle(
                  'Popular Now',
                  actionLabel: 'See All',
                  onAction: () => context.push(chosen == null ? '/menu' : '/menu?category=${chosen.id}'),
                ),
              ),
              foods.when(
                loading: () => boxed(const DishGridSkeleton()),
                error: (e, _) => SliverToBoxAdapter(
                  child: ErrorView(error: e, onRetry: () => ref.invalidate(menuFoodsProvider)),
                ),
                data: (all) {
                  final list = _ordered(all, categories);
                  if (list.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: EmptyState(
                        icon: LucideIcons.utensils,
                        title: 'The menu is empty for now',
                        message: 'Dishes show up here as soon as the restaurant adds them.',
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(side, 0, side, Space.x24),
                    sliver: DishGrid(
                      count: list.length,
                      builder: (i) => LiveDishCard(key: ValueKey(list[i].id), food: list[i]),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: const Text.rich(
      TextSpan(
        text: 'Good Food,\nMade ',
        children: [
          TextSpan(
            text: 'Fresh',
            style: TextStyle(color: AppColors.leaf),
          ),
        ],
      ),
      style: AppText.display,
    ),
  );
}
