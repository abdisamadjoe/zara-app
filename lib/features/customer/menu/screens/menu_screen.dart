import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/dish_card.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/search_field.dart';
import '../../../../core/widgets/tabs.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/food.dart';
import '../../../../core/utils/pricing.dart';
import '../../../../core/widgets/round_button.dart';
import '../../cart/providers/cart_providers.dart';
import '../food_actions.dart';
import '../widgets/menu_filter.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key, this.initialCategory, this.focusSearch = false, this.filter});
  final String? initialCategory;
  final bool focusSearch;

  /// 'offers' starts with only dishes on offer; anything else opens the filter.
  final String? filter;

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final _focus = FocusNode();
  late String? _categoryId = widget.initialCategory;
  late MenuFilter _filter = (sort: MenuSort.name, offersOnly: widget.filter == 'offers');
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.focusSearch) _focus.requestFocus();
      if (widget.filter != null && widget.filter != 'offers') _openFilter();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _openFilter() async {
    final chosen = await showMenuFilter(context, _filter);
    if (chosen != null && mounted) setState(() => _filter = chosen);
  }

  bool _matches(Food f) =>
      _query.isEmpty || f.name.toLowerCase().contains(_query) || f.description.toLowerCase().contains(_query);

  /// The dishes of one category, searched, filtered and sorted.
  List<Food> _pick(List<Food> foods, String categoryId, int Function(Food) price) {
    final list = foods
        .where((f) => f.categoryId == categoryId && _matches(f) && (!_filter.offersOnly || price(f) < f.price))
        .toList();
    int byName(Food a, Food b) => a.name.compareTo(b.name);
    list.sort(
      (a, b) => switch (_filter.sort) {
        MenuSort.name => byName(a, b),
        MenuSort.popular => a.isPopular == b.isPopular ? byName(a, b) : (a.isPopular ? -1 : 1),
        MenuSort.cheapest => price(a).compareTo(price(b)),
        MenuSort.dearest => price(b).compareTo(price(a)),
      },
    );
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(activeCategoriesProvider).value ?? const [];
    final offers = ref.watch(liveOffersProvider);
    final inCart = ref.watch(cartCountProvider);
    final side = PageLayout.margin(context);
    // Categories can disappear while this screen is open.
    final selected = categories.any((c) => c.id == _categoryId) ? _categoryId : null;

    return Scaffold(
      appBar: PageBar(
        'Menu',
        alwaysBack: true,
        actions: [
          RoundButton(
            tooltip: inCart == 0 ? 'Cart, empty' : 'Cart, $inCart ${inCart == 1 ? 'dish' : 'dishes'}',
            icon: LucideIcons.shoppingBag,
            dot: inCart > 0,
            onPressed: () => context.push('/cart'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, Space.x4, side, Space.x4),
            child: SearchField(
              hint: 'Search for food, drinks...',
              focusNode: _focus,
              onChanged: (q) => setState(() => _query = q),
              trailing: IconButton(
                tooltip: 'Sort and filter',
                icon: Icon(
                  LucideIcons.settings2,
                  size: 20,
                  color: _filter == noFilter ? AppColors.text : AppColors.accent,
                ),
                onPressed: _openFilter,
              ),
            ),
          ),
          FilterTabs<String?>(
            items: [(null, 'All'), for (final c in categories) (c.id, c.name)],
            selected: selected,
            onSelected: (id) => setState(() => _categoryId = id),
          ),
          Expanded(
            child: AsyncView(
              value: ref.watch(visibleFoodsProvider),
              onRetry: () => ref.invalidate(menuFoodsProvider),
              loading: SingleChildScrollView(
                child: Padding(
                  padding: PageLayout.insets(context, top: Space.x16),
                  child: const DishGridSkeleton(count: 6),
                ),
              ),
              builder: (foods) {
                final groups = [
                  for (final c in categories)
                    if (selected == null || selected == c.id)
                      (c.name, _pick(foods, c.id, (f) => Pricing.finalUnitPrice(f, offers))),
                ].where((g) => g.$2.isNotEmpty).toList();

                if (groups.isEmpty && _query.isEmpty && _filter.offersOnly) {
                  return EmptyState(
                    icon: LucideIcons.tag,
                    title: 'Nothing on offer here right now',
                    actionLabel: 'Show every dish',
                    onAction: () => setState(() => _filter = noFilter),
                  );
                }
                if (groups.isEmpty) {
                  return _query.isEmpty
                      ? const EmptyState(
                          icon: LucideIcons.utensils,
                          title: 'No dishes here yet',
                          message: 'Choose another category to see what is available.',
                        )
                      : EmptyState(
                          icon: LucideIcons.searchX,
                          title: 'Nothing matches "$_query"',
                          message: selected == null
                              ? 'Try another word.'
                              : 'Try another word, or search the whole menu.',
                          actionLabel: selected == null ? null : 'Search all dishes',
                          onAction: () => setState(() => _categoryId = null),
                        );
                }
                return CustomScrollView(
                  key: PageStorageKey('menu-$selected'),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    for (final (name, dishes) in groups) ...[
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(side, Space.x16, side, 0),
                        sliver: SliverToBoxAdapter(
                          child: selected == null ? SectionTitle(name) : const SizedBox.shrink(),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(side, selected == null ? Space.x4 : 0, side, Space.x16),
                        sliver: DishGrid(
                          count: dishes.length,
                          builder: (i) => LiveDishCard(food: dishes[i]),
                        ),
                      ),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: Space.x16)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
