import 'package:flutter/material.dart';

import 'app_colors.dart';

/// App typography built on the platform's local fonts.
abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base) {
    return base.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );
  }
}
