import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// App typography with editorial headings and compact, readable body text.
abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base) {
    final body = GoogleFonts.dmSansTextTheme(base).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return body.copyWith(
      displayLarge: GoogleFonts.newsreader(
        color: AppColors.textPrimary,
        fontSize: 54,
        fontWeight: FontWeight.w600,
        height: 0.95,
      ),
      displayMedium: GoogleFonts.newsreader(
        color: AppColors.textPrimary,
        fontSize: 42,
        fontWeight: FontWeight.w600,
        height: 1,
      ),
      headlineLarge: GoogleFonts.newsreader(
        color: AppColors.textPrimary,
        fontSize: 36,
        fontWeight: FontWeight.w600,
        height: 1,
      ),
      headlineMedium: GoogleFonts.newsreader(
        color: AppColors.textPrimary,
        fontSize: 30,
        fontWeight: FontWeight.w600,
        height: 1.05,
      ),
      headlineSmall: GoogleFonts.newsreader(
        color: AppColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontSize: 16,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontSize: 14,
        height: 1.45,
      ),
      bodySmall: GoogleFonts.dmSans(
        color: AppColors.textSecondary,
        fontSize: 12,
        height: 1.35,
      ),
      labelLarge: GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
