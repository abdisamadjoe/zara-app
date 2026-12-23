import 'package:flutter/material.dart';

/// Zara colours. White surfaces, one leaf green in a few strengths. Food photos carry the rest.
/// Contrast ratios are against white; [accent] and the text colours hold on [raised] too.
abstract final class AppColors {
  // Green, 50 to 900. The tints are surfaces, 500 is for graphics, 600 and up can carry or be text.
  static const green50 = Color(0xFFEEF3E2);
  static const green100 = Color(0xFFE4F0C6);
  static const green200 = Color(0xFFDCEBB8);
  static const green300 = Color(0xFFCCE3A9);
  static const green400 = Color(0xFF9CC56F);
  static const green500 = Color(0xFF6AA238); // 3.1:1
  static const green600 = Color(0xFF437E17); // 5.0:1
  static const green700 = Color(0xFF366712);
  static const green800 = Color(0xFF284D0D);
  static const green900 = Color(0xFF193108);

  /// Buttons with a label, and green words.
  static const accent = green600;
  static const onAccent = Color(0xFFFFFFFF);

  /// The brighter green of the plus, the checked box, the progress bar and large headline words. Never small text.
  static const leaf = green500;

  /// Chosen things: a category, a size, the price on a dish page.
  static const chosen = green100;

  // Surfaces.
  static const page = Color(0xFFFFFFFF);
  static const raised = Color(0xFFF5F5F4);
  static const sunken = Color(0xFFE7E7E5);
  static const line = Color(0x1A1A1A18);

  /// The part of a progress bar still to go.
  static const track = Color(0xFFCBD1C6);

  /// The outline of a text field, a little stronger than a card's because it asks to be filled in.
  static const fieldLine = Color(0xFFD9D9D6);

  /// Where a photo will appear.
  static const photoWaiting = Color(0x0D1A1A18);

  /// The outline of cards and tiles.
  static const cardLine = Color(0xFFEFEFEE);

  // Text. Only these three, plus accent and danger.
  static const text = Color(0xFF1A1A18); // 17.4:1
  static const textSecondary = Color(0xFF4F4F4C); // 8.2:1
  static const textMuted = Color(0xFF6B6B68); // 5.4:1

  // Meaning only, never decoration.
  static const danger = Color(0xFFB3261E); // 6.5:1
  static const dangerSoft = Color(0xFFFBEDEB);
  static const warning = Color(0xFF8A5A00); // 5.9:1
  static const warningSoft = Color(0xFFFAF3E3);
  static const star = Color(0xFFF5A60A);
}
