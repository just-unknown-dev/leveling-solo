import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../l10n/l10n.dart';
import 'boss_labels.dart';

/// One boss's pixel art: a 16×16 grid of palette keys ('.' is transparent).
///
/// The bosses are bad habits drawn as soft, sleepy little creatures, never
/// scary ones. The palettes are the same in Night and Day.
@immutable
class BossArt {
  const BossArt({
    required this.rows,
    required this.palette,
    this.hovers = false,
  });

  /// Grid side in pixels.
  static const int size = 16;

  /// The transparent cell.
  static const String empty = '.';

  /// [size] rows of [size] palette keys each.
  final List<String> rows;
  final Map<String, Color> palette;

  /// Floats above the ground instead of standing on it.
  final bool hovers;

  /// One past the lowest row with any colour: where the art meets the
  /// ground.
  int get baseline {
    for (var y = size - 1; y >= 0; y--) {
      if (rows[y].split('').any((key) => key != empty)) return y + 1;
    }
    return size;
  }

  /// The art of [id].
  static BossArt of(BossId id) => switch (id) {
    BossId.snoozeSlime => snoozeSlime,
    BossId.doomscrollWisp => doomscrollWisp,
    BossId.clutterGolem => clutterGolem,
    BossId.impulseImp => impulseImp,
  };

  /// A sleepy lilac slime in a nightcap (ported from the design's Boss
  /// screen).
  static const BossArt snoozeSlime = BossArt(
    rows: [
      '...........WW...',
      '.ZZZ......NN....',
      '..Z.....NNN.....',
      '.ZZZ..NNNN......',
      '....nnnnnnnn....',
      '...OBBBBBBBBO...',
      '..OBHHBBBBBBBO..',
      '..OBBBBBBBBBBO..',
      '.OBBEEBBBBEEBBO.',
      '.OBBBBBBBBBBBBO.',
      '.OBBBBBEEBBBBBO.',
      '.OBBBBBBBBBBBBO.',
      'OBSBBBBBBBBBBSBO',
      'OSSSSSSSSSSSSSSO',
      '.OOOOOOOOOOOOOO.',
      '................',
    ],
    palette: {
      'O': Color(0xFF2A2645),
      'S': Color(0xFF6E6799),
      'B': Color(0xFF8C84B8),
      'H': Color(0xFFB5AEDB),
      'E': Color(0xFF1B1830),
      'N': Color(0xFF3F5BA8),
      'n': Color(0xFF2E4585),
      'W': Color(0xFFE6EDF1),
      'Z': Color(0xFFA7B3BC),
    },
  );

  /// A floating blue wisp, lit up by the phone it cannot put down.
  static const BossArt doomscrollWisp = BossArt(
    rows: [
      '.........OO.....',
      '........OHO.....',
      '.......OBO......',
      '.....OOBHBOO....',
      '....OBBHHBBBO...',
      '...OBBHBBBBBBO..',
      '..OBBBBBBBBBBBO.',
      '..OBGEBBBBGEBBO.',
      '..OBEEBBBBEEBBO.',
      '..OBgggBEBBBBBO.',
      'M.OggggggBBBBBO.',
      '..OPPPPPgBBBBSO.',
      '.MOPGGGPBBBBSO..',
      '..OPGGGPSSBSO...',
      '..OPPPPPOSSSO...',
      '...OOOOO..OSSO..',
    ],
    palette: {
      'O': Color(0xFF1F3346),
      'S': Color(0xFF5A8DB5),
      'B': Color(0xFF7FB3D9),
      'H': Color(0xFFCDE6F5),
      'g': Color(0xFFA6D6F0),
      'E': Color(0xFF10202C),
      'G': Color(0xFFBFF4F0),
      'P': Color(0xFF2B3440),
      'M': Color(0xFF9FE3DC),
    },
    hovers: true,
  );

  /// A friendly heap of boxes and books with a book for a hat.
  static const BossArt clutterGolem = BossArt(
    rows: [
      '................',
      '.....OOOOOO.....',
      '....ORRRRRrO....',
      '....OrrrrrrO....',
      '...OOOOOOOOOO...',
      '...OHHHHHHHHO...',
      '...OBEBBBBEBO...',
      '...OBEBBBBEBO...',
      '..OOBBBEEBBBOO..',
      '.OUOSSSSSSSSOGO.',
      '.OUOWWWWOBBBOGO.',
      '.OUOWwwWOBHBOGO.',
      '.OOOWWWWOBBBOOO.',
      '...OSSSSSSSSO...',
      '...OBBO..OBBO...',
      '...OOOO..OOOO...',
    ],
    palette: {
      'O': Color(0xFF3A2E25),
      'B': Color(0xFFC9A27A),
      'S': Color(0xFF9C7A55),
      'H': Color(0xFFE6CBA5),
      'E': Color(0xFF1C1510),
      'R': Color(0xFFE08A80),
      'r': Color(0xFFB8645C),
      'U': Color(0xFF93A9E6),
      'G': Color(0xFF86C49B),
      'W': Color(0xFFE6EDF1),
      'w': Color(0xFFA7B3BC),
    },
  );

  /// A small pink imp with soft horns, hugging a coin it just grabbed.
  static const BossArt impulseImp = BossArt(
    rows: [
      '................',
      '...h........h...',
      '...hh......hh...',
      '...OhOOOOOOhO...',
      '..OBBBBBBBBBBO..',
      '.OBHHBBBBBBBBBO.',
      '.OBHBBBBBBBBBBO.',
      '.OBBWEBBBBWEBBO.',
      '.OBBEEBBBBEEBBO.',
      '.OBBBEBBBBEBBBO.',
      '.OBBBBEEEEBBBBO.',
      '..OBBBBCCBBBBO..',
      'O..OSBCKCCBSO...',
      'SO.OSBCCcCBSO...',
      '.SSOSSSCCSSSO...',
      '...OOOO..OOOO...',
    ],
    palette: {
      'O': Color(0xFF4A2238),
      'B': Color(0xFFD79CBA),
      'S': Color(0xFFA86F8E),
      'H': Color(0xFFF0C8DC),
      'E': Color(0xFF1C0F18),
      'W': Color(0xFFFFFFFF),
      'h': Color(0xFFF2E2B4),
      'C': Color(0xFFE2C46E),
      'c': Color(0xFFB08A3C),
      'K': Color(0xFFF2E2B4),
    },
  );

  /// The colour at ([x], [y]); null where the art is transparent.
  Color? colorAt(int x, int y) {
    final key = rows[y][x];
    return key == empty ? null : palette[key];
  }

  /// The art as RGBA bytes ([size]×[size], row by row).
  Uint8List toRgba() {
    final bytes = Uint8List(size * size * 4);
    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final color = colorAt(x, y);
        if (color == null) continue;
        final i = (y * size + x) * 4;
        bytes[i] = (color.r * 255).round();
        bytes[i + 1] = (color.g * 255).round();
        bytes[i + 2] = (color.b * 255).round();
        bytes[i + 3] = (color.a * 255).round();
      }
    }
    return bytes;
  }
}

/// Builds and caches the bosses' 16×16 images for engine scenes.
///
/// Draw them scaled with `FilterQuality.none` so the pixels stay crisp.
abstract final class BossImages {
  static final Map<BossId, Future<ui.Image>> _cache = {};

  /// The image of [id], built on first use.
  static Future<ui.Image> image(BossId id) =>
      _cache[id] ??= _decode(BossArt.of(id));

  static Future<ui.Image> _decode(BossArt art) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      art.toRgba(),
      BossArt.size,
      BossArt.size,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }
}

/// A boss drawn crisp at [size] logical pixels (use multiples of 16).
///
/// Screen readers hear the boss's name and a short description.
class BossSprite extends StatelessWidget {
  const BossSprite({
    super.key,
    required this.id,
    this.size = 64,
    this.opacity = 1,
  });

  final BossId id;
  final double size;

  /// Draws the boss faded (e.g. once it is defeated).
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: bossSpriteLabel(context.l10n, id),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: BossArtPainter(BossArt.of(id), opacity: opacity),
        ),
      ),
    );
  }
}

/// Paints a [BossArt] cell by cell with anti-aliasing off, so the pixels
/// stay square at any size.
class BossArtPainter extends CustomPainter {
  const BossArtPainter(this.art, {this.opacity = 1, this.flipX = false});

  final BossArt art;
  final double opacity;
  final bool flipX;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.shortestSide / BossArt.size;
    final left = (size.width - cell * BossArt.size) / 2;
    final top = (size.height - cell * BossArt.size) / 2;
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < BossArt.size; y++) {
      for (var x = 0; x < BossArt.size; x++) {
        final color = art.colorAt(x, y);
        if (color == null) continue;
        paint.color = color.withValues(alpha: color.a * opacity);
        final column = flipX ? BossArt.size - 1 - x : x;
        canvas.drawRect(
          Rect.fromLTWH(left + column * cell, top + y * cell, cell, cell),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(BossArtPainter oldDelegate) =>
      oldDelegate.art != art ||
      oldDelegate.opacity != opacity ||
      oldDelegate.flipX != flipX;
}
