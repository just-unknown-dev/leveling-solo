import 'package:flutter/painting.dart';
import 'package:leveling_core/leveling_core.dart';

import 'pixel_art.dart';

/// Pixel art of the grove decorations sold in the shop, one grid pixel per
/// grove pixel. Colours are fixed (they are objects, not UI), chosen to sit
/// calmly in both the night and the dawn grove.
abstract final class DecorationArt {
  /// Art for decoration [item]; null for accessories.
  static PixelArt? of(ShopItemId item) => switch (item) {
    ShopItemId.lanternPost => lanternPost,
    ShopItemId.flowerBed => flowerBed,
    ShopItemId.bench => bench,
    ShopItemId.stonePath => stonePath,
    ShopItemId.starMobile => starMobile,
    ShopItemId.koi => koi,
    _ => null,
  };

  /// Decorations in the order they are drawn (back to front).
  static const List<ShopItemId> drawOrder = [
    ShopItemId.stonePath,
    ShopItemId.koi,
    ShopItemId.flowerBed,
    ShopItemId.bench,
    ShopItemId.lanternPost,
    ShopItemId.starMobile,
  ];

  static const Color _iron = Color(0xFF4A5864);
  static const Color _ironLight = Color(0xFF6B7682);
  static const Color _lamp = Color(0xFFF2D58A);
  static const Color _lampCore = Color(0xFFFFF1C4);
  static const Color _wood = Color(0xFF8A6A50);
  static const Color _woodLight = Color(0xFFA07E5E);
  static const Color _woodDark = Color(0xFF5A4636);
  static const Color _soil = Color(0xFF3A2E25);
  static const Color _leaf = Color(0xFF4F8A63);
  static const Color _leafLight = Color(0xFF6FA67F);
  static const Color _pink = Color(0xFFD79CBA);
  static const Color _lavender = Color(0xFFB7A6E3);
  static const Color _gold = Color(0xFFE2C46E);
  static const Color _white = Color(0xFFE6EDF1);
  static const Color _peach = Color(0xFFE0A77A);
  static const Color _stone = Color(0xFF7D8894);
  static const Color _stoneLight = Color(0xFF9FA9B3);
  static const Color _stoneDark = Color(0xFF55616C);
  static const Color _string = Color(0xFF8E9AA5);
  static const Color _koi = Color(0xFFE0A77A);
  static const Color _koiTail = Color(0xFFC97F55);
  static const Color _koiPatch = Color(0xFFF6EDE4);

  static final PixelArt lanternPost = PixelArt.fromRows(
    const [
      '..LLL..',
      '.LLLLL.',
      '.LGGGL.',
      '.LGYGL.',
      '.LGGGL.',
      '.LLLLL.',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '...P...',
      '..PPP..',
      '.PPPPP.',
    ],
    const {'L': _ironLight, 'G': _lamp, 'Y': _lampCore, 'P': _iron},
  );

  static final PixelArt flowerBed = PixelArt.fromRows(
    const [
      '..p......y......l.....',
      '.pcp....ycy....lcl..w.',
      '..p..w...y..p...l..wcw',
      '..g.wcw..g.pcp..g...w.',
      '.gGg.w.gGg..p.gGg.g.g.',
      'gggggggggggggggggggggg',
      'SSSSSSSSSSSSSSSSSSSSSS',
    ],
    const {
      'p': _pink,
      'y': _gold,
      'l': _lavender,
      'w': _white,
      'c': _peach,
      'g': _leaf,
      'G': _leafLight,
      'S': _soil,
    },
  );

  static final PixelArt bench = PixelArt.fromRows(
    const [
      '.BBBBBBBBBBBBBBBBBB.',
      '.bbbbbbbbbbbbbbbbbb.',
      '.L................L.',
      '.L................L.',
      'SSSSSSSSSSSSSSSSSSSS',
      'ssssssssssssssssssss',
      '.L................L.',
      '.L................L.',
      '.L................L.',
      '.L................L.',
    ],
    const {
      'B': _woodLight,
      'b': _wood,
      'L': _woodDark,
      'S': _woodLight,
      's': _wood,
    },
  );

  static final PixelArt stonePath = PixelArt.fromRows(
    const [
      '..hhhh..........',
      '.gggggg.........',
      '..ssss..........',
      '................',
      '................',
      '................',
      '................',
      '.........hhhh...',
      '........gggggg..',
      '.........ssss...',
      '................',
      '................',
      '................',
      '................',
      '.hhhh...........',
      'gggggg..........',
      '.ssss...........',
      '................',
      '................',
      '................',
      '................',
      '.........hhhhh..',
      '........ggggggg.',
      '.........sssss..',
      '................',
      '................',
      '................',
      '...hhhh.........',
      '..gggggg........',
      '...ssss.........',
    ],
    const {'h': _stoneLight, 'g': _stone, 's': _stoneDark},
  );

  static final PixelArt starMobile = PixelArt.fromRows(
    const [
      '......s......',
      '......s......',
      '......s......',
      '.bbbbbbbbbbb.',
      '..s...s...s..',
      '..s...s...s..',
      '..y...s...s..',
      '.yYy..s...s..',
      '..y...y...s..',
      '.....yYy..mm.',
      '....yyWyy.m..',
      '.....yyy..m..',
      '......y...mm.',
    ],
    const {
      's': _string,
      'b': _wood,
      'y': _gold,
      'Y': _lampCore,
      'W': _lampCore,
      'm': _white,
    },
  );

  static final PixelArt koi = PixelArt.fromRows(
    const [
      '................',
      'T.OOOO..........',
      'TTOWOOO.........',
      'T.OOOO..........',
      '................',
      '..........OWOO.T',
      '.........OOOOOTT',
      '..........OOOO.T',
      '................',
    ],
    const {'O': _koi, 'T': _koiTail, 'W': _koiPatch},
  );
}
