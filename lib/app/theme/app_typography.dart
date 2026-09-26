import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Typography: DM Sans for reading, Space Grotesk for numbers and HUD labels.
abstract final class AppTypography {
  /// Bundled font families (see `fonts:` in pubspec.yaml).
  static const String sans = 'DMSans';
  static const String display = 'SpaceGrotesk';

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  /// The text theme for [t], built on [base] (Material 3 metrics).
  ///
  /// Every style names its font family, so components that derive their
  /// text from it never fall back to the platform font.
  static TextTheme textTheme(TextTheme base, AppTokens t) {
    TextStyle sansStyle(
      TextStyle? style, {
      required double size,
      FontWeight weight = FontWeight.w400,
      double? height,
      Color? color,
    }) => (style ?? const TextStyle()).copyWith(
      fontFamily: sans,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: 0,
      color: color ?? t.text,
    );

    TextStyle displayStyle(TextStyle? style, double size) =>
        (style ?? const TextStyle()).copyWith(
          fontFamily: display,
          fontSize: size,
          fontWeight: FontWeight.w600,
          height: 1,
          letterSpacing: 0,
          color: t.text,
          fontFeatures: tabular,
        );

    return TextTheme(
      displayLarge: displayStyle(base.displayLarge, 54),
      displayMedium: displayStyle(base.displayMedium, 42),
      displaySmall: displayStyle(base.displaySmall, 34),
      headlineLarge: sansStyle(
        base.headlineLarge,
        size: 30,
        weight: FontWeight.w600,
        height: 1.2,
      ),
      headlineMedium: sansStyle(
        base.headlineMedium,
        size: 26,
        weight: FontWeight.w600,
        height: 1.2,
      ),
      headlineSmall: sansStyle(
        base.headlineSmall,
        size: 22,
        weight: FontWeight.w600,
        height: 1.25,
      ),
      titleLarge: sansStyle(
        base.titleLarge,
        size: 20,
        weight: FontWeight.w600,
        height: 1.3,
      ),
      titleMedium: sansStyle(
        base.titleMedium,
        size: 16,
        weight: FontWeight.w600,
        height: 1.35,
      ),
      titleSmall: sansStyle(
        base.titleSmall,
        size: 14,
        weight: FontWeight.w600,
        height: 1.35,
      ),
      bodyLarge: sansStyle(base.bodyLarge, size: 16, height: 1.5),
      bodyMedium: sansStyle(base.bodyMedium, size: 15, height: 1.45),
      bodySmall: sansStyle(
        base.bodySmall,
        size: 13,
        height: 1.4,
        color: t.text2,
      ),
      labelLarge: sansStyle(
        base.labelLarge,
        size: 14,
        weight: FontWeight.w600,
        height: 1.3,
      ),
      labelMedium: sansStyle(
        base.labelMedium,
        size: 12,
        weight: FontWeight.w600,
        height: 1.3,
      ),
      labelSmall: sansStyle(
        base.labelSmall,
        size: 11,
        weight: FontWeight.w500,
        height: 1.3,
      ),
    );
  }
}

/// Game-HUD text styles (Space Grotesk), read with `context.textStyles`.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.hud,
    required this.stat,
    required this.statLarge,
  });

  /// Styles coloured for [t].
  factory AppTextStyles.from(AppTokens t) => AppTextStyles(
    hud: TextStyle(
      fontFamily: AppTypography.display,
      fontWeight: FontWeight.w600,
      fontSize: 11,
      letterSpacing: 1.8,
      height: 1.3,
      color: t.muted,
    ),
    stat: TextStyle(
      fontFamily: AppTypography.display,
      fontWeight: FontWeight.w600,
      fontSize: 15,
      height: 1.2,
      color: t.text,
      fontFeatures: AppTypography.tabular,
    ),
    statLarge: TextStyle(
      fontFamily: AppTypography.display,
      fontWeight: FontWeight.w600,
      fontSize: 34,
      height: 1,
      color: t.text,
      fontFeatures: AppTypography.tabular,
    ),
  );

  /// Small uppercase HUD label ("LEVEL", "DAILY QUESTS"); see `HudLabel`.
  final TextStyle hud;

  /// Numbers in stat rows.
  final TextStyle stat;

  /// The big level number.
  final TextStyle statLarge;

  @override
  AppTextStyles copyWith({
    TextStyle? hud,
    TextStyle? stat,
    TextStyle? statLarge,
  }) => AppTextStyles(
    hud: hud ?? this.hud,
    stat: stat ?? this.stat,
    statLarge: statLarge ?? this.statLarge,
  );

  @override
  AppTextStyles lerp(covariant AppTextStyles? other, double t) {
    if (other == null) return this;
    return AppTextStyles(
      hud: TextStyle.lerp(hud, other.hud, t)!,
      stat: TextStyle.lerp(stat, other.stat, t)!,
      statLarge: TextStyle.lerp(statLarge, other.statLarge, t)!,
    );
  }
}
