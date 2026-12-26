import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Kaizen Auto Arabic RTL typography scale based on Cairo (with Spline Sans Mono
/// reserved for SKUs and tabular identifiers).
abstract final class AppTypography {
  static const String fontFamily = 'Cairo';
  static const String monoFontFamily = 'Spline Sans Mono';

  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 36,
      fontWeight: FontWeight.w800,
      height: 44 / 36,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    displayMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 28,
      fontWeight: FontWeight.w800,
      height: 36 / 28,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    headlineLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 30 / 22,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    headlineMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 26 / 18,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    titleMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 24 / 16,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    titleSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 20 / 14,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    bodyLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 22 / 15,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    bodyMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 20 / 14,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    labelLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 20 / 14,
      letterSpacing: 0,
      color: AppColors.deepSlateNavy,
    ),
    labelMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 16 / 12,
      letterSpacing: 0,
      color: AppColors.onSurfaceVariant,
    ),
    labelSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 16 / 12,
      letterSpacing: 0,
      color: AppColors.onSurfaceVariant,
    ),
  );

  /// Monospaced style for invoice numbers, SKUs, and tabular identifiers.
  static const TextStyle monoSmall = TextStyle(
    fontFamily: monoFontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0,
    color: AppColors.onSurfaceVariant,
    fontFeatures: tabularFeatures,
  );
}
