import 'package:flutter/material.dart';

import '../../core/leveling/life_category.dart';

/// Paints a pixel grid crisply: each character of [rows] is one cell, `.` is
/// empty and every other character is looked up in [colors] (unknown
/// characters are skipped).
class PixelGridPainter extends CustomPainter {
  const PixelGridPainter(this.rows, this.colors);

  final List<String> rows;
  final Map<String, Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (rows.isEmpty) return;
    final cols = rows.first.length;
    final cell = Size(size.width / cols, size.height / rows.length);
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      for (var x = 0; x < row.length; x++) {
        final color = colors[row[x]];
        if (color == null) continue;
        paint.color = color;
        // Cells overlap by a hair so no seams show at fractional scales.
        canvas.drawRect(
          Rect.fromLTWH(
            x * cell.width,
            y * cell.height,
            cell.width + 0.5,
            cell.height + 0.5,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PixelGridPainter oldDelegate) =>
      oldDelegate.rows != rows || oldDelegate.colors != colors;
}

/// Small 8×8 pixel icons for the HUD. `X` is the icon colour, `S` its
/// shade (drawn darker).
enum PixelGlyph {
  bolt([
    '....XXX.',
    '...XXX..',
    '..XXX...',
    '.XXXXXX.',
    '...XXX..',
    '..XXX...',
    '.XXX....',
    '.X......',
  ]),
  heart([
    '.XX..XX.',
    'XXXXXXXX',
    'XXXXXXXX',
    'XXXXXXXX',
    '.XXXXXX.',
    '..XXXX..',
    '...XX...',
    '........',
  ]),
  coin([
    '..XXXX..',
    '.XXXXXX.',
    'XXXSSXXX',
    'XXSXXXXX',
    'XXXSSXXX',
    'XXXXXSXX',
    '.XXSSXX.',
    '..XXXX..',
  ]),
  flag([
    '.XXXXXX.',
    '.XXXXXXX',
    '.XXXXXX.',
    '.X......',
    '.X......',
    '.X......',
    '.X......',
    'XXX.....',
  ]),
  book([
    '........',
    'XXX..XXX',
    'XSSXXSSX',
    'XSSXXSSX',
    'XSSXXSSX',
    'XXXXXXXX',
    '...XX...',
    '........',
  ]),
  leaf([
    '.....XXX',
    '...XXXXX',
    '..XXXSXX',
    '.XXXSXX.',
    '.XXSXX..',
    '.XSXX...',
    'XSXX....',
    'X.......',
  ]),
  list([
    'XX.XXXXX',
    'XX......',
    '........',
    'XX.XXXXX',
    'XX......',
    '........',
    'XX.XXXX.',
    'XX......',
  ]),
  plus([
    '...XX...',
    '...XX...',
    '...XX...',
    'XXXXXXXX',
    'XXXXXXXX',
    '...XX...',
    '...XX...',
    '...XX...',
  ]),
  tick([
    '........',
    '......XX',
    '.....XX.',
    'XX..XX..',
    '.XXXX...',
    '..XX....',
    '........',
    '........',
  ]),
  arrow([
    '..X.....',
    '..XX....',
    '..XXX...',
    '..XXXX..',
    '..XXXX..',
    '..XXX...',
    '..XX....',
    '..X.....',
  ]),
  star([
    '...XX...',
    '...XX...',
    'XXXXXXXX',
    '.XXXXXX.',
    '..XXXX..',
    '.XXXXXX.',
    '.XX..XX.',
    'X......X',
  ]),
  spark([
    '...X....',
    '...X....',
    '..XXX...',
    'XXXXXXX.',
    '..XXX...',
    '...X....',
    '...X....',
    '........',
  ]);

  const PixelGlyph(this.rows);

  final List<String> rows;
}

/// One [PixelGlyph], [size] logical pixels square.
class PixelIcon extends StatelessWidget {
  const PixelIcon(
    this.glyph, {
    super.key,
    required this.color,
    this.size = 16,
    this.shade,
    this.semanticLabel,
  });

  final PixelGlyph glyph;
  final Color color;

  /// Multiples of 8 keep every cell on whole pixels.
  final double size;

  /// Colour of the `S` cells; defaults to [color] darkened.
  final Color? shade;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final icon = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: PixelGridPainter(glyph.rows, {
          'X': color,
          'S': shade ?? Color.lerp(color, Colors.black, 0.3)!,
        }),
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: icon)
        : Semantics(label: semanticLabel, image: true, child: icon);
  }
}

/// The pixel icon of each life area on the HUD.
extension LifeCategoryGlyph on LifeCategory {
  PixelGlyph get glyph => switch (this) {
    LifeCategory.habits => PixelGlyph.bolt,
    LifeCategory.health => PixelGlyph.heart,
    LifeCategory.finances => PixelGlyph.coin,
    LifeCategory.custom => PixelGlyph.flag,
  };
}
