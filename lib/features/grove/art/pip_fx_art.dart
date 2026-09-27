import 'package:flutter/painting.dart';

import '../pip/pip_walker.dart';
import 'grove_art.dart';

/// The little things floating up from Pip in the grove: pixel hearts when
/// it is petted and Z's while it dozes. Drawn at grid scale by both the
/// engine scene and the Flutter fallback.
abstract final class PipFxArt {
  static const List<String> heart = [
    '.X.X.',
    'XXXXX',
    'XXXXX',
    '.XXX.',
    '..X..',
  ];

  static const List<String> z = ['XXXXX', '...X.', '..X..', '.X...', 'XXXXX'];

  /// Grid units per art pixel (Pip's own pixels are 3).
  static const double cell = 2;

  /// Hearts take the notice board pin's rose.
  static Color heartColor(GrovePalette p) => p.pin;

  /// Z's: moonlight by night, a soft slate by day (readable on the sky and
  /// the hills).
  static Color zColor(GrovePalette p) =>
      p.night ? p.starBright : const Color(0xFF5E7A8C);

  /// Paints [particles] (from [PipWalker.particles]) on a canvas in grid
  /// units.
  static void paint(
    Canvas canvas,
    GrovePalette palette,
    List<PipParticle> particles,
  ) {
    if (particles.isEmpty) return;
    final paint = Paint()..isAntiAlias = false;
    for (final particle in particles) {
      final alpha = particle.alpha;
      if (alpha <= 0) continue;
      final (rows, color) = switch (particle.kind) {
        PipParticleKind.heart => (heart, heartColor(palette)),
        PipParticleKind.z => (z, zColor(palette)),
      };
      paint.color = color.withValues(alpha: alpha);
      final centre = particle.position;
      final origin = Offset(
        centre.x - rows.first.length * cell / 2,
        centre.y - rows.length * cell / 2,
      );
      for (var y = 0; y < rows.length; y++) {
        final row = rows[y];
        var x = 0;
        while (x < row.length) {
          if (row[x] != 'X') {
            x++;
            continue;
          }
          var end = x + 1;
          while (end < row.length && row[end] == 'X') {
            end++;
          }
          canvas.drawRect(
            Rect.fromLTWH(
              origin.dx + x * cell,
              origin.dy + y * cell,
              (end - x) * cell,
              cell,
            ),
            paint,
          );
          x = end;
        }
      }
    }
  }
}
