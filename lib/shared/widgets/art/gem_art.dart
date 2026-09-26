import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:leveling_core/leveling_core.dart';

/// The pixel art of each rank's gem (16×16).
///
/// O outline, H light facet, B body, S shade, D deep shade, T table,
/// W sparkle, G/g gold (the S-rank crown).
@immutable
class GemArt {
  const GemArt(this.rows, this.colors, this.glow);

  final List<String> rows;
  final Map<String, Color> colors;
  final Color glow;

  static GemArt of(PlayerRank rank) => _arts[rank.index];

  static Map<String, Color> _palette(List<int> c) => {
    'O': Color(c[0]),
    'H': Color(c[1]),
    'B': Color(c[2]),
    'S': Color(c[3]),
    'D': Color(c[4]),
    'T': Color(c[5]),
    'W': Color(c[6]),
    'G': const Color(0xFFE2C46E),
    'g': const Color(0xFFB08A3C),
  };

  static final List<GemArt> _arts = [
    // E: a raw quartz cluster, not cut yet.
    GemArt(
      const [
        '................',
        '.......OO.......',
        '......OHBO......',
        '.....OHHBBO.....',
        '....OHHHBBSO....',
        '....OHWHBBSO....',
        '...OOHHHBBSOO...',
        '..OHOHHHBBSOSO..',
        '..OHOHHHBBSOSO..',
        '..OHOHHHBBSOSO..',
        '..OHOHHHBBSOSO..',
        '..OSOSSSDDDODO..',
        '...OOSSSDDDOO...',
        '....OOOOOOOO....',
        '................',
        '................',
      ],
      _palette(const [
        0xFF2C4A47,
        0xFFE2F5F2,
        0xFFA9D6CF,
        0xFF7FB0A9,
        0xFF5A8A84,
        0xFFE2F5F2,
        0xFFFFFFFF,
      ]),
      const Color(0x59A9D6CF),
    ),
    // D: a first, simple cut.
    GemArt(
      const [
        '.......OO.......',
        '......OHBO......',
        '.....OHHBBO.....',
        '....OHHHBBBO....',
        '...OHHHHBBBBO...',
        '..OHHHHHBBBBBO..',
        '.OHHHHHHBBBBBBO.',
        'OHHHHHHHBBBBBBBO',
        'OSSSSSSSDDDDDDDO',
        '.OSSSSSSDDDDDDO.',
        '..OSSSSSDDDDDO..',
        '...OSSSSDDDDO...',
        '....OSSSDDDO....',
        '.....OSSDDO.....',
        '......OSDO......',
        '.......OO.......',
      ],
      _palette(const [
        0xFF24442F,
        0xFFD2EEDB,
        0xFF86C49B,
        0xFF5E9E74,
        0xFF3F7353,
        0xFFD2EEDB,
        0xFFFFFFFF,
      ]),
      const Color(0x6686C49B),
    ),
    // C: faceted, with a bright table and a sparkle.
    GemArt(
      const [
        '.......OO.......',
        '......OHBO......',
        '.....OHWBBO.....',
        '....OHHHBBBO....',
        '...OHHHHBBBBO...',
        '..OHHHHTTBBBBO..',
        '.OHHHHTTTTBBBBO.',
        'OHHHHTTTTTTBBBBO',
        'OSSSSTTTTTTDDDDO',
        '.OSSSSTTTTDDDDO.',
        '..OSSSSTTDDDDO..',
        '...OSSSSDDDDO...',
        '....OSSSDDDO....',
        '.....OSSDDO.....',
        '......OSDO......',
        '.......OO.......',
      ],
      _palette(const [
        0xFF2A3566,
        0xFFDCE4FA,
        0xFF93A9E6,
        0xFF6F86C8,
        0xFF4D5FA0,
        0xFFC5D3F5,
        0xFFFFFFFF,
      ]),
      const Color(0x7393A9E6),
    ),
    // B: an emerald (step) cut.
    GemArt(
      const [
        '................',
        '....OOOOOOOO....',
        '...OHHHHHBBBO...',
        '..OHTTTTTTTTBO..',
        '.OHHTHWHHBBTBBO.',
        '.OHHTHHHBBBTBBO.',
        '.OHHTHHBBBBTBBO.',
        '.OHHTHBBBBBTBBO.',
        '.OSSTSSSDDDTDDO.',
        '.OSSTSSDDDDTDDO.',
        '.OSSTSDDDDDTDDO.',
        '.OSSTDDDDDDTDDO.',
        '..OSTTTTTTTTDO..',
        '...OSSSSDDDDO...',
        '....OOOOOOOO....',
        '................',
      ],
      _palette(const [
        0xFF3C3066,
        0xFFECE5FA,
        0xFFB7A6E3,
        0xFF8E7BC4,
        0xFF6A589E,
        0xFFDCD3F4,
        0xFFFFFFFF,
      ]),
      const Color(0x80B7A6E3),
    ),
    // A: a brilliant cut that catches the light.
    GemArt(
      const [
        '..............W.',
        '.............WWW',
        '..............W.',
        '...OOOOOOOOOO...',
        '..OHWHBBBBSSSO..',
        '.OHHHHBBBBSSSSO.',
        'OHHHHHBBBBSSSSSO',
        'OOOOOOOOOOOOOOOO',
        '.OHHHHBBBBSSSDO.',
        '..OHHHBBBSSSDO..',
        '...OHHBBBSSDO...',
        '....OHBBBSDO....',
        '.....OHBSDO.....',
        '......OBDO......',
        '.......OO.......',
        '................',
      ],
      _palette(const [
        0xFF4E2F18,
        0xFFF8E1CD,
        0xFFE0A77A,
        0xFFB97C4E,
        0xFF8A5733,
        0xFFF8E1CD,
        0xFFFFF1E0,
      ]),
      const Color(0x8CE0A77A),
    ),
    // S: a white diamond under a gold crown.
    GemArt(
      const [
        'W...G..GG..G...W',
        '....GG.GG.GG....',
        '....gggggggg....',
        '...OOOOOOOOOO...',
        '..OHWHBBBBSSSO..',
        '.OHHHHBBBBSSSSO.',
        'OHHHHHBBBBSSSSSO',
        'OOOOOOOOOOOOOOOO',
        '.OHHHHBBBBSSSDO.',
        '..OHHHBBBSSSDO..',
        '...OHHBBBSSDO...',
        '....OHBBBSDO....',
        '.....OHBSDO.....',
        '......OBDO......',
        '.......OO.......',
        '................',
      ],
      _palette(const [
        0xFFB08A3C,
        0xFFFFFFFF,
        0xFFE6EDF1,
        0xFFB8C6D1,
        0xFF8B9BA8,
        0xFFFFFFFF,
        0xFFFFF6D6,
      ]),
      const Color(0x99E2C46E),
    ),
  ];
}
