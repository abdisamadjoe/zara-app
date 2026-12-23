import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zara/core/constants/app_constants.dart';
import 'package:zara/core/theme/app_colors.dart';
import 'package:zara/core/utils/axis_scale.dart';

/// WCAG 2 contrast ratio.
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  group('text meets AA (4.5:1)', () {
    const text = {
      'text': AppColors.text,
      'secondary': AppColors.textSecondary,
      'muted': AppColors.textMuted,
      'accent': AppColors.accent,
      'danger': AppColors.danger,
      'warning': AppColors.warning,
    };
    const surfaces = {'page': AppColors.page, 'raised': AppColors.raised};
    for (final MapEntry(key: name, value: color) in text.entries) {
      for (final MapEntry(key: on, value: surface) in surfaces.entries) {
        test('$name on $on', () => expect(contrast(color, surface), greaterThanOrEqualTo(4.5)));
      }
    }
    test('white on accent', () => expect(contrast(AppColors.onAccent, AppColors.accent), greaterThanOrEqualTo(4.5)));
    test('text on every green surface', () {
      for (final tint in [AppColors.green50, AppColors.green100, AppColors.green200, AppColors.green300]) {
        expect(contrast(AppColors.text, tint), greaterThanOrEqualTo(4.5));
        expect(contrast(AppColors.textSecondary, tint), greaterThanOrEqualTo(4.5));
      }
    });
    test('the bright green stays visible as a graphic or a large headline (3:1)', () {
      expect(contrast(AppColors.leaf, AppColors.page), greaterThanOrEqualTo(3));
    });
    test(
      'danger on its tint',
      () => expect(contrast(AppColors.danger, AppColors.dangerSoft), greaterThanOrEqualTo(4.5)),
    );
    test(
      'warning on its tint',
      () => expect(contrast(AppColors.warning, AppColors.warningSoft), greaterThanOrEqualTo(4.5)),
    );
    test(
      'text on the pressed surface',
      () => expect(contrast(AppColors.text, AppColors.sunken), greaterThanOrEqualTo(4.5)),
    );
  });

  test('chart axis steps are round and cover the highest value', () {
    expect(axisScale(0), (step: 25.0, top: 100.0));
    for (final v in [1.0, 7.0, 99.0, 100.0, 101.0, 430.0, 1234.5, 98765.0]) {
      final (:step, :top) = axisScale(v);
      expect(top, greaterThanOrEqualTo(v));
      expect(top - v, lessThan(step));
      expect((top / step).round(), lessThanOrEqualTo(4));
    }
  });

  test('the version on the About page matches pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':').last.trim().split('+').first, AppConstants.version);
  });
}
