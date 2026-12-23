import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'round_button.dart';

/// The bar at the top of every page: a round back button when there is somewhere to go back to, the title in the middle.
class PageBar extends StatelessWidget implements PreferredSizeWidget {
  const PageBar(this.title, {super.key, this.actions = const [], this.alwaysBack = false});
  final String title;
  final List<Widget> actions;

  /// For pages that can be opened directly, where back leads home.
  final bool alwaysBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final hasBack = alwaysBack || (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
    final side = PageLayout.margin(context);
    return AppBar(
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: side + Space.x48,
      leading: hasBack
          ? Padding(
              // The circle is drawn 2 inside its touch area.
              padding: EdgeInsets.only(left: side - 2),
              child: const Align(alignment: Alignment.centerLeft, child: RoundBack()),
            )
          : null,
      title: Text(title),
      // Text and plain icon buttons carry about 12 of their own padding.
      actions: actions.isEmpty ? null : [...actions, SizedBox(width: side - (actions.last is RoundButton ? 2 : 12))],
    );
  }
}
