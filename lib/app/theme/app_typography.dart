import 'package:flutter/material.dart';

import 'app_colors.dart';

/// App typography with editorial headings and compact, readable body text.
abstract final class AppTypography {
  /// Bundled font families (see `fonts:` in pubspec.yaml).
  static const String sans = 'DMSans';
  static const String serif = 'Newsreader';

  static TextTheme textTheme(TextTheme base) {
    final body = base.apply(
      fontFamily: sans,
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return body.copyWith(
      displayLarge: const TextStyle(
        fontFamily: serif,
        color: AppColors.textPrimary,
        fontSize: 54,
        fontWeight: FontWeight.w600,
        height: 0.95,
      ),
      displayMedium: const TextStyle(
        fontFamily: serif,
        color: AppColors.textPrimary,
        fontSize: 42,
        fontWeight: FontWeight.w600,
        height: 1,
      ),
      headlineLarge: const TextStyle(
        fontFamily: serif,
        color: AppColors.textPrimary,
        fontSize: 36,
        fontWeight: FontWeight.w600,
        height: 1,
      ),
      headlineMedium: const TextStyle(
        fontFamily: serif,
        color: AppColors.textPrimary,
        fontSize: 30,
        fontWeight: FontWeight.w600,
        height: 1.05,
      ),
      headlineSmall: const TextStyle(
        fontFamily: serif,
        color: AppColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: const TextStyle(
        fontFamily: sans,
        color: AppColors.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: const TextStyle(
        fontFamily: sans,
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: const TextStyle(
        fontFamily: sans,
        color: AppColors.textPrimary,
        fontSize: 16,
        height: 1.5,
      ),
      bodyMedium: const TextStyle(
        fontFamily: sans,
        color: AppColors.textPrimary,
        fontSize: 14,
        height: 1.45,
      ),
      bodySmall: const TextStyle(
        fontFamily: sans,
        color: AppColors.textSecondary,
        fontSize: 12,
        height: 1.35,
      ),
      labelLarge: const TextStyle(
        fontFamily: sans,
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
