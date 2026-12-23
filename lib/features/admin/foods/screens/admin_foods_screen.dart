import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/net_image.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../core/widgets/search_field.dart';
import '../../../../core/widgets/tabs.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/food.dart';
import '../../../../services/service_providers.dart';

class AdminFoodsScreen extends ConsumerStatefulWidget {
  const AdminFoodsScreen({super.key});
  @override
  ConsumerState<AdminFoodsScreen> createState() => _AdminFoodsScreenState();
}

class _AdminFoodsScreenState extends ConsumerState<AdminFoodsScreen> {
  String _query = '';
  String? _categoryId;

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const [];
    final names = {for (final c in cats) c.id: c.name};
    final selected = names.containsKey(_categoryId) ? _categoryId : null;
    final side = PageLayout.margin(context);

    return Scaffold(
      appBar: PageBar(
        'Menu',
        actions: [TextButton(onPressed: () => context.push('/admin/categories'), child: const Text('Categories'))],
      ),
      bottomNavigationBar: cats.isEmpty
          ? null
          : BottomBar(
              child: PrimaryButton(label: 'Add dish', onPressed: () => context.push('/admin/food/new')),
            ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, Space.x4),
            child: SearchField(hint: 'Search dishes', onChanged: (q) => setState(() => _query = q)),
          ),
          FilterTabs<String?>(
            items: [(null, 'All'), for (final c in cats) (c.id, c.name)],
            selected: selected,
            onSelected: (id) => setState(() => _categoryId = id),
          ),
          Expanded(
            child: AsyncView<List<Food>>(
              value: ref.watch(allFoodsProvider),
              onRetry: () => ref.invalidate(allFoodsProvider),
              loading: const SkeletonRows(photo: true),
              builder: (foods) {
                if (cats.isEmpty) {
                  return EmptyState(
                    icon: LucideIcons.layoutList,
                    title: 'Start with a category',
                    message: 'Every dish belongs to one, for example Breakfast or Drinks.',
                    actionLabel: 'Add a category',
                    onAction: () => context.push('/admin/categories'),
                  );
                }
                final list = foods
                    .where((f) => selected == null || f.categoryId == selected)
                    .where((f) => _query.isEmpty || f.name.toLowerCase().contains(_query))
                    .toList();
                if (list.isEmpty) {
                  return EmptyState(
                    icon: _query.isEmpty ? LucideIcons.utensils : LucideIcons.searchX,
                    title: _query.isEmpty ? 'No dishes here yet' : 'Nothing matches "$_query"',
                    message: _query.isEmpty
                        ? 'Add dish puts the first one on the menu.'
                        : 'Try another word or category.',
                  );
                }
                return ListView.separated(
                  padding: PageLayout.insets(context, top: 0),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, i) => _DishRow(food: list[i], category: names[list[i].categoryId]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DishRow extends ConsumerWidget {
  const _DishRow({required this.food, required this.category});
  final Food food;
  final String? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () => context.push('/admin/food/${food.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x12),
        child: Row(
          children: [
            Opacity(
              opacity: food.isAvailable ? 1 : 0.4,
              child: SizedBox(width: 64, height: 64, child: NetImage(food.imageUrl, radius: Corner.photo)),
            ),
            const SizedBox(width: Space.x12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.item),
                  Text(
                    [
                      category ?? 'No category',
                      if (food.isPopular) 'popular',
                      if (!food.isAvailable) 'hidden',
                    ].join(', '),
                    style: AppText.support,
                  ),
                  PriceText(price: food.basePrice, original: food.price, style: AppText.support),
                ],
              ),
            ),
            const SizedBox(width: Space.x8),
            Semantics(
              label: '${food.name} available',
              child: Switch(
                value: food.isAvailable,
                onChanged: (v) => attempt(context, () => ref.read(menuRepositoryProvider).setFoodAvailable(food.id, v)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
