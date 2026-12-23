import 'package:flutter/widgets.dart';

/// Filled companions to the Lucide outlines: the open tab, a chosen heart, ratings. Built by tool/solid_icons.py.
abstract final class ZaraIcons {
  static const _family = 'ZaraIcons';
  static const house = IconData(0xE001, fontFamily: _family);
  static const orders = IconData(0xE002, fontFamily: _family);
  static const heart = IconData(0xE003, fontFamily: _family);
  static const user = IconData(0xE004, fontFamily: _family);
  static const star = IconData(0xE005, fontFamily: _family);
  static const flame = IconData(0xE006, fontFamily: _family);
  static const scooter = IconData(0xE007, fontFamily: _family);

  /// The tyres, seat and mirror of [scooter], to draw over it in a darker colour.
  static const scooterDark = IconData(0xE008, fontFamily: _family);
}
