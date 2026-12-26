import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

/// Material 3 light theme for Kaizen Auto (Arabic RTL).
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.deepSlateNavy,
      onPrimary: AppColors.crispWhite,
      primaryContainer: AppColors.surfaceMuted,
      onPrimaryContainer: AppColors.deepSlateNavy,
      secondary: AppColors.automotiveAmber,
      onSecondary: AppColors.onAmber,
      secondaryContainer: AppColors.amberTint,
      onSecondaryContainer: AppColors.amberText,
      tertiary: AppColors.emerald,
      onTertiary: AppColors.onEmerald,
      tertiaryContainer: AppColors.emeraldTint,
      onTertiaryContainer: AppColors.emeraldText,
      error: AppColors.crimson,
      onError: AppColors.onCrimson,
      errorContainer: AppColors.crimsonTint,
      onErrorContainer: AppColors.crimsonText,
      surface: AppColors.coolOffWhite,
      onSurface: AppColors.deepSlateNavy,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      surfaceContainerLowest: AppColors.crispWhite,
      surfaceContainerLow: AppColors.coolOffWhite,
      surfaceContainer: AppColors.surfaceMuted,
      outline: AppColors.cardBorder,
      outlineVariant: AppColors.outlineStrong,
    );

    const textTheme = AppTypography.textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.coolOffWhite,
      dividerColor: AppColors.cardBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.crispWhite,
        foregroundColor: AppColors.deepSlateNavy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppTypography.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.deepSlateNavy,
        ),
        shape: Border(
          bottom: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.crispWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardLg,
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepSlateNavy,
          foregroundColor: AppColors.crispWhite,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterLg,
            vertical: AppSpacing.gutterMd,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepSlateNavy,
          foregroundColor: AppColors.crispWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterLg,
            vertical: AppSpacing.gutterMd,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.crispWhite,
          foregroundColor: AppColors.deepSlateNavy,
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterLg,
            vertical: AppSpacing.gutterMd,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepSlateNavy,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: AppSpacing.gutterSm,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.cardSm),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.deepSlateNavy,
          backgroundColor: AppColors.crispWhite,
          minimumSize: const Size(40, 40),
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.cardBorder, width: 1),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.crispWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterLg,
          vertical: AppSpacing.gutterMd,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
        labelStyle: textTheme.labelMedium,
        border: OutlineInputBorder(
          borderRadius: AppRadii.cardMd,
          borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.cardMd,
          borderSide: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.cardMd,
          borderSide: const BorderSide(
            color: AppColors.deepSlateNavy,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.cardMd,
          borderSide: const BorderSide(color: AppColors.crimson, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.cardMd,
          borderSide: const BorderSide(color: AppColors.crimson, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceMuted,
        selectedColor: AppColors.deepSlateNavy,
        side: const BorderSide(color: AppColors.cardBorder, width: 1),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterSm,
          vertical: AppSpacing.gutterXs,
        ),
        labelStyle: textTheme.labelSmall,
        secondaryLabelStyle: textTheme.labelSmall?.copyWith(
          color: AppColors.crispWhite,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.crispWhite,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.surfaceMuted,
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(
              color: AppColors.deepSlateNavy,
              size: 22,
            );
          }
          return const IconThemeData(
            color: AppColors.onSurfaceVariant,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelSmall?.copyWith(
              color: AppColors.deepSlateNavy,
              fontWeight: FontWeight.w700,
            );
          }
          return textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          );
        }),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.crispWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.crispWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardLg),
      ),
    );
  }

  /// Outlined amber secondary button style matching `+ فاتورة شراء`.
  static ButtonStyle get amberOutlinedButton => OutlinedButton.styleFrom(
    backgroundColor: AppColors.crispWhite,
    foregroundColor: AppColors.amberText,
    side: const BorderSide(color: AppColors.automotiveAmber, width: 1),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.gutterSm,
      vertical: AppSpacing.gutterMd,
    ),
    shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
    textStyle: AppTypography.textTheme.labelMedium,
  );
}
