import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/utils/money.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../models/order.dart';
import '../providers/admin_providers.dart';

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key, required this.shell});
  final StatefulNavigationShell shell;
  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  Set<String>? _seen;

  /// In-app alert for new orders while the admin has the app open.
  /// Pushes cover the closed-app case.
  void _onPlaced(List<AppOrder> orders) {
    final ids = orders.map((o) => o.id).toSet();
    final seen = _seen;
    _seen = ids;
    if (seen == null) return;
    final fresh = orders.where((o) => !seen.contains(o.id)).toList();
    if (fresh.isEmpty) return;
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
    final o = fresh.first;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(
            fresh.length == 1
                ? 'New order from ${o.customerName}, ${Money.format(o.total)}'
                : '${fresh.length} new orders',
          ),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => fresh.length == 1 ? context.push('/admin/order/${o.id}') : context.go('/admin/orders'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(adminOrdersProvider(OrderStatus.placed), (_, next) {
      final list = next.value;
      if (list != null) _onPlaced(list);
    });
    final pending = ref.watch(adminOrdersProvider(OrderStatus.placed)).value?.length ?? 0;

    return AppShell(
      shell: widget.shell,
      tabs: [
        const ShellTab(LucideIcons.layoutDashboard, 'Dashboard'),
        ShellTab(LucideIcons.receiptText, 'Orders', badge: pending),
        const ShellTab(LucideIcons.utensils, 'Menu'),
        const ShellTab(LucideIcons.ellipsis, 'More'),
      ],
    );
  }
}
