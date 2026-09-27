import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart';

/// One cell a mark or accessory paints: `(x, y)` on the 16×16 grid, the
/// colour [key] (see `PipPalette`) and the cell keys it may replace.
@immutable
class PipCell {
  const PipCell(this.x, this.y, this.key, this.replaces);

  final int x;
  final int y;
  final String key;

  /// Keys of the cells this one may paint over (`.` = transparent).
  final String replaces;
}

/// A composed 16×16 Pip: 16 rows of 16 colour keys (`.` = transparent).
@immutable
class PipGrid {
  PipGrid._(List<List<String>> cells, {required this.goldRim})
    : rows = List.unmodifiable([for (final row in cells) row.join()]);

  /// Each row as a 16-character string, top to bottom.
  final List<String> rows;

  /// Whether the outline is drawn in gold (fully grown).
  final bool goldRim;

  /// The key at column [x], row [y].
  String at(int x, int y) => rows[y][x];

  @override
  String toString() => rows.join('\n');
}

/// Pip's pixel art, ported from the approved design (Pip.dc.html).
///
/// Rows 0–3 hold what grows on Pip's head (one form per rank); rows 4–15 are
/// the body. Expressions replace face rows, extras add sparkles or a sleepy
/// Z, and growth marks are applied in [PipMark] order, each only over the
/// cells it is allowed to replace. Accessories go on last and never paint
/// over the eyes, mouth or rank pin ([protectedKeys]).
abstract final class PipArt {
  static const int size = 16;

  /// Rows 0–3 per form, E to S.
  static const Map<PipForm, List<String>> tops = {
    PipForm.sprout: [
      '.......LL.......',
      '......LLLl......',
      '.......lT.......',
      '........T.......',
    ],
    PipForm.twoLeaves: [
      '.....LL...LL....',
      '....LLLl.lLLL...',
      '......lLTLl.....',
      '........T.......',
    ],
    PipForm.bud: [
      '.......PP.......',
      '......PPPp......',
      '......LlTL......',
      '........T.......',
    ],
    PipForm.bloom: [
      '.......PPP......',
      '......PPYPP.....',
      '.......PPP......',
      '.......LTL......',
    ],
    PipForm.leafCrown: [
      '....P..PP..P....',
      '....PP.PP.PP....',
      '....PPPPPPPP....',
      '.....pppppp.....',
    ],
    PipForm.crown: [
      '....G..GG..G....',
      '....GG.KK.GG....',
      '....GGGGGGGG....',
      '.....gggggg.....',
    ],
  };

  /// Rows 4–15: the body.
  static const List<String> body = [
    '.....OOOOOO.....',
    '...OOBBBBBBOO...',
    '..OBBHHBBBBBBO..',
    '..OBHHBBBBBBBO..',
    '.OBBHBBBBBBBBBO.',
    '.OBBWEBBBBWEBBO.',
    '.OBBEEBBBBEEBBO.',
    '.OBCBBBBBBBBCBO.',
    '.OBBBBEBBEBBBBO.',
    '.OSBBBBEEBBBBSO.',
    '..OSSSSSSSSSSO..',
    '...OOOOOOOOOO...',
  ];

  /// Face rows replaced per expression (row index → row).
  static const Map<PipExpression, Map<int, String>> faces = {
    PipExpression.neutral: {},
    PipExpression.happy: {
      9: '.OBBEBBBBBBEBBO.',
      10: '.OBEBEBBBBEBEBO.',
      12: '.OBBBBEEEEBBBBO.',
      13: '.OSBBBBEEBBBBSO.',
    },
    PipExpression.cheer: {
      9: '.OBBEBBBBBBEBBO.',
      10: '.OBEBEBBBBEBEBO.',
      12: '.OBBBBEEEEBBBBO.',
      13: '.OSBBBBEEBBBBSO.',
    },
    PipExpression.thinking: {
      9: '.OBBEWBBBBEWBBO.',
      12: '.OBBBBBBEEBBBBO.',
      13: '.OSBBBBBBBBBBSO.',
    },
    PipExpression.sleepy: {
      9: '.OBBBBBBBBBBBBO.',
      12: '.OBBBBBBEBBBBBO.',
      13: '.OSBBBBBBBBBBSO.',
    },
  };

  /// Sparkles or a Z around the head, drawn only on empty cells.
  static const Map<PipExpression, Map<int, String>> extras = {
    PipExpression.cheer: {
      1: '..Y..........Y..',
      2: '.YYY........YYY.',
      3: '..Y..........Y..',
    },
    PipExpression.thinking: {
      1: '.............Y..',
      2: '............YYY.',
      3: '.............Y..',
    },
    // A 4×4 Z: at 3×3 the middle pixel sits straight down the centre and
    // reads as an "I".
    PipExpression.sleepy: {
      0: '............ZZZZ',
      1: '..............Z.',
      2: '.............Z..',
      3: '............ZZZZ',
    },
  };

  /// Growth marks, one per level within a form, with the design's exact
  /// cells. The gold rim has no cells: it turns the outline gold.
  static const Map<PipMark, List<PipCell>> growth = {
    PipMark.spot1: [PipCell(11, 7, 'S', 'BH')],
    PipMark.sash: [
      PipCell(3, 14, 'F', 'SB'),
      PipCell(4, 14, 'F', 'SB'),
      PipCell(5, 14, 'F', 'SB'),
      PipCell(6, 14, 'F', 'SB'),
      PipCell(7, 14, 'F', 'SB'),
      PipCell(8, 14, 'F', 'SB'),
      PipCell(9, 14, 'F', 'SB'),
      PipCell(10, 14, 'F', 'SB'),
      PipCell(11, 14, 'F', 'SB'),
      PipCell(12, 14, 'F', 'SB'),
    ],
    PipMark.spark1: [PipCell(14, 4, 'M', '.')],
    PipMark.spot2: [PipCell(4, 12, 'S', 'B')],
    PipMark.arms: [
      PipCell(0, 10, 'B', '.'),
      PipCell(0, 11, 'B', '.'),
      PipCell(15, 10, 'B', '.'),
      PipCell(15, 11, 'B', '.'),
    ],
    PipMark.tassel: [PipCell(11, 15, 'F', 'O'), PipCell(12, 15, 'F', 'O')],
    PipMark.spark2: [PipCell(1, 5, 'M', '.')],
    PipMark.eyeGlint: [PipCell(5, 10, 'W', 'E'), PipCell(11, 10, 'W', 'E')],
    PipMark.spot3: [PipCell(9, 7, 'S', 'BH')],
    PipMark.spark3: [PipCell(13, 1, 'M', '.')],
    PipMark.blush: [PipCell(4, 11, 'C', 'B'), PipCell(11, 11, 'C', 'B')],
    PipMark.rankPin: [PipCell(7, 14, 'R', 'F'), PipCell(8, 14, 'R', 'F')],
    PipMark.aura: [
      PipCell(0, 8, 'A', '.'),
      PipCell(15, 8, 'A', '.'),
      PipCell(2, 3, 'A', '.'),
      PipCell(13, 3, 'A', '.'),
    ],
    PipMark.spark4: [PipCell(15, 12, 'M', '.')],
    PipMark.goldRim: [],
  };

  /// Expressions that show the eye glint (the others have closed or curved
  /// eyes).
  static const Set<PipExpression> glintExpressions = {
    PipExpression.neutral,
    PipExpression.thinking,
  };

  /// Cells no accessory may paint over: eyes and mouth (`E`), eye whites and
  /// glint (`W`), and the rank pin (`R`).
  static const String protectedKeys = 'EWR';

  // Accessories sit behind Pip (back), across the belly below the mouth
  // (neck) or beside Pip (held). Back items only use cells outside the body
  // and may cover ambient sparks and aura; held items also cover the cape.
  static const String _outside = '.MA';
  static const String _held = '.MAVv';
  static const String _anything = 'OSBHCFM';

  /// Cells of each shop accessory, painted in this order.
  static const Map<ShopItemId, List<PipCell>> accessoryCells = {
    // Neck: a red neckerchief with a knot on the right and a tip below.
    // It stays inside Pip's outline, so held items still fit beside it.
    ShopItemId.bandana: [
      PipCell(3, 14, 'N', _anything),
      PipCell(4, 14, 'N', _anything),
      PipCell(5, 14, 'N', _anything),
      PipCell(6, 14, 'N', _anything),
      PipCell(7, 14, 'N', _anything),
      PipCell(8, 14, 'N', _anything),
      PipCell(9, 14, 'N', _anything),
      PipCell(10, 14, 'N', _anything),
      PipCell(11, 14, 'N', _anything),
      PipCell(12, 14, 'N', _anything),
      PipCell(7, 15, 'n', _anything),
      PipCell(8, 15, 'n', _anything),
      PipCell(13, 14, 'n', _anything),
    ],
    // Neck: a red collar with a small gold bell in the middle.
    ShopItemId.bell: [
      PipCell(3, 14, 'Q', _anything),
      PipCell(4, 14, 'Q', _anything),
      PipCell(5, 14, 'Q', _anything),
      PipCell(6, 14, 'Q', _anything),
      PipCell(9, 14, 'Q', _anything),
      PipCell(10, 14, 'Q', _anything),
      PipCell(11, 14, 'Q', _anything),
      PipCell(12, 14, 'Q', _anything),
      PipCell(7, 14, 'G', _anything),
      PipCell(8, 14, 'G', _anything),
      PipCell(7, 15, 'g', _anything),
      PipCell(8, 15, 'g', _anything),
    ],
    // Back: a cape falling behind both sides, darker at the collar and hem.
    // Arms stay in front of it.
    ShopItemId.cape: [
      PipCell(1, 6, 'v', _outside),
      PipCell(1, 7, 'V', _outside),
      PipCell(0, 8, 'V', _outside),
      PipCell(0, 9, 'V', _outside),
      PipCell(0, 10, 'V', _outside),
      PipCell(0, 11, 'V', _outside),
      PipCell(0, 12, 'V', _outside),
      PipCell(0, 13, 'V', _outside),
      PipCell(0, 14, 'V', _outside),
      PipCell(1, 14, 'V', _outside),
      PipCell(1, 15, 'v', _outside),
      PipCell(2, 15, 'v', _outside),
      PipCell(14, 6, 'v', _outside),
      PipCell(14, 7, 'V', _outside),
      PipCell(15, 8, 'V', _outside),
      PipCell(15, 9, 'V', _outside),
      PipCell(15, 10, 'V', _outside),
      PipCell(15, 11, 'V', _outside),
      PipCell(15, 12, 'V', _outside),
      PipCell(15, 13, 'V', _outside),
      PipCell(15, 14, 'V', _outside),
      PipCell(14, 14, 'V', _outside),
      PipCell(14, 15, 'v', _outside),
      PipCell(13, 15, 'v', _outside),
    ],
    // Back: two small leaves sprouting from Pip's upper back.
    ShopItemId.leafWings: [
      PipCell(1, 4, 'L', _outside),
      PipCell(0, 5, 'L', _outside),
      PipCell(1, 5, 'L', _outside),
      PipCell(2, 5, 'l', _outside),
      PipCell(0, 6, 'l', _outside),
      PipCell(1, 6, 'L', _outside),
      PipCell(1, 7, 'l', _outside),
      PipCell(14, 4, 'L', _outside),
      PipCell(15, 5, 'L', _outside),
      PipCell(14, 5, 'L', _outside),
      PipCell(13, 5, 'l', _outside),
      PipCell(15, 6, 'l', _outside),
      PipCell(14, 6, 'L', _outside),
      PipCell(14, 7, 'l', _outside),
    ],
    // Held: a lantern hanging at Pip's right side.
    ShopItemId.lantern: [
      PipCell(15, 12, 'g', _held),
      PipCell(15, 13, 'g', _held),
      PipCell(14, 14, 'I', _held),
      PipCell(15, 14, 'i', _held),
      PipCell(14, 15, 'g', _held),
      PipCell(15, 15, 'g', _held),
    ],
    // Held: a small blue book at Pip's left side.
    ShopItemId.book: [
      PipCell(0, 13, 'U', _held),
      PipCell(0, 14, 'U', _held),
      PipCell(1, 14, 'D', _held),
      PipCell(0, 15, 'u', _held),
      PipCell(1, 15, 'u', _held),
    ],
  };

  /// Slots in painting order: back first, then neck, then held.
  static const List<AccessorySlot> slotOrder = [
    AccessorySlot.back,
    AccessorySlot.neck,
    AccessorySlot.held,
  ];

  /// Composes Pip for [look] with [expression] and [accessories].
  static PipGrid forLook(
    PipLook look, {
    PipExpression expression = PipExpression.neutral,
    Map<AccessorySlot, ShopItemId> accessories = const {},
  }) => compose(
    form: look.form,
    marks: look.marks,
    expression: expression,
    accessories: accessories,
  );

  /// Composes Pip in [form] with [marks] (a prefix of [PipMark.values]).
  ///
  /// Accessories only apply in their own slot (a neck item in the back slot
  /// is ignored).
  static PipGrid compose({
    required PipForm form,
    List<PipMark> marks = const [],
    PipExpression expression = PipExpression.neutral,
    Map<AccessorySlot, ShopItemId> accessories = const {},
  }) {
    final rows = [...tops[form]!, ...body];
    faces[expression]!.forEach((i, row) => rows[i] = row);
    final grid = [for (final row in rows) row.split('')];

    extras[expression]?.forEach((i, row) {
      for (var x = 0; x < size; x++) {
        final c = row[x];
        if (c != '.' && grid[i][x] == '.') grid[i][x] = c;
      }
    });

    final glintOk = glintExpressions.contains(expression);
    for (final mark in marks) {
      if (mark == PipMark.eyeGlint && !glintOk) continue;
      for (final cell in growth[mark]!) {
        if (cell.replaces.contains(grid[cell.y][cell.x])) {
          grid[cell.y][cell.x] = cell.key;
        }
      }
    }

    for (final slot in slotOrder) {
      final item = accessories[slot];
      if (item == null || ShopCatalog.current.byId(item.name)?.slot != slot) {
        continue;
      }
      for (final cell in accessoryCells[item] ?? const <PipCell>[]) {
        final current = grid[cell.y][cell.x];
        if (protectedKeys.contains(current)) continue;
        if (cell.replaces.contains(current)) grid[cell.y][cell.x] = cell.key;
      }
    }

    return PipGrid._(grid, goldRim: marks.contains(PipMark.goldRim));
  }
}
