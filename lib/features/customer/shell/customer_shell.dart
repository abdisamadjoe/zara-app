import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/zara_icons.dart';
import '../../../core/widgets/app_shell.dart';
import '../orders/providers/order_providers.dart';

class CustomerShell extends ConsumerWidget {
  const CustomerShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = (ref.watch(myOrdersProvider).value ?? const []).any((o) => o.status.isActive);
    return AppShell(
      shell: shell,
      tabs: [
        const ShellTab(LucideIcons.house, 'Home', openIcon: ZaraIcons.house),
        ShellTab(LucideIcons.clipboardList, 'Orders', openIcon: ZaraIcons.orders, dot: active),
        const ShellTab(LucideIcons.heart, 'Favorites', openIcon: ZaraIcons.heart),
        const ShellTab(LucideIcons.userRound, 'Profile', openIcon: ZaraIcons.user),
      ],
    );
  }
}
