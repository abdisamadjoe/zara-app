import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/dish_card.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../menu/food_actions.dart';
import '../providers/profile_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(favoriteIdsProvider).value ?? const {};
    return Scaffold(
      appBar: const PageBar('Favorites'),
      body: AsyncView(
        value: ref.watch(visibleFoodsProvider),
        onRetry: () => ref.invalidate(menuFoodsProvider),
        loading: SingleChildScrollView(
          child: Padding(padding: PageLayout.insets(context), child: const DishGridSkeleton()),
        ),
        builder: (foods) {
          final list = foods.where((f) => ids.contains(f.id)).toList();
          if (list.isEmpty) {
            return EmptyState(
              icon: LucideIcons.heart,
              title: 'No favorites yet',
              message: 'Tap the heart on a dish to keep it here.',
              actionLabel: 'See the menu',
              onAction: () => context.push('/menu'),
            );
          }
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: PageLayout.insets(context),
                sliver: DishGrid(
                  count: list.length,
                  builder: (i) => LiveDishCard(food: list[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
