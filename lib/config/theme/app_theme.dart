import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_theme.dart';

abstract final class AppTheme {
  static const double _radius = 16;

  // ── Public themes ──────────────────────────────────────────────────────────

  static ThemeData get lightTheme => _build(
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: AppColors.secondary,
          secondary: AppColors.accent,
          onSecondary: AppColors.secondary,
          error: AppColors.error,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          surfaceContainerHighest: AppColors.surfaceVariant,
          outline: AppColors.border,
        ),
        textTheme: AppTextTheme.light,
        scaffoldBg: AppColors.background,
        appBarBg: AppColors.surface,
        appBarFg: AppColors.textPrimary,
        statusBarStyle: SystemUiOverlayStyle.dark,
        inputFill: AppColors.surfaceVariant,
        cardColor: AppColors.surface,
        cardBorder: AppColors.border,
        dividerColor: AppColors.divider,
        navBg: AppColors.surface,
        navUnselected: AppColors.textDisabled,
      );

  static ThemeData get darkTheme => _build(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.secondary,
          onPrimary: AppColors.primary,
          secondary: AppColors.accent,
          onSecondary: AppColors.secondary,
          error: AppColors.error,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkTextPrimary,
          surfaceContainerHighest: AppColors.darkSurfaceVariant,
          outline: AppColors.darkBorder,
        ),
        textTheme: AppTextTheme.dark,
        scaffoldBg: AppColors.darkBackground,
        appBarBg: AppColors.darkSurface,
        appBarFg: AppColors.darkTextPrimary,
        statusBarStyle: SystemUiOverlayStyle.light,
        inputFill: AppColors.darkSurfaceVariant,
        cardColor: AppColors.darkSurface,
        cardBorder: AppColors.darkBorder,
        dividerColor: AppColors.darkBorder,
        navBg: AppColors.darkSurface,
        navUnselected: AppColors.darkTextSecondary,
      );

  // ── Builder ────────────────────────────────────────────────────────────────

  static ThemeData _build({
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required Color scaffoldBg,
    required Color appBarBg,
    required Color appBarFg,
    required SystemUiOverlayStyle statusBarStyle,
    required Color inputFill,
    required Color cardColor,
    required Color cardBorder,
    required Color dividerColor,
    required Color navBg,
    required Color navUnselected,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBg,

      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        systemOverlayStyle: statusBarStyle.copyWith(
          statusBarColor: Colors.transparent,
        ),
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: appBarFg),
        centerTitle: false,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.secondary,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
          textStyle: textTheme.labelLarge,
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: cardBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
          textStyle: textTheme.labelLarge,
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: textTheme.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textDisabled),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: BorderSide(color: cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      dividerTheme: DividerThemeData(color: dividerColor, thickness: 1, space: 1),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: navBg,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: navUnselected,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.secondary),
      ),

      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: cardBorder),
      ),
    );
  }
}
