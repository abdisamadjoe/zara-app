import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The spacing scale. Nothing in the app uses a gap that is not here.
abstract final class Space {
  static const double x4 = 4;
  static const double x8 = 8;
  static const double x12 = 12;
  static const double x16 = 16;
  static const double x24 = 24;
  static const double x32 = 32;
  static const double x48 = 48;
  static const double x64 = 64;
}

abstract final class Corner {
  static const tag = BorderRadius.all(Radius.circular(6));
  static const control = BorderRadius.all(Radius.circular(10));
  static const photo = BorderRadius.all(Radius.circular(12));
  static const card = BorderRadius.all(Radius.circular(16));
  static const tile = BorderRadius.all(Radius.circular(12));
  static const sheet = BorderRadius.vertical(top: Radius.circular(20));
}

abstract final class Motion {
  static const quick = Duration(milliseconds: 200);
  static const curve = Curves.easeOutCubic;

  /// Zero when the phone asks for reduced motion.
  static Duration of(BuildContext context) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : quick;
}

abstract final class PageLayout {
  /// Reading width on tablets; phones use the full width.
  static const double maxWidth = 640;

  /// Show a navigation rail instead of the bottom bar from this width.
  static const double railFrom = 720;

  /// Side margin: 16 on phones, more on wide screens so content stays readable.
  static double margin(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return math.max(Space.x16, (width - maxWidth) / 2);
  }

  static EdgeInsets insets(BuildContext context, {double top = Space.x8, double bottom = Space.x32}) {
    final side = margin(context);
    return EdgeInsets.fromLTRB(side, top, side, bottom);
  }
}
