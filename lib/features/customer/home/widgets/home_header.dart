import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/round_button.dart';
import '../../../../core/widgets/user_photo.dart';
import '../../../../models/app_user.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../cart/providers/cart_providers.dart';
import '../../profile/providers/profile_providers.dart';

/// Who is ordering, where it goes, and the cart.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inCart = ref.watch(cartCountProvider);
    return Row(
      children: [
        _Avatar(user: ref.watch(currentUserProvider).value),
        const SizedBox(width: Space.x8),
        const Expanded(child: _DeliverTo()),
        const SizedBox(width: Space.x8),
        RoundButton(
          tooltip: inCart == 0 ? 'Cart, empty' : 'Cart, $inCart ${inCart == 1 ? 'dish' : 'dishes'}',
          icon: LucideIcons.shoppingBag,
          dot: inCart > 0,
          onPressed: () => context.push('/cart'),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.user});
  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Your profile',
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.go('/profile'),
          child: UserPhoto(name: user?.name ?? '', avatar: user?.avatar ?? ''),
        ),
      ),
    );
  }
}

/// Where the food will go. Tapping changes or adds the address.
class _DeliverTo extends ConsumerWidget {
  const _DeliverTo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider).value;
    if (addresses == null) return const SizedBox(height: Space.x48);
    final address = addresses.where((a) => a.isDefault).firstOrNull ?? addresses.firstOrNull;
    // Street and district are enough to recognise it; the rest is on the addresses page.
    final place = address?.details.split(',').take(2).join(',').trim();
    return Semantics(
      button: true,
      label: address == null ? 'Add a delivery address' : 'Deliver to ${address.label}, ${address.details}',
      excludeSemantics: true,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => context.push('/profile/addresses'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Space.x48),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.mapPin, size: 18, color: AppColors.text),
              const SizedBox(width: Space.x4),
              Flexible(
                child: Text(
                  place ?? 'Add your address',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label,
                ),
              ),
              const SizedBox(width: Space.x4),
              const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.text),
            ],
          ),
        ),
      ),
    );
  }
}

/// Looks like the search field on the menu page, and opens it. The sliders open its filter.
class HomeSearch extends StatelessWidget {
  const HomeSearch({super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.page,
    shape: const StadiumBorder(side: BorderSide(color: AppColors.sunken)),
    clipBehavior: Clip.antiAlias,
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: () => context.push('/menu?search=1'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Space.x16, Space.x8, 0, Space.x8),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.search, size: 22, color: AppColors.text),
                      const SizedBox(width: Space.x12),
                      Expanded(
                        child: Text(
                          'Search for food, drinks...',
                          style: AppText.support.copyWith(color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Sort and filter',
          icon: const Icon(LucideIcons.settings2, size: 20),
          onPressed: () => context.push('/menu?filter=1'),
        ),
        const SizedBox(width: Space.x4),
      ],
    ),
  );
}
