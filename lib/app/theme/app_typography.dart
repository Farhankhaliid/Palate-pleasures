import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';

abstract final class AppTypography {
  static TextTheme buildTextTheme() {
    final baseBody = GoogleFonts.plusJakartaSansTextTheme();
    final displayFont = GoogleFonts.playfairDisplay;

    return baseBody.copyWith(
      displayLarge: displayFont(
        fontSize: 52,
        fontWeight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -0.5,
        color: AppColors.chocolateBrown,
      ),
      displayMedium: displayFont(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.3,
        color: AppColors.chocolateBrown,
      ),
      displaySmall: displayFont(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.18,
        color: AppColors.chocolateBrown,
      ),
      headlineLarge: displayFont(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.22,
        color: AppColors.chocolateBrown,
      ),
      headlineMedium: displayFont(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AppColors.chocolateBrown,
      ),
      headlineSmall: displayFont(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: AppColors.chocolateBrown,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: AppColors.chocolateBrown,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: AppColors.chocolateBrown,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: AppColors.chocolateBrown,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: AppColors.chocolateBrown,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: AppColors.mutedCocoa,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.subtleTaupe,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: AppColors.chocolateBrown,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AppColors.mutedCocoa,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: AppColors.artisanGold,
      ),
    );
  }
}
