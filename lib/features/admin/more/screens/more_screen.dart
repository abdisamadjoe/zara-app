import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../auth/providers/auth_providers.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    return Scaffold(
      appBar: const PageBar('More'),
      body: ListView(
        padding: PageLayout.insets(context, top: 0),
        children: [
          ActionRow(icon: LucideIcons.chartColumn, title: 'Reports', onTap: () => context.push('/admin/reports')),
          const Divider(),
          ActionRow(icon: LucideIcons.users, title: 'Customers', onTap: () => context.push('/admin/customers')),
          const Divider(),
          ActionRow(icon: LucideIcons.tag, title: 'Offers', onTap: () => context.push('/admin/offers')),
          const Divider(),
          ActionRow(icon: LucideIcons.layoutList, title: 'Categories', onTap: () => context.push('/admin/categories')),
          const Divider(),
          ActionRow(
            icon: LucideIcons.store,
            title: 'Restaurant settings',
            onTap: () => context.push('/admin/settings'),
          ),
          const SizedBox(height: Space.x32),
          ActionRow(
            icon: LucideIcons.logOut,
            title: 'Log out',
            subtitle: user == null ? null : (user.name.isEmpty ? user.email : user.name),
            color: AppColors.danger,
            onTap: () async {
              if (await confirm(
                context,
                title: 'Log out?',
                message: 'This phone stops getting new-order alerts.',
                confirmLabel: 'Log out',
                danger: true,
              )) {
                await signOut(ref);
              }
            },
          ),
        ],
      ),
    );
  }
}
