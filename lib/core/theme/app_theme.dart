import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_colors.dart';
import 'app_text.dart';
import 'app_tokens.dart';
import 'field_border.dart';

abstract final class AppTheme {
  /// Dark status-bar icons on the white pages.
  static const overlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.page,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.accent).copyWith(
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      primaryContainer: AppColors.green100,
      onPrimaryContainer: AppColors.green800,
      secondary: AppColors.accent,
      onSecondary: AppColors.onAccent,
      secondaryContainer: AppColors.green100,
      onSecondaryContainer: AppColors.green800,
      surface: AppColors.page,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceContainerLowest: AppColors.page,
      surfaceContainerLow: AppColors.page,
      surfaceContainer: AppColors.page,
      surfaceContainerHigh: AppColors.page,
      surfaceContainerHighest: AppColors.raised,
      surfaceTint: Colors.transparent,
      outline: AppColors.textMuted,
      outlineVariant: AppColors.sunken,
      error: AppColors.danger,
      onError: AppColors.onAccent,
    );

    const text = TextTheme(
      displaySmall: AppText.display,
      headlineMedium: AppText.title,
      headlineSmall: AppText.title,
      titleLarge: AppText.bar,
      titleMedium: AppText.section,
      titleSmall: AppText.item,
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
      bodySmall: AppText.caption,
      labelLarge: AppText.item,
      labelMedium: AppText.label,
      labelSmall: AppText.caption,
    );
    const controlShape = RoundedRectangleBorder(borderRadius: Corner.control);
    const buttonShape = StadiumBorder();
    const buttonPadding = EdgeInsets.symmetric(horizontal: Space.x24, vertical: Space.x12);
    FieldBorder field(Color color, [double width = 1.5]) => FieldBorder(
      borderRadius: Corner.card,
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppText.family,
      textTheme: text,
      scaffoldBackgroundColor: AppColors.page,
      splashFactory: InkSparkle.splashFactory,
      iconTheme: const IconThemeData(size: 20, color: AppColors.textSecondary),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(LucideIcons.arrowLeft),
        closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.page,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: Space.x16,
        titleTextStyle: AppText.bar,
        iconTheme: IconThemeData(size: 22, color: AppColors.text),
        actionsIconTheme: IconThemeData(size: 22, color: AppColors.text),
        systemOverlayStyle: overlay,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? AppColors.raised : AppColors.page,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.x16, vertical: Space.x8),
        prefixIconColor: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.error)
              ? AppColors.danger
              : s.contains(WidgetState.focused)
              ? AppColors.accent
              : AppColors.textSecondary,
        ),
        labelStyle: AppText.body.copyWith(color: AppColors.textSecondary),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (s) => AppText.body.copyWith(
            color: s.contains(WidgetState.error)
                ? AppColors.danger
                : s.contains(WidgetState.focused)
                ? AppColors.accent
                : AppColors.textSecondary,
          ),
        ),
        hintStyle: AppText.body.copyWith(color: AppColors.textMuted),
        helperStyle: AppText.caption,
        helperMaxLines: 3,
        errorStyle: AppText.caption.copyWith(color: AppColors.danger),
        errorMaxLines: 3,
        border: field(AppColors.fieldLine, 1),
        enabledBorder: field(AppColors.fieldLine, 1),
        disabledBorder: field(AppColors.raised, 1),
        focusedBorder: field(AppColors.accent),
        errorBorder: field(AppColors.danger),
        focusedErrorBorder: field(AppColors.danger),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? AppColors.sunken
                : s.contains(WidgetState.pressed)
                ? AppColors.green700
                : AppColors.accent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? AppColors.textMuted : AppColors.onAccent,
          ),
          minimumSize: const WidgetStatePropertyAll(Size(64, 52)),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(buttonShape),
          textStyle: const WidgetStatePropertyAll(AppText.item),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.raised,
          foregroundColor: AppColors.text,
          minimumSize: const Size(64, 52),
          padding: buttonPadding,
          side: BorderSide.none,
          shape: buttonShape,
          textStyle: AppText.item,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: Space.x12),
          shape: buttonShape,
          textStyle: AppText.label,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48), iconSize: 22, foregroundColor: AppColors.text),
      ),
      listTileTheme: const ListTileThemeData(
        titleTextStyle: AppText.body,
        subtitleTextStyle: AppText.support,
        iconColor: AppColors.textSecondary,
        contentPadding: EdgeInsets.zero,
        minVerticalPadding: Space.x12,
        horizontalTitleGap: Space.x12,
        minLeadingWidth: 20,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.page,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => AppText.small.copyWith(
            fontWeight: FontWeight.w500,
            color: s.contains(WidgetState.selected) ? AppColors.accent : AppColors.textSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(size: 24, color: s.contains(WidgetState.selected) ? AppColors.leaf : AppColors.text),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.page,
        indicatorColor: Colors.transparent,
        selectedIconTheme: const IconThemeData(size: 24, color: AppColors.leaf),
        unselectedIconTheme: const IconThemeData(size: 24, color: AppColors.text),
        selectedLabelTextStyle: AppText.caption.copyWith(fontWeight: FontWeight.w500, color: AppColors.accent),
        unselectedLabelTextStyle: AppText.caption.copyWith(fontWeight: FontWeight.w500),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: AppColors.accent,
        textColor: AppColors.onAccent,
        textStyle: AppText.caption.copyWith(fontSize: 11, height: 1.2, fontWeight: FontWeight.w500),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.text,
        contentTextStyle: AppText.support.copyWith(color: AppColors.onAccent),
        actionTextColor: AppColors.green200,
        elevation: 0,
        shape: controlShape,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.page,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.sunken,
        shape: RoundedRectangleBorder(borderRadius: Corner.sheet),
        constraints: BoxConstraints(maxWidth: PageLayout.maxWidth),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.page,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppText.bar,
        contentTextStyle: AppText.support,
        shape: RoundedRectangleBorder(borderRadius: Corner.card),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.leaf : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.onAccent),
        side: const BorderSide(color: AppColors.textMuted, width: 1.5),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(AppColors.page),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? AppColors.sunken
              : s.contains(WidgetState.selected)
              ? AppColors.accent
              : const Color(0xFF8A8A87),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.accent : AppColors.textMuted,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.accent, strokeWidth: 2),
      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(color: AppColors.text, borderRadius: Corner.tag),
        textStyle: AppText.caption.copyWith(color: AppColors.onAccent),
      ),
    );
  }
}
