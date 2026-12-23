import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Interim mark: a Z whose diagonal is a herb leaf.
/// The same drawing is in assets/brand/mark.svg and the app icon. Replace all three when Zara supplies a logo.
class ZaraMark extends StatelessWidget {
  const ZaraMark({super.key, this.size = 32, this.color = AppColors.accent});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _MarkPainter(color));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on the 160-unit box the letter fills, so the mark has no built-in margin.
    final k = size.width / 160;
    canvas.scale(k);
    canvas.translate(4, 0);
    final paint = Paint()..color = color;
    canvas.drawRRect(RRect.fromLTRBR(0, 0, 152, 36, const Radius.circular(4)), paint);
    canvas.drawRRect(RRect.fromLTRBR(0, 124, 152, 160, const Radius.circular(4)), paint);
    final leaf = Path()
      ..moveTo(152, 34)
      ..cubicTo(146, 86, 90, 126, 0, 126)
      ..cubicTo(6, 74, 62, 34, 152, 34)
      ..close();
    canvas.drawPath(leaf, paint);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}

class ZaraLogo extends StatelessWidget {
  const ZaraLogo({super.key, this.size = 24, this.light = false});

  /// Height of the mark.
  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Zara',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZaraMark(size: size, color: light ? AppColors.onAccent : AppColors.accent),
          SizedBox(width: size * 0.4),
          Text(
            'Zara',
            textScaler: TextScaler.noScaling,
            style: AppText.title.copyWith(
              fontSize: size * 1.05,
              height: 1.1,
              color: light ? AppColors.onAccent : AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
