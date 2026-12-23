import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// A small street drawn in Zara's greens: the restaurant, the customer's home, and the scooter between them.
/// It shows the step an order is at. It is not a map, and never claims to know where the rider is.
class DeliveryScene extends StatelessWidget {
  const DeliveryScene({super.key, this.at = 0.5, this.rider = true, this.cooking = false, this.height = 150});

  /// From the restaurant (0) to the door (1).
  final double at;
  final bool rider;

  /// Steam over the restaurant.
  final bool cooking;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: at),
      duration: Motion.of(context),
      curve: Motion.curve,
      builder: (_, value, _) => CustomPaint(
        size: Size(double.infinity, height),
        painter: _ScenePainter(at: value, rider: rider, cooking: cooking),
      ),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({required this.at, required this.rider, required this.cooking});
  final double at;
  final bool rider;
  final bool cooking;

  static Paint _fill(Color c) => Paint()..color = c;
  static Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static const _dark = AppColors.text;
  static const _hill = Color(0x59FFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // Everything below is drawn on a street 150 high.
    final k = size.height / 150;
    canvas.scale(k);
    final w = size.width / k;
    const ground = 128.0;

    // Far away: two hills and two clouds.
    canvas.drawOval(Rect.fromLTRB(-w * 0.2, 78, w * 0.55, 190), _fill(_hill));
    canvas.drawOval(Rect.fromLTRB(w * 0.4, 88, w * 1.25, 190), _fill(_hill));
    _cloud(canvas, Offset(w * 0.34, 22), 1);
    _cloud(canvas, Offset(w * 0.7, 38), 0.75);

    // Never a tree behind a parked scooter.
    if (rider) {
      _tree(canvas, w * 0.36, ground, 0.8);
      _tree(canvas, w * 0.66, ground, 1);
    } else if (w > 350) {
      _tree(canvas, w * 0.5, ground, 1);
    }
    _shop(canvas, 14, ground);
    _house(canvas, w - 14 - 74, ground);

    // The road, with its middle line.
    canvas.drawRect(Rect.fromLTRB(0, ground, w, 151), _fill(AppColors.green400));
    canvas.drawRect(Rect.fromLTRB(0, ground, w, ground + 2), _fill(AppColors.green500));
    for (var x = 8.0; x < w; x += 26) {
      canvas.drawLine(Offset(x, ground + 11), Offset(x + 12, ground + 11), _line(AppColors.page, 2));
    }

    const s = 0.56;
    const length = 118.0;
    const from = 96.0;
    final to = w - from - length * s;
    canvas.save();
    canvas.translate(from + (to - from) * at, ground + 5);
    canvas.scale(s);
    if (rider) _speed(canvas);
    _scooter(canvas);
    canvas.restore();
    canvas.restore();
  }

  void _cloud(Canvas canvas, Offset o, double s) {
    final white = _fill(const Color(0xB3FFFFFF));
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx, o.dy, 44 * s, 12 * s), Radius.circular(6 * s)))
      ..addOval(Rect.fromCircle(center: o + Offset(16 * s, 3 * s), radius: 9 * s))
      ..addOval(Rect.fromCircle(center: o + Offset(28 * s, 4 * s), radius: 6.5 * s));
    canvas.drawPath(path..fillType = PathFillType.nonZero, white);
  }

  void _tree(Canvas canvas, double x, double ground, double s) {
    canvas.drawLine(Offset(x, ground), Offset(x, ground - 22 * s), _line(AppColors.green700, 3 * s));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, ground - 32 * s), width: 26 * s, height: 34 * s),
      _fill(AppColors.green400),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x + 3 * s, ground - 35 * s), width: 14 * s, height: 22 * s),
      _fill(AppColors.green300),
    );
  }

  void _shop(Canvas canvas, double x, double ground) {
    canvas.save();
    canvas.translate(x, ground);
    if (cooking) {
      for (final (dx, h) in [(50.0, 0.0), (59.0, 6.0)]) {
        final steam = Path()
          ..moveTo(dx, -92 - h)
          ..cubicTo(dx - 7, -98 - h, dx + 7, -104 - h, dx, -112 - h);
        canvas.drawPath(steam, _line(AppColors.page, 3));
      }
      canvas.drawRRect(RRect.fromLTRBR(46, -88, 64, -70, const Radius.circular(2)), _fill(AppColors.green700));
    }
    canvas.drawRRect(RRect.fromLTRBR(2, -76, 72, 0, const Radius.circular(5)), _fill(AppColors.page));
    // Window and door.
    canvas.drawRRect(RRect.fromLTRBR(9, -40, 38, -14, const Radius.circular(3)), _fill(AppColors.green100));
    canvas.drawLine(const Offset(9, -14), const Offset(38, -14), _line(AppColors.green400, 2.5));
    canvas.drawRRect(RRect.fromLTRBR(46, -42, 64, 0, const Radius.circular(3)), _fill(AppColors.green700));
    canvas.drawCircle(const Offset(60, -20), 1.4, _fill(AppColors.page));
    // The striped awning.
    const stripe = 15.2;
    for (var i = 0; i < 5; i++) {
      final left = -1 + i * stripe;
      canvas.drawPath(
        Path()..addRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(left, -66, left + stripe, -46),
            bottomLeft: const Radius.circular(7),
            bottomRight: const Radius.circular(7),
          ),
        ),
        _fill(i.isEven ? AppColors.green600 : AppColors.green50),
      );
    }
    canvas.drawRRect(RRect.fromLTRBR(-1, -70, 75, -63, const Radius.circular(3)), _fill(AppColors.green700));
    canvas.restore();
  }

  void _house(Canvas canvas, double x, double ground) {
    canvas.save();
    canvas.translate(x, ground);
    canvas.drawRRect(RRect.fromLTRBR(50, -84, 60, -56, const Radius.circular(2)), _fill(AppColors.green700));
    canvas.drawRRect(RRect.fromLTRBR(6, -54, 68, 0, const Radius.circular(4)), _fill(AppColors.page));
    final roof = Path()
      ..moveTo(37, -86)
      ..lineTo(73, -52)
      ..lineTo(1, -52)
      ..close();
    canvas.drawPath(roof, _fill(AppColors.green600));
    canvas.drawPath(roof, _line(AppColors.green600, 5));
    canvas.drawCircle(const Offset(37, -65), 5, _fill(AppColors.green100));
    canvas.drawRRect(RRect.fromLTRBR(14, -36, 32, 0, const Radius.circular(3)), _fill(AppColors.green700));
    canvas.drawCircle(const Offset(28, -17), 1.4, _fill(AppColors.page));
    canvas.drawRRect(RRect.fromLTRBR(41, -36, 60, -18, const Radius.circular(3)), _fill(AppColors.green100));
    canvas.drawLine(const Offset(50.5, -36), const Offset(50.5, -18), _line(AppColors.green400, 1.6));
    canvas.restore();
  }

  void _speed(Canvas canvas) {
    final white = _line(AppColors.page, 3);
    canvas.drawLine(const Offset(-34, -70), const Offset(-14, -70), white);
    canvas.drawLine(const Offset(-46, -46), const Offset(-12, -46), white);
    canvas.drawLine(const Offset(-30, -24), const Offset(-10, -24), white);
  }

  /// Facing right, 118 long, standing on y = 0.
  void _scooter(Canvas canvas) {
    void wheel(double x) {
      canvas.drawCircle(Offset(x, -13), 13, _fill(_dark));
      canvas.drawCircle(Offset(x, -13), 6, _fill(AppColors.sunken));
      canvas.drawCircle(Offset(x, -13), 2, _fill(_dark));
    }

    canvas.drawOval(const Rect.fromLTRB(2, -3, 118, 5), _fill(const Color(0x26193108)));
    // Front fork and mudguard, then the wheels over them.
    canvas.drawLine(const Offset(100, -13), const Offset(91, -42), _line(_dark, 4));
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(100, -13), radius: 16.5),
      math.pi * 1.02,
      math.pi * 0.86,
      false,
      _line(AppColors.green600, 6),
    );
    wheel(24);
    wheel(100);

    // Body: tail, footboard, and the shield up to the handlebar.
    final body = Path()
      ..moveTo(5, -33)
      ..cubicTo(6, -48, 14, -53, 26, -53)
      ..lineTo(52, -53)
      ..cubicTo(60, -53, 60, -44, 62, -34)
      ..cubicTo(63, -29, 65, -27, 70, -27)
      ..lineTo(78, -27)
      ..lineTo(84, -72)
      ..cubicTo(85, -78, 94, -78, 94, -71)
      ..cubicTo(95, -56, 98, -42, 104, -34)
      ..cubicTo(98, -36, 90, -30, 86, -19)
      ..cubicTo(85, -16, 83, -15, 80, -15)
      ..lineTo(43, -15)
      ..cubicTo(42, -28, 32, -34, 23, -33)
      ..cubicTo(16, -32, 11, -29, 8, -25)
      ..cubicTo(6, -27, 5, -30, 5, -33)
      ..close();
    canvas.drawPath(body, _fill(AppColors.green500));
    canvas.drawPath(
      Path()
        ..moveTo(43, -15)
        ..lineTo(80, -15)
        ..cubicTo(83, -15, 85, -16, 86, -19)
        ..lineTo(43.4, -19)
        ..close(),
      _fill(AppColors.green700),
    );
    canvas.drawRRect(RRect.fromLTRBR(20, -59, 58, -51, const Radius.circular(4)), _fill(_dark));
    canvas.drawCircle(const Offset(95, -65), 4.5, _fill(AppColors.star));

    // The rack, and the box for the food with the Z.
    canvas.drawLine(const Offset(13, -58), const Offset(17, -46), _line(_dark, 3.5));
    canvas.drawLine(const Offset(-1, -58), const Offset(30, -58), _line(_dark, 4));
    canvas.drawRRect(RRect.fromLTRBR(-5, -96, 33, -60, const Radius.circular(5)), _fill(AppColors.page));
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(-5, -96, 33, -87, topLeft: const Radius.circular(5), topRight: const Radius.circular(5)),
      _fill(AppColors.green600),
    );
    canvas.save();
    canvas.translate(7, -82.5);
    canvas.scale(16 / 160);
    final z = _fill(AppColors.green600);
    canvas.drawRect(const Rect.fromLTRB(0, 0, 152, 36), z);
    canvas.drawRect(const Rect.fromLTRB(0, 124, 152, 160), z);
    canvas.drawPath(
      Path()
        ..moveTo(152, 34)
        ..cubicTo(146, 86, 90, 126, 0, 126)
        ..cubicTo(6, 74, 62, 34, 152, 34)
        ..close(),
      z,
    );
    canvas.restore();

    if (rider) _rider(canvas);

    // Handlebar, in front of the hand.
    canvas.drawLine(const Offset(89, -75), const Offset(87, -84), _line(_dark, 4));
    canvas.drawLine(const Offset(87, -84), const Offset(79, -86), _line(_dark, 5));
  }

  void _rider(Canvas canvas) {
    // Leg and shoe.
    canvas.drawPath(
      Path()
        ..moveTo(46, -62)
        ..lineTo(69, -57)
        ..lineTo(70, -33),
      _line(AppColors.green900, 12),
    );
    canvas.drawRRect(RRect.fromLTRBR(64, -33, 84, -25, const Radius.circular(4)), _fill(_dark));
    // Body, leaning forward a little.
    canvas.drawPath(
      Path()
        ..moveTo(36, -58)
        ..cubicTo(34, -76, 38, -96, 48, -103)
        ..cubicTo(56, -107, 65, -102, 65, -93)
        ..cubicTo(65, -82, 60, -70, 58, -58)
        ..close(),
      _fill(AppColors.green700),
    );
    // Arm and glove.
    canvas.drawPath(
      Path()
        ..moveTo(55, -94)
        ..lineTo(65, -79)
        ..lineTo(79, -84),
      _line(AppColors.green600, 9),
    );
    canvas.drawCircle(const Offset(81, -85), 5, _fill(_dark));
    // Helmet with a dark visor.
    canvas.drawRRect(RRect.fromLTRBR(52, -109, 64, -99, const Radius.circular(4)), _fill(AppColors.green900));
    canvas.drawPath(
      Path()
        ..moveTo(44, -115)
        ..cubicTo(44, -128, 53, -135, 62, -135)
        ..cubicTo(72, -135, 78, -127, 78, -118)
        ..lineTo(77, -108)
        ..cubicTo(76, -105, 74, -104, 71, -104)
        ..lineTo(52, -104)
        ..cubicTo(47, -104, 44, -108, 44, -115)
        ..close(),
      _fill(AppColors.page),
    );
    canvas.drawPath(
      Path()
        ..moveTo(63, -124)
        ..lineTo(76, -124)
        ..cubicTo(78, -121, 78.4, -116, 77.6, -112)
        ..lineTo(65, -112)
        ..cubicTo(61, -112, 60, -115, 60, -118)
        ..cubicTo(60, -121, 61, -124, 63, -124)
        ..close(),
      _fill(_dark),
    );
    canvas.drawArc(
      const Rect.fromLTRB(46.5, -132.5, 75, -104),
      math.pi * 1.12,
      math.pi * 0.42,
      false,
      _line(AppColors.green500, 4),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.at != at || old.rider != rider || old.cooking != cooking;
}
