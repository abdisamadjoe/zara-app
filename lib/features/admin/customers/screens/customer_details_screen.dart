import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/phone.dart';
import '../../../../core/widgets/docket.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/app_user.dart';
import '../../../../models/order.dart';
import '../../../../services/service_providers.dart';
import '../../../customer/orders/widgets/order_tile.dart';
import '../../providers/admin_providers.dart';

class CustomerDetailsScreen extends ConsumerWidget {
  const CustomerDetailsScreen({super.key, required this.uid});
  final String uid;

  Future<void> _setBlocked(BuildContext context, WidgetRef ref, AppUser user, bool blocked) async {
    if (blocked &&
        !await confirm(
          context,
          title: 'Block ${user.name}?',
          message: 'They are logged out and cannot place orders until you unblock them.',
          confirmLabel: 'Block',
          danger: true,
        )) {
      return;
    }
    if (context.mounted) await attempt(context, () => ref.read(userRepositoryProvider).setBlocked(uid, blocked));
  }

  Future<void> _makeStaff(BuildContext context, WidgetRef ref, AppUser user) async {
    final ok = await confirm(
      context,
      title: 'Make ${user.name} staff?',
      message: 'They can manage the menu, orders, customers and settings.',
      confirmLabel: 'Make staff',
    );
    if (!ok || !context.mounted) return;
    final done = await attempt(
      context,
      () => ref.read(functionsProvider).httpsCallable('setAdminRole').call({'uid': uid, 'admin': true}),
    );
    if (done && context.mounted) {
      showSnack(context, '${user.name} is now staff');
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customersProvider);
    final user = customers.value?.where((u) => u.uid == uid).firstOrNull;
    return Scaffold(
      appBar: PageBar(user == null || user.name.isEmpty ? 'Customer' : user.name),
      body: user == null
          ? AsyncView<List<AppUser>>(
              value: customers,
              onRetry: () => ref.invalidate(customersProvider),
              builder: (_) => const EmptyState(icon: LucideIcons.user, title: 'This customer was not found'),
            )
          : _body(context, ref, user),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, AppUser user) {
    final orders = ref.watch(customerOrdersProvider(uid));
    final delivered = (orders.value ?? const <AppOrder>[]).where((o) => o.status == OrderStatus.delivered);
    return ListView(
      padding: PageLayout.insets(context, top: 0),
      children: [
        if (user.phone.isNotEmpty)
          ActionRow(icon: LucideIcons.phone, title: user.phone, onTap: () => callPhone(context, user.phone)),
        if (user.phone.isNotEmpty && user.email.isNotEmpty) const Divider(),
        if (user.email.isNotEmpty) ActionRow(icon: LucideIcons.mail, title: user.email),
        const SizedBox(height: Space.x12),
        Docket(
          groups: [
            [
              if (user.createdAt != null) DocketRow('Customer since', Dates.day(user.createdAt!)),
              DocketRow('Orders', '${user.orderCount}'),
            ],
            [
              DocketRow(
                'Spent on delivered orders',
                Money.format(delivered.fold(0, (s, o) => s + o.total)),
                total: true,
              ),
            ],
          ],
        ),
        const SizedBox(height: Space.x24),
        const SectionTitle('Orders'),
        orders.when(
          loading: () => const SkeletonBox(height: 96, radius: Corner.photo),
          error: (e, _) => Text(friendlyError(e), style: AppText.support),
          data: (list) => list.isEmpty
              ? const Text('No orders yet', style: AppText.support)
              : Column(
                  children: [
                    for (final (i, o) in list.indexed) ...[
                      if (i > 0) const Divider(),
                      OrderTile(order: o, onTap: () => context.push('/admin/order/${o.id}')),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: Space.x24),
        const SectionTitle('Access'),
        SwitchRow(
          title: 'Blocked',
          subtitle: 'A blocked customer cannot log in or order',
          value: user.isBlocked,
          onChanged: (v) => _setBlocked(context, ref, user, v),
        ),
        const Divider(),
        ActionRow(
          title: 'Make staff',
          subtitle: 'Gives them this admin area',
          onTap: () => _makeStaff(context, ref, user),
          trailing: const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
