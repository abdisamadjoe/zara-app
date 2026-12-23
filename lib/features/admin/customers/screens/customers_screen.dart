import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/search_field.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/app_user.dart';
import '../../providers/admin_providers.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});
  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final side = PageLayout.margin(context);
    return Scaffold(
      appBar: const PageBar('Customers'),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, Space.x8),
            child: SearchField(hint: 'Name, phone or email', onChanged: (q) => setState(() => _query = q)),
          ),
          Expanded(
            child: AsyncView<List<AppUser>>(
              value: ref.watch(customersProvider),
              onRetry: () => ref.invalidate(customersProvider),
              builder: (all) {
                final list = all
                    .where(
                      (u) =>
                          _query.isEmpty ||
                          u.name.toLowerCase().contains(_query) ||
                          u.phone.contains(_query) ||
                          u.email.toLowerCase().contains(_query),
                    )
                    .toList();
                if (list.isEmpty) {
                  return all.isEmpty
                      ? const EmptyState(
                          icon: LucideIcons.users,
                          title: 'No customers yet',
                          message: 'People show up here once they create an account.',
                        )
                      : EmptyState(icon: LucideIcons.searchX, title: 'Nobody matches "$_query"');
                }
                return ListView.separated(
                  padding: PageLayout.insets(context, top: 0),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, i) {
                    final u = list[i];
                    return ActionRow(
                      title: u.name.isEmpty ? 'No name' : u.name,
                      subtitle: u.phone.isNotEmpty ? u.phone : u.email,
                      onTap: () => context.push('/admin/customers/${u.uid}'),
                      trailing: u.isBlocked
                          ? Text('Blocked', style: AppText.label.copyWith(color: AppColors.danger))
                          : Text(u.orderCount == 1 ? '1 order' : '${u.orderCount} orders', style: AppText.support),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
