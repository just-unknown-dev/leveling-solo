import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart';

/// Colours of Pip's pixel art, keyed by the one-letter cell keys used in
/// [PipArt] grids (from the approved design, Pip.dc.html).
///
/// | key | what | colour |
/// | --- | --- | --- |
/// | `O` | outline | `#1E4A47`, gold `#B08A3C` once fully grown |
/// | `S` | body shade | `#5FA69F` |
/// | `B` | body | `#7FC8C0` |
/// | `H` | highlight | `#C9EEE9` |
/// | `C` | cheeks | `#E9A9A1` |
/// | `E` | eyes and mouth | `#10181C` |
/// | `W` | eye whites, glint | `#FFFFFF` |
/// | `L` / `l` | leaves | `#86C49B` / `#4F8A63` |
/// | `T` | stem | `#4F8A63` |
/// | `P` / `p` | petals (per form) | see [petal] |
/// | `G` / `g` | gold | `#E2C46E` / `#B08A3C` |
/// | `K` | crown gem | `#7FC8C0` |
/// | `F` | sash | the strongest area's colour (default `#D79CBA`) |
/// | `R` | rank pin | `#F2E2B4` |
/// | `M` | sparks | the form's stage colour |
/// | `A` | aura | the stage colour at 55% opacity |
/// | `Y` | cheer / idea sparkles | `#E2C46E` |
/// | `Z` | sleepy Z | `#A7B3BC` (Day: `#6B7680`) |
///
/// Shop accessories (designed in the same style):
///
/// | key | what | colour |
/// | --- | --- | --- |
/// | `N` / `n` | bandana, bandana shade | `#D9695F` / `#A8453E` |
/// | `Q` | bell collar | `#C8574E` (the bell itself is `G` / `g`) |
/// | `V` / `v` | cape, cape shade | `#7D6BC4` / `#5A4A99` |
/// | `I` / `i` | lantern light, lantern glow | `#F6D776` / `#FFF1BF` (frame `g`) |
/// | `U` / `u` | book cover, cover shade | `#5B7FC8` / `#3F5BA8` |
/// | `D` | book pages | `#F2E2B4` |
///
/// Leaf wings reuse the leaf colours `L` / `l`.
@immutable
class PipPalette {
  const PipPalette._({required this.sleepyZ, required this.stageE});

  /// Night: the design's palette as is.
  static const PipPalette night = PipPalette._(
    sleepyZ: Color(0xFFA7B3BC),
    stageE: Color(0xFFC9D1D8),
  );

  /// Day reuses the Night palette; only the pale grey sleepy Z and the
  /// E-rank sparks are darkened so they stay visible on parchment.
  static const PipPalette day = PipPalette._(
    sleepyZ: Color(0xFF6B7680),
    stageE: Color(0xFF8E9AA5),
  );

  static PipPalette of({required bool night}) =>
      night ? PipPalette.night : PipPalette.day;

  final Color sleepyZ;
  final Color stageE;

  static const Color outline = Color(0xFF1E4A47);
  static const Color goldOutline = Color(0xFFB08A3C);
  static const Color shade = Color(0xFF5FA69F);
  static const Color body = Color(0xFF7FC8C0);
  static const Color highlight = Color(0xFFC9EEE9);
  static const Color cheeks = Color(0xFFE9A9A1);
  static const Color eyes = Color(0xFF10181C);
  static const Color white = Color(0xFFFFFFFF);
  static const Color leaf = Color(0xFF86C49B);
  static const Color leafDark = Color(0xFF4F8A63);
  static const Color gold = Color(0xFFE2C46E);
  static const Color goldDark = Color(0xFFB08A3C);
  static const Color gem = Color(0xFF7FC8C0);
  static const Color rankPin = Color(0xFFF2E2B4);
  static const Color sparkle = Color(0xFFE2C46E);

  /// Sash colour when no area has XP yet (the Quests colour).
  static const Color defaultSash = Color(0xFFD79CBA);

  /// Opacity of the aura mark.
  static const double auraOpacity = 0.55;

  // Accessories.
  static const Color bandana = Color(0xFFD9695F);
  static const Color bandanaShade = Color(0xFFA8453E);
  static const Color collar = Color(0xFFC8574E);
  static const Color cape = Color(0xFF7D6BC4);
  static const Color capeShade = Color(0xFF5A4A99);
  static const Color lanternLight = Color(0xFFF6D776);
  static const Color lanternGlow = Color(0xFFFFF1BF);
  static const Color bookCover = Color(0xFF5B7FC8);
  static const Color bookShade = Color(0xFF3F5BA8);
  static const Color bookPages = Color(0xFFF2E2B4);

  /// The sash colour for [area] (the Night area colours).
  static Color sash(XpCategory? area) => switch (area) {
    XpCategory.habits => const Color(0xFF93A9E6),
    XpCategory.health => const Color(0xFF86C49B),
    XpCategory.finances => const Color(0xFFE0B46E),
    XpCategory.custom || null => defaultSash,
  };

  /// Colour of sparks and the aura for [form] (its rank's colour).
  Color stage(PipForm form) => switch (form) {
    PipForm.sprout => stageE,
    PipForm.twoLeaves => const Color(0xFF86C49B),
    PipForm.bud => const Color(0xFF93A9E6),
    PipForm.bloom => const Color(0xFFB7A6E3),
    PipForm.leafCrown => const Color(0xFFE0A77A),
    PipForm.crown => const Color(0xFFE2C46E),
  };

  /// Petal colour and its shade for [form] (only bud, bloom and leaf crown
  /// have petals; the others fall back to the bloom colours).
  static (Color, Color) petal(PipForm form) => switch (form) {
    PipForm.bud => (const Color(0xFF93A9E6), const Color(0xFF6F86C8)),
    PipForm.leafCrown => (const Color(0xFFE0A77A), const Color(0xFFB97C4E)),
    _ => (const Color(0xFFB7A6E3), const Color(0xFF8E7BC4)),
  };

  /// The colour of cell [key], or null for a transparent cell.
  Color? colorOf(
    String key, {
    required PipForm form,
    required XpCategory? sashArea,
    required bool goldRim,
  }) => switch (key) {
    'A' => stage(form).withValues(alpha: auraOpacity),
    'O' => goldRim ? goldOutline : outline,
    'S' => shade,
    'B' => body,
    'H' => highlight,
    'C' => cheeks,
    'E' => eyes,
    'W' => white,
    'L' => leaf,
    'l' || 'T' => leafDark,
    'P' => petal(form).$1,
    'p' => petal(form).$2,
    'G' => gold,
    'g' => goldDark,
    'K' => gem,
    'F' => sash(sashArea),
    'R' => rankPin,
    'M' => stage(form),
    'Y' => sparkle,
    'Z' => sleepyZ,
    'N' => bandana,
    'n' => bandanaShade,
    'Q' => collar,
    'V' => cape,
    'v' => capeShade,
    'I' => lanternLight,
    'i' => lanternGlow,
    'U' => bookCover,
    'u' => bookShade,
    'D' => bookPages,
    _ => null,
  };
}
