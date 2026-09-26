import 'package:flutter/material.dart';

/// Central color palette for LevelingSolo.
///
/// Light-first editorial palette: warm paper backgrounds, soft surfaces and
/// rebalanced category accents that stay readable across mobile and web.
abstract final class AppColors {
  // Brand / accent
  static const Color primary = Color(0xFF2F5D50); // deep eucalyptus
  static const Color primaryBright = Color(0xFF5F8B7F);
  static const Color secondary = Color(0xFF7E9F87); // sage
  static const Color tertiary = Color(0xFFD68F72); // terracotta

  // XP / level gradient
  static const Color xpStart = Color(0xFF456B87);
  static const Color xpEnd = Color(0xFF7E9F87);

  // Backgrounds
  static const Color background = Color(0xFFF7F3EC);
  static const Color surface = Color(0xFFFFFCF8);
  static const Color surfaceHigh = Color(0xFFF0E9DE);
  static const Color surfaceTint = Color(0xFFE5DCCF);

  // Glass overlays
  static const Color glassFill = Color(0xD9FFFFFF);
  static const Color glassStroke = Color(0xFFE4D8C8);
  static const Color shadow = Color(0xFF56463C);

  // Text
  static const Color textPrimary = Color(0xFF231C18);
  static const Color textSecondary = Color(0xFF5A514B);
  static const Color textMuted = Color(0xFF8B8077);

  /// Text and icons on filled accent / category colors.
  static const Color onColor = Color(0xFFFFFFFF);

  // Feedback
  static const Color success = Color(0xFF4E8B62);
  static const Color warning = Color(0xFFC48D45);
  static const Color danger = Color(0xFFC4645F);

  // Category accents
  static const Color health = Color(0xFF7AA37B);
  static const Color habits = Color(0xFF5E73A8);
  static const Color finances = Color(0xFFC58D41);
  static const Color custom = Color(0xFFC87484);

  static const LinearGradient xpGradient = LinearGradient(
    colors: [xpStart, xpEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFF0E6D7), Color(0xFFF8F2EA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
