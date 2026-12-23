import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'round_button.dart';

/// The rounded top of the white sheet that slides over a green header.
class SheetTop extends StatelessWidget {
  const SheetTop({super.key});
  static const double height = 20;

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: height,
    width: double.infinity,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.page,
        borderRadius: Corner.sheet,
        // Covers the seam a fraction of a pixel can leave between the two.
        boxShadow: [BoxShadow(color: AppColors.page, offset: Offset(0, 1))],
      ),
    ),
  );
}

/// The frame shared by the dish page's relatives: sign-in, profile and order tracking.
/// A pale green top with [header] on it, then a white sheet with [children]. The bar stays while the rest scrolls.
class GreenPage extends StatelessWidget {
  const GreenPage({
    super.key,
    this.title,
    this.actions = const [],
    this.showBack,
    required this.header,
    required this.children,
    this.bottom,
    this.trouble = false,
  });

  final Widget? title;
  final List<Widget> actions;

  /// Shown when there is somewhere to go back to, unless set.
  final bool? showBack;
  final Widget header;
  final List<Widget> children;

  /// Holds the main action, as in [Scaffold.bottomNavigationBar].
  final Widget? bottom;

  /// Red instead of green, for an order that did not go through.
  final bool trouble;

  @override
  Widget build(BuildContext context) {
    final side = PageLayout.margin(context);
    final back = showBack ?? (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
    final top = trouble ? AppColors.dangerSoft : AppColors.green200;
    return Scaffold(
      body: CustomScrollView(
        // A bounce would show white between the bar and the header.
        physics: const ClampingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverAppBar(
            pinned: true,
            centerTitle: true,
            automaticallyImplyLeading: false,
            backgroundColor: top,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            leadingWidth: side + Space.x48,
            leading: back
                ? Padding(
                    padding: EdgeInsets.only(left: side - 2),
                    child: const Align(alignment: Alignment.centerLeft, child: RoundBack()),
                  )
                : null,
            title: title,
            actions: actions.isEmpty ? null : [...actions, SizedBox(width: side - 2)],
          ),
          SliverToBoxAdapter(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [top, trouble ? AppColors.dangerSoft : AppColors.green300],
                ),
                boxShadow: [BoxShadow(color: top, offset: const Offset(0, -1))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [header, const SheetTop()]),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, Space.x4, side, Space.x24),
            sliver: SliverList.list(children: children),
          ),
        ],
      ),
      bottomNavigationBar: bottom,
    );
  }
}
