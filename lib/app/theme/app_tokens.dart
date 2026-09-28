import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart' show PlayerRank;

import '../../core/leveling/life_category.dart';
import 'app_typography.dart';

/// Stroke, letter and fill colours of one rank gem.
@immutable
class GemColors {
  const GemColors({
    required this.stroke,
    required this.letter,
    required this.fillAlpha,
  });

  /// Outline of the diamond (also the rank's accent colour).
  final Color stroke;

  /// The rank letter inside the diamond.
  final Color letter;

  /// Opacity of [stroke] used for the diamond's fill.
  final double fillAlpha;

  /// Tinted fill of the diamond.
  Color get fill => stroke.withValues(alpha: fillAlpha);

  static GemColors lerp(GemColors a, GemColors b, double t) => GemColors(
    stroke: Color.lerp(a.stroke, b.stroke, t)!,
    letter: Color.lerp(a.letter, b.letter, t)!,
    fillAlpha: a.fillAlpha + (b.fillAlpha - a.fillAlpha) * t,
  );

  @override
  bool operator ==(Object other) =>
      other is GemColors &&
      other.stroke == stroke &&
      other.letter == letter &&
      other.fillAlpha == fillAlpha;

  @override
  int get hashCode => Object.hash(stroke, letter, fillAlpha);
}

/// The "Calm System" design tokens: Night (default on dark systems) and Day.
///
/// Read them with `context.tokens`. Every text colour here is at least 4.5:1
/// on [bg], [surface] and [raised] (see test/app/theme_contrast_test.dart).
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.raised,
    required this.line,
    required this.text,
    required this.text2,
    required this.muted,
    required this.mana,
    required this.onMana,
    required this.reward,
    required this.danger,
    required this.positive,
    required this.areaHabits,
    required this.areaHealth,
    required this.areaMoney,
    required this.areaQuests,
    required this.dietVeg,
    required this.dietEgg,
    required this.dietNonVeg,
    required this.glow,
    required this.shadow,
    required this.navBar,
    required this.gems,
  });

  final Brightness brightness;

  /// Page background.
  final Color bg;

  /// Cards and sheets.
  final Color surface;

  /// Chips, tracks and anything raised above a surface.
  final Color raised;

  /// Borders and dividers.
  final Color line;

  /// Primary text.
  final Color text;

  /// Secondary text.
  final Color text2;

  /// Quiet text: hints, HUD labels, captions.
  final Color muted;

  /// The accent: primary actions, progress, selection.
  final Color mana;

  /// Text and icons on [mana].
  final Color onMana;

  /// XP and rewards.
  final Color reward;
  final Color danger;
  final Color positive;

  final Color areaHabits;
  final Color areaHealth;
  final Color areaMoney;
  final Color areaQuests;

  /// The Indian food marks: veg (green), egg (yellow-brown), non-veg (red).
  final Color dietVeg;
  final Color dietEgg;
  final Color dietNonVeg;

  /// Soft glow behind progress and highlights; null in Day (no glows).
  final Color? glow;
  final Color shadow;

  /// Bottom navigation bar / rail background.
  final Color navBar;

  /// Rank gem colours, indexed by [PlayerRank.index].
  final List<GemColors> gems;

  bool get isNight => brightness == Brightness.dark;

  /// [mana] as a translucent tint for selected states (~16%).
  Color get manaTint => mana.withValues(alpha: 0.16);

  /// Colours of the gem for [rank].
  GemColors gem(PlayerRank rank) => gems[rank.index];

  /// The accent colour of a life area.
  Color area(LifeCategory category) => switch (category) {
    LifeCategory.habits => areaHabits,
    LifeCategory.health => areaHealth,
    LifeCategory.finances => areaMoney,
    LifeCategory.custom => areaQuests,
  };

  static const AppTokens night = AppTokens(
    brightness: Brightness.dark,
    bg: Color(0xFF0E1216),
    surface: Color(0xFF151B21),
    raised: Color(0xFF182129),
    line: Color(0xFF26313B),
    text: Color(0xFFE6EDF1),
    text2: Color(0xFFA7B3BC),
    muted: Color(0xFF8E9AA5),
    mana: Color(0xFF7FC8C0),
    onMana: Color(0xFF0E1216),
    reward: Color(0xFFE2B869),
    danger: Color(0xFFE08A80),
    positive: Color(0xFF8BCB9E),
    areaHabits: Color(0xFF93A9E6),
    areaHealth: Color(0xFF86C49B),
    areaMoney: Color(0xFFE0B46E),
    areaQuests: Color(0xFFD79CBA),
    dietVeg: Color(0xFF4CB86A),
    dietEgg: Color(0xFFD9A441),
    dietNonVeg: Color(0xFFE0705A),
    glow: Color(0x737FC8C0),
    shadow: Color(0xFF000000),
    navBar: Color(0xFF11161B),
    gems: [
      GemColors(
        stroke: Color(0xFF7FB0A9),
        letter: Color(0xFFD2EFEA),
        fillAlpha: 0.16,
      ),
      GemColors(
        stroke: Color(0xFF86C49B),
        letter: Color(0xFFC3E3CD),
        fillAlpha: 0.14,
      ),
      GemColors(
        stroke: Color(0xFF93A9E6),
        letter: Color(0xFFC5D3F5),
        fillAlpha: 0.14,
      ),
      GemColors(
        stroke: Color(0xFFB7A6E3),
        letter: Color(0xFFDCD3F4),
        fillAlpha: 0.14,
      ),
      GemColors(
        stroke: Color(0xFFE0A77A),
        letter: Color(0xFFF0D2BA),
        fillAlpha: 0.14,
      ),
      GemColors(
        stroke: Color(0xFFE2C46E),
        letter: Color(0xFFF2E2B4),
        fillAlpha: 0.16,
      ),
    ],
  );

  static const AppTokens day = AppTokens(
    brightness: Brightness.light,
    bg: Color(0xFFF4F1EA),
    surface: Color(0xFFFFFDF8),
    raised: Color(0xFFF0EBE1),
    line: Color(0xFFE2D9CB),
    text: Color(0xFF1C2227),
    text2: Color(0xFF515C66),
    muted: Color(0xFF5E6873),
    mana: Color(0xFF2E6B64),
    onMana: Color(0xFFFFFFFF),
    reward: Color(0xFF8C6219),
    // #B4483F nudged darker so it stays 4.5:1 on `raised`.
    danger: Color(0xFFB3473E),
    positive: Color(0xFF2F6A45),
    areaHabits: Color(0xFF3F5BA8),
    areaHealth: Color(0xFF37704C),
    areaMoney: Color(0xFF8C6219),
    areaQuests: Color(0xFF9A4A73),
    dietVeg: Color(0xFF1E7D3A),
    dietEgg: Color(0xFFA86B00),
    dietNonVeg: Color(0xFFA33A2A),
    glow: null,
    shadow: Color(0xFF56463C),
    navBar: Color(0xFFFBF8F2),
    gems: [
      GemColors(
        stroke: Color(0xFF3E7F79),
        letter: Color(0xFF2C5F5A),
        fillAlpha: 0.10,
      ),
      GemColors(
        stroke: Color(0xFF37704C),
        letter: Color(0xFF2E5E40),
        fillAlpha: 0.10,
      ),
      GemColors(
        stroke: Color(0xFF3F5BA8),
        letter: Color(0xFF2F468A),
        fillAlpha: 0.10,
      ),
      GemColors(
        stroke: Color(0xFF6A55A8),
        letter: Color(0xFF52408A),
        fillAlpha: 0.10,
      ),
      GemColors(
        stroke: Color(0xFFA5582A),
        letter: Color(0xFF824320),
        fillAlpha: 0.10,
      ),
      GemColors(
        stroke: Color(0xFF8C6219),
        letter: Color(0xFF6E4C12),
        fillAlpha: 0.12,
      ),
    ],
  );

  /// The tokens for [brightness].
  static AppTokens of(Brightness brightness) =>
      brightness == Brightness.dark ? night : day;

  @override
  AppTokens copyWith({
    Brightness? brightness,
    Color? bg,
    Color? surface,
    Color? raised,
    Color? line,
    Color? text,
    Color? text2,
    Color? muted,
    Color? mana,
    Color? onMana,
    Color? reward,
    Color? danger,
    Color? positive,
    Color? areaHabits,
    Color? areaHealth,
    Color? areaMoney,
    Color? areaQuests,
    Color? dietVeg,
    Color? dietEgg,
    Color? dietNonVeg,
    Color? glow,
    Color? shadow,
    Color? navBar,
    List<GemColors>? gems,
  }) => AppTokens(
    brightness: brightness ?? this.brightness,
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    line: line ?? this.line,
    text: text ?? this.text,
    text2: text2 ?? this.text2,
    muted: muted ?? this.muted,
    mana: mana ?? this.mana,
    onMana: onMana ?? this.onMana,
    reward: reward ?? this.reward,
    danger: danger ?? this.danger,
    positive: positive ?? this.positive,
    areaHabits: areaHabits ?? this.areaHabits,
    areaHealth: areaHealth ?? this.areaHealth,
    areaMoney: areaMoney ?? this.areaMoney,
    areaQuests: areaQuests ?? this.areaQuests,
    dietVeg: dietVeg ?? this.dietVeg,
    dietEgg: dietEgg ?? this.dietEgg,
    dietNonVeg: dietNonVeg ?? this.dietNonVeg,
    glow: glow ?? this.glow,
    shadow: shadow ?? this.shadow,
    navBar: navBar ?? this.navBar,
    gems: gems ?? this.gems,
  );

  @override
  AppTokens lerp(covariant AppTokens? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppTokens(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: c(bg, other.bg),
      surface: c(surface, other.surface),
      raised: c(raised, other.raised),
      line: c(line, other.line),
      text: c(text, other.text),
      text2: c(text2, other.text2),
      muted: c(muted, other.muted),
      mana: c(mana, other.mana),
      onMana: c(onMana, other.onMana),
      reward: c(reward, other.reward),
      danger: c(danger, other.danger),
      positive: c(positive, other.positive),
      areaHabits: c(areaHabits, other.areaHabits),
      areaHealth: c(areaHealth, other.areaHealth),
      areaMoney: c(areaMoney, other.areaMoney),
      areaQuests: c(areaQuests, other.areaQuests),
      dietVeg: c(dietVeg, other.dietVeg),
      dietEgg: c(dietEgg, other.dietEgg),
      dietNonVeg: c(dietNonVeg, other.dietNonVeg),
      glow: Color.lerp(glow, other.glow, t),
      shadow: c(shadow, other.shadow),
      navBar: c(navBar, other.navBar),
      gems: [
        for (var i = 0; i < gems.length; i++)
          GemColors.lerp(gems[i], other.gems[i], t),
      ],
    );
  }
}

/// Token access for widgets.
extension TokensX on BuildContext {
  /// The active theme's tokens (Night or Day).
  AppTokens get tokens {
    final theme = Theme.of(this);
    return theme.extension<AppTokens>() ?? AppTokens.of(theme.brightness);
  }

  /// HUD and stat text styles for the active theme.
  AppTextStyles get textStyles =>
      Theme.of(this).extension<AppTextStyles>() ?? AppTextStyles.from(tokens);
}
