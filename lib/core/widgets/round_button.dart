import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// A white circle with an icon, for the corners of a page. 44 to see, 48 to touch.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.text,
    this.dot = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;

  /// Something is waiting behind this button.
  final bool dot;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.page,
          foregroundColor: color,
          tapTargetSize: MaterialTapTargetSize.padded,
          side: const BorderSide(color: AppColors.cardLine),
          shape: const CircleBorder(),
        ),
        icon: Icon(icon, size: 20),
      ),
      if (dot)
        Positioned(
          top: Space.x4,
          right: Space.x4,
          child: IgnorePointer(
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.leaf,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.page, width: 1.5),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Goes back, or home when the page was opened directly.
class RoundBack extends StatelessWidget {
  const RoundBack({super.key});

  @override
  Widget build(BuildContext context) => RoundButton(
    tooltip: 'Back',
    icon: LucideIcons.chevronLeft,
    onPressed: () => Navigator.canPop(context) ? Navigator.maybePop(context) : context.go('/home'),
  );
}
