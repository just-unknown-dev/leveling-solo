import 'package:flutter/material.dart';

/// Central color palette for LevelingSolo.
///
/// Dark-first, "level-up" aesthetic: deep space background, neon accents and
/// soft glass surfaces.
abstract final class AppColors {
  // Brand / accent
  static const Color primary = Color(0xFF6C5CE7); // electric violet
  static const Color primaryBright = Color(0xFF8B7CFF);
  static const Color secondary = Color(0xFF00E0C7); // aqua
  static const Color tertiary = Color(0xFFFF7AC6); // pink

  // XP / level gradient
  static const Color xpStart = Color(0xFF6C5CE7);
  static const Color xpEnd = Color(0xFF00E0C7);

  // Backgrounds
  static const Color background = Color(0xFF0B0B14);
  static const Color surface = Color(0xFF14141F);
  static const Color surfaceHigh = Color(0xFF1C1C2B);

  // Glass overlays
  static const Color glassFill = Color(0x14FFFFFF);
  static const Color glassStroke = Color(0x1FFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFFF5F5FA);
  static const Color textSecondary = Color(0xFFB4B4C6);
  static const Color textMuted = Color(0xFF73738C);

  // Feedback
  static const Color success = Color(0xFF26DE81);
  static const Color warning = Color(0xFFFFB020);
  static const Color danger = Color(0xFFFF5C6C);

  // Category accents
  static const Color health = Color(0xFF26DE81);
  static const Color habits = Color(0xFF6C5CE7);
  static const Color finances = Color(0xFFFFB020);
  static const Color custom = Color(0xFFFF7AC6);

  static const LinearGradient xpGradient = LinearGradient(
    colors: [xpStart, xpEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, tertiary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
