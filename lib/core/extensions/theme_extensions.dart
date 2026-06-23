import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';

extension ThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bgColor => isDark ? AppColors.darkBackground : AppColors.background;
  Color get surfaceColor => isDark ? AppColors.darkSurface : AppColors.surface;
  Color get surfaceVariantColor =>
      isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant;
  Color get borderColor => isDark ? AppColors.darkBorder : AppColors.border;
  Color get textPrimaryColor =>
      isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get textSecondaryColor =>
      isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get textDisabledColor =>
      isDark ? AppColors.darkTextDisabled : AppColors.textDisabled;
}
