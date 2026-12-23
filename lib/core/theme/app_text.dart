import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Manrope for words, Inter for figures, in one bundled family (assets/fonts/ZaraSans-*.ttf), so mixed text
/// needs nothing special. Semi-bold is for headings, names and prices; everything else is regular or medium.
/// The semi-bold file is cut at Manrope 680, a little heavier than its own semi-bold, to match the design it follows.
abstract final class AppText {
  static const family = 'ZaraSans';
  static const _tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontFamily: family,
    fontSize: 32,
    height: 38 / 32,
    letterSpacing: -0.6,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  /// Only the first page of the app.
  static const welcome = TextStyle(
    fontFamily: family,
    fontSize: 40,
    height: 46 / 40,
    letterSpacing: -1,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const title = TextStyle(
    fontFamily: family,
    fontSize: 24,
    height: 32 / 24,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const bar = TextStyle(
    fontFamily: family,
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: -0.1,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const section = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  /// Names of things: a dish, an order, a customer, a row.
  static const item = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w500,
    color: AppColors.text,
  );
  static const body = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: AppColors.text,
  );
  static const support = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static const caption = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  /// The smallest text: under a tab icon, a category, a fact tile.
  static const small = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// A dish on a card, a cart line, a size: small but first to be read. Prices next to it use the same.
  static const name = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    color: AppColors.text,
  );

  // Figures line up in columns.
  static const figure = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    fontFeatures: _tabular,
    color: AppColors.text,
  );
  static const figureTotal = TextStyle(
    fontFamily: family,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
    color: AppColors.text,
  );

  /// The price on a dish page.
  static const price = TextStyle(
    fontFamily: family,
    fontSize: 20,
    height: 28 / 20,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );
  static const figureLarge = TextStyle(
    fontFamily: family,
    fontSize: 32,
    height: 40 / 32,
    letterSpacing: -0.8,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
    color: AppColors.text,
  );
}
