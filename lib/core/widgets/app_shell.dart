import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

class ShellTab {
  const ShellTab(this.icon, this.label, {this.badge = 0, this.dot = false, this.openIcon});
  final IconData icon;

  /// The filled version shown while the tab is open.
  final IconData? openIcon;
  final String label;
  final int badge;

  /// Something is going on here, without saying how much.
  final bool dot;
}

/// Bottom bar on phones, a rail on tablets. Used by both the customer and admin areas.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.tabs});
  final StatefulNavigationShell shell;
  final List<ShellTab> tabs;

  void _go(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);

  Widget _icon(ShellTab t, {bool open = false}) => Badge(
    isLabelVisible: t.badge > 0 || t.dot,
    backgroundColor: t.dot ? AppColors.leaf : null,
    smallSize: 8,
    label: t.dot ? null : Text(t.badge > 99 ? '99+' : '${t.badge}'),
    child: Icon(open ? t.openIcon ?? t.icon : t.icon),
  );

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= PageLayout.railFrom) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _go,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final t in tabs)
                    NavigationRailDestination(icon: _icon(t), selectedIcon: _icon(t, open: true), label: Text(t.label)),
                ],
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.line),
            Expanded(child: shell),
          ],
        ),
      );
    }
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _go,
          destinations: [
            for (final t in tabs)
              NavigationDestination(icon: _icon(t), selectedIcon: _icon(t, open: true), label: t.label),
          ],
        ),
      ),
    );
  }
}
