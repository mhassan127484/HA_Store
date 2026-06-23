import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppTextTheme {
  static TextTheme get light => _build(AppColors.textPrimary);
  static TextTheme get dark => _build(AppColors.darkTextPrimary);

  static TextTheme _build(Color base) => TextTheme(
        displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w700, letterSpacing: -0.25, color: base),
        displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w700, color: base),
        displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: base),
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: base),
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: base),
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: base),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: base),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.15, color: base),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1, color: base),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5, color: base),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25, color: base),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4, color: base),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1, color: base),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: base),
        labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: base),
      );
}
