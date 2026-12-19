import 'package:flutter/material.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/app/theme/app_typography.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final textTheme = AppTypography.buildTextTheme();
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.deepBurgundy,
      onPrimary: AppColors.pureWhite,
      primaryContainer: AppColors.warmBeige,
      onPrimaryContainer: AppColors.deepBurgundy,
      secondary: AppColors.artisanGold,
      onSecondary: AppColors.pureWhite,
      secondaryContainer: AppColors.softGoldTint,
      onSecondaryContainer: AppColors.chocolateBrown,
      tertiary: AppColors.chocolateBrown,
      onTertiary: AppColors.warmCream,
      error: AppColors.error,
      onError: AppColors.pureWhite,
      surface: AppColors.pureWhite,
      onSurface: AppColors.chocolateBrown,
      surfaceContainerHighest: AppColors.warmBeige,
      onSurfaceVariant: AppColors.mutedCocoa,
      outline: AppColors.border,
      outlineVariant: AppColors.borderLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmCream,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.warmCream,
        foregroundColor: AppColors.chocolateBrown,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.pureWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.lgRadius,
          side: const BorderSide(color: AppColors.borderLight),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepBurgundy,
          foregroundColor: AppColors.pureWhite,
          disabledBackgroundColor: AppColors.softSand,
          disabledForegroundColor: AppColors.subtleTaupe,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          minimumSize: const Size(0, 46),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.pillRadius,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepBurgundy,
          side: const BorderSide(color: AppColors.deepBurgundy, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          minimumSize: const Size(0, 46),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.pillRadius,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepBurgundy,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.pureWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.subtleTaupe),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.mutedCocoa,
          fontWeight: FontWeight.w500,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadii.mdRadius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadii.mdRadius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadii.mdRadius,
          borderSide: BorderSide(color: AppColors.deepBurgundy, width: 1.8),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadii.mdRadius,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadii.mdRadius,
          borderSide: BorderSide(color: AppColors.error, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.warmBeige,
        selectedColor: AppColors.deepBurgundy,
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.pureWhite,
        ),
        side: const BorderSide(color: AppColors.border),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.pillRadius),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.pureWhite,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.xlRadius),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.chocolateBrown,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.warmCream,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdRadius),
      ),
    );
  }
}
