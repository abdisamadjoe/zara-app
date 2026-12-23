import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/green_page.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../models/order.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../menu/food_actions.dart';
import '../../orders/providers/order_providers.dart';
import '../../orders/widgets/order_cards.dart';
import '../providers/profile_providers.dart';
import '../widgets/picture_picker.dart';

/// Who is signed in, the way to their things, and the last order to repeat.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logOut(BuildContext context, WidgetRef ref) async {
    if (await confirm(
      context,
      title: 'Log out?',
      message: 'Your cart stays on this phone.',
      confirmLabel: 'Log Out',
      danger: true,
    )) {
      await signOut(ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final contact = user == null ? '' : (user.phone.isNotEmpty ? user.phone : user.email);
    final orders = ref.watch(myOrdersProvider).value;
    final last = orders?.where((o) => o.status == OrderStatus.delivered).firstOrNull;
    final side = PageLayout.margin(context);

    return GreenPage(
      title: const Text('Profile'),
      header: Padding(
        padding: EdgeInsets.fromLTRB(side, Space.x8, side, Space.x24),
        child: Column(
          children: [
            const PictureButton(color: AppColors.page),
            const SizedBox(height: Space.x12),
            Text(user?.name ?? '', textAlign: TextAlign.center, style: AppText.title),
            Text(contact, textAlign: TextAlign.center, style: AppText.support),
            const SizedBox(height: Space.x8),
            TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: AppColors.page,
                foregroundColor: AppColors.text,
                minimumSize: const Size(64, 40),
                padding: const EdgeInsets.symmetric(horizontal: Space.x16),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              onPressed: () => context.push('/profile/edit'),
              icon: const Icon(LucideIcons.pencil, size: 16),
              label: const Text('Edit Details'),
            ),
          ],
        ),
      ),
      children: [
        _Shortcuts([
          // The list holds the latest hundred; the account counts them all.
          _Shortcut(
            LucideIcons.clipboardList,
            orders == null ? null : max(orders.length, user?.orderCount ?? 0),
            'Order',
            'Orders',
            () => context.go('/orders'),
          ),
          _Shortcut(
            LucideIcons.heart,
            ref.watch(favoriteIdsProvider).value?.length,
            'Favorite',
            'Favorites',
            () => context.go('/favorites'),
          ),
          _Shortcut(
            LucideIcons.mapPin,
            ref.watch(addressesProvider).value?.length,
            'Address',
            'Addresses',
            () => context.push('/profile/addresses'),
          ),
        ]),
        if (last != null) ...[
          const SizedBox(height: Space.x24),
          SectionTitle('Last Order', actionLabel: 'See All', onAction: () => context.go('/orders')),
          OrderCard(
            order: last,
            onTap: () => context.push('/order/${last.id}'),
            onAgain: () => orderAgain(context, ref, last),
          ),
        ],
        const SizedBox(height: Space.x24),
        RowCard(
          rows: [
            ActionRow(
              padding: RowCard.inset,
              icon: LucideIcons.circleQuestionMark,
              title: 'Help',
              onTap: () => context.push('/profile/help'),
            ),
            ActionRow(
              padding: RowCard.inset,
              icon: LucideIcons.info,
              title: 'About',
              onTap: () => context.push('/profile/about'),
            ),
            ActionRow(
              padding: RowCard.inset,
              icon: LucideIcons.logOut,
              title: 'Log Out',
              color: AppColors.danger,
              onTap: () => _logOut(context, ref),
            ),
          ],
        ),
      ],
    );
  }
}

class _Shortcut {
  const _Shortcut(this.icon, this.count, this.one, this.many, this.onTap);
  final IconData icon;

  /// Null while loading.
  final int? count;
  final String one;
  final String many;
  final VoidCallback onTap;

  String get label => count == 1 ? one : many;
}

/// Three tiles across; large text gets one to a line.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts(this.items);
  final List<_Shortcut> items;

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 13;
    if (stacked) {
      return RowCard(
        rows: [
          for (final s in items)
            ActionRow(
              padding: RowCard.inset,
              icon: s.icon,
              title: s.count == null ? s.many : '${s.count} ${s.label}',
              onTap: s.onTap,
            ),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in items.indexed) ...[
            if (i > 0) const SizedBox(width: Space.x12),
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  button: true,
                  child: OutlineCard(
                    padding: const EdgeInsets.symmetric(horizontal: Space.x8, vertical: Space.x12),
                    onTap: s.onTap,
                    child: Column(
                      children: [
                        Icon(s.icon, size: 22, color: AppColors.leaf),
                        const SizedBox(height: Space.x8),
                        Text('${s.count ?? ''}', style: AppText.price),
                        Text(s.label, textAlign: TextAlign.center, style: AppText.small),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
