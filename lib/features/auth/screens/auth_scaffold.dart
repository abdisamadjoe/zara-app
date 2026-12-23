import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/green_page.dart';
import '../../../core/widgets/zara_logo.dart';

/// Shared frame for login, sign-up, the SMS code and the first name: what to do next to the pizza
/// from the welcome page, and the form on the white sheet. The picture comes with the app, so it is there at once
/// and without a connection.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.accent,
    this.subtitle,
    required this.child,
    this.footer,
  });

  /// First line of the headline, then the line in green.
  final String title;
  final String accent;
  final String? subtitle;
  final Widget child;

  /// The way to the other form, under this one.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final side = PageLayout.margin(context);
    final large = MediaQuery.textScalerOf(context).scale(10) > 14;
    final headline = Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: '$title\n',
          children: [
            // The brighter green is too pale to read on the green header.
            TextSpan(
              text: accent,
              style: const TextStyle(color: AppColors.accent),
            ),
          ],
        ),
        style: AppText.display,
      ),
    );
    return GreenPage(
      title: const ZaraLogo(size: 22),
      header: large
          ? Padding(padding: EdgeInsets.fromLTRB(side, Space.x8, side, Space.x24), child: headline)
          : SizedBox(
              height: 172,
              child: Stack(
                children: [
                  // Runs off the edge and under the sheet, like the food on the home banner.
                  Positioned(
                    top: 0,
                    right: side - 128,
                    width: 304,
                    child: const Image(
                      image: AssetImage('assets/images/pizza.webp'),
                      excludeFromSemantics: true,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(side, 0, 176, Space.x16),
                      child: Align(alignment: Alignment.centerLeft, child: headline),
                    ),
                  ),
                ],
              ),
            ),
      children: [
        if (subtitle != null) ...[
          Text(subtitle!, style: AppText.support),
          const SizedBox(height: Space.x16),
        ] else
          const SizedBox(height: Space.x4),
        AutofillGroup(child: child),
        ?footer,
      ],
    );
  }
}

/// A question and the link that answers it: "New to Zara? Create Account".
class AuthSwitch extends StatelessWidget {
  const AuthSwitch({super.key, required this.question, required this.action, required this.onTap});
  final String question;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.x12),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: AppText.support),
        TextButton(
          style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: Space.x8)),
          onPressed: onTap,
          child: Text(action),
        ),
      ],
    ),
  );
}

/// A line with "or" in the middle, between two ways to do the same thing.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: Space.x16),
    child: Row(
      children: [
        Expanded(child: Divider(color: AppColors.sunken)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Space.x12),
          child: Text('or', style: AppText.caption),
        ),
        Expanded(child: Divider(color: AppColors.sunken)),
      ],
    ),
  );
}
