import 'dart:math' as math;
import 'dart:ui';

import '../../../app/theme/app_typography.dart';
import '../../grove/art/pixel_art.dart';
import 'lantern_game.dart';
import 'lantern_sim.dart';

/// Colours of the night meadow and its lanterns (the approved mockup; the
/// same in both themes).
abstract final class LanternPalette {
  static const Color sky = Color(0xFF111A24);
  static const Color starBright = Color(0xFFC9D1D8);
  static const Color starDim = Color(0xFF8E9AA5);
  static const Color branch = Color(0xFF3B2F27);
  static const Color branchEdge = Color(0xFF4A3A2E);
  static const Color leaves = Color(0xFF2E5540);
  static const Color leavesLight = Color(0xFF3F6E52);
  static const Color string = Color(0xFF6F5A48);
  static const Color grass = Color(0xFF1B3024);
  static const Color earth = Color(0xFF172A20);
  static const Color blade = Color(0xFF2B4A34);
  static const Color shine = Color(0xFFFFFFFF);

  /// A lit lantern's symbol.
  static const Color symbolLit = Color(0xFF1A2230);

  /// Lantern light (also the lit body) and the unlit body.
  static const Color leaf = Color(0xFF86C49B);
  static const Color leafBody = Color(0xFF243A2E);
  static const Color moon = Color(0xFF93A9E6);
  static const Color moonBody = Color(0xFF232C45);
  static const Color star = Color(0xFFE2C46E);
  static const Color starBody = Color(0xFF3A3222);
  static const Color drop = Color(0xFF7FC8C0);
  static const Color dropBody = Color(0xFF1F3A38);

  /// HUD pills over the scene.
  static const Color pill = Color(0xCC0A0E12);
  static const Color pillSoft = Color(0xB30A0E12);
  static const Color pillLine = Color(0xFF26313B);
  static const Color dotEmpty = Color(0xFF26313B);

  /// The ROUND pill, WATCH and YOUR TURN.
  static const Color round = star;
  static const Color watch = moon;
  static const Color yourTurn = drop;

  static Color light(Lantern lantern) => switch (lantern) {
    Lantern.leaf => leaf,
    Lantern.moon => moon,
    Lantern.star => star,
    Lantern.drop => drop,
  };

  static Color body(Lantern lantern) => switch (lantern) {
    Lantern.leaf => leafBody,
    Lantern.moon => moonBody,
    Lantern.star => starBody,
    Lantern.drop => dropBody,
  };
}

/// Where a lantern hangs on the art grid: [cx] is its middle column (the
/// string), [top] the top of its cap, [stringFrom] where the string leaves
/// the branch.
typedef LanternSpot = ({int cx, int top, int stringFrom});

/// Where things go on screen.
///
/// The scene is drawn on the mockup's 195-pixel-wide art grid, one art
/// pixel being [unit] logical pixels (whole device pixels, so the art stays
/// crisp), chosen so at least [minVisibleWidth] art pixels show across (the
/// lanterns and their buttons fit) and the branches, lanterns and grass fit
/// between the HUD and the hint. The art is centred across; the upper
/// branch's leaves start right under the HUD, and the grass (where Pip
/// sits, between the lower lanterns) takes most of the spare height below
/// them. Pip is drawn at 1.5 art pixels per sprite pixel (24 art pixels
/// tall), as in the other games.
class LanternView {
  factory LanternView(
    Size size, {
    double devicePixelRatio = 1,
    double topInset = 0,
    double bottomInset = 0,
  }) {
    final dpr = devicePixelRatio <= 0 ? 1.0 : devicePixelRatio;
    double snap(double v) => (v * dpr).roundToDouble() / dpr;
    final top = topInset + hudSpace;
    final fit = math.max(
      0.5,
      math.min(
        size.width / minVisibleWidth,
        (size.height - top - bottomInset - bottomSpace) /
            (minGrassRow - blockTop),
      ),
    );
    final unit = crispScale(fit, dpr);
    final originY = snap(top - blockTop * unit);
    final minGrass = originY + minGrassRow * unit;
    final maxGrass = size.height - bottomInset - bottomSpace;
    final spare = math.max(0.0, maxGrass - minGrass);
    return LanternView._(
      size: size,
      devicePixelRatio: dpr,
      unit: unit,
      pipPixel: crispScale(1.5 * unit, dpr),
      left: snap((size.width - artWidth * unit) / 2),
      originY: originY,
      grassY: snap(minGrass + spare * 0.7),
    );
  }

  const LanternView._({
    required this.size,
    required this.devicePixelRatio,
    required this.unit,
    required this.pipPixel,
    required this.left,
    required this.originY,
    required this.grassY,
  });

  /// Room left for the HUD (pause, round, hearts and the status pill).
  static const double hudSpace = 104;

  /// Room below the grass line for the hint.
  static const double bottomSpace = 92;

  /// Width of the art grid, and how much of it must show across.
  static const double artWidth = 195;
  static const double minVisibleWidth = 176;

  /// Art rows: the top of the upper branch's leaves, and the lowest the
  /// grass line (Pip's feet) may be (under the lower lanterns).
  static const double blockTop = 56;
  static const double minGrassRow = 270;

  /// The middle column (Pip, and the line between left and right
  /// lanterns).
  static const double middle = 97.5;

  /// Tap targets are at least this big (logical pixels).
  static const double minTarget = 96;

  /// The mockup's lanterns.
  static LanternSpot spot(Lantern lantern) => switch (lantern) {
    Lantern.leaf => (cx: 52, top: 104, stringFrom: 75),
    Lantern.moon => (cx: 142, top: 112, stringFrom: 77),
    Lantern.star => (cx: 52, top: 226, stringFrom: 196),
    Lantern.drop => (cx: 142, top: 218, stringFrom: 196),
  };

  final Size size;
  final double devicePixelRatio;

  /// Logical pixels per art pixel.
  final double unit;

  /// Logical pixels per Pip sprite pixel (crisp).
  final double pipPixel;

  /// Screen x of the art grid's left edge (negative on narrow screens).
  final double left;

  /// Screen y of art row 0.
  final double originY;

  /// Screen y of the grass line Pip sits on.
  final double grassY;

  double get pipSize => pipPixel * 16;

  /// [value] on whole device pixels.
  double snap(double value) =>
      (value * devicePixelRatio).roundToDouble() / devicePixelRatio;

  /// Screen x of art column [gx], and y of art row [gy].
  double x(double gx) => left + gx * unit;
  double y(double gy) => originY + gy * unit;

  /// Screen centre of [lantern]'s body.
  Offset lanternCentre(Lantern lantern) {
    final s = spot(lantern);
    return Offset(x(s.cx + 0.5), y(s.top + 17.0));
  }

  /// Screen rect of [lantern]'s art (caps and body).
  Rect lanternRect(Lantern lantern) {
    final s = spot(lantern);
    return Rect.fromLTWH(
      x(s.cx - 12.0),
      y(s.top.toDouble()),
      25 * unit,
      34 * unit,
    );
  }

  /// [lantern]'s tap target: at least [minTarget] square, around the
  /// lantern (the mockup's 60×52 art pixels), kept on its side of the
  /// middle so the four never overlap.
  Rect target(Lantern lantern) {
    final centre = lanternCentre(lantern);
    final w = math.max(minTarget, 60 * unit);
    final h = math.max(minTarget, 52 * unit);
    final mid = x(middle);
    var left = centre.dx - w / 2;
    if (lantern == Lantern.leaf || lantern == Lantern.star) {
      left = math.min(left, mid - 2 - w);
    } else {
      left = math.max(left, mid + 2);
    }
    // Whole pixels, so the size stays exact.
    return Rect.fromLTWH(
      left.roundToDouble(),
      (centre.dy - h / 2).roundToDouble(),
      w,
      h,
    );
  }

  /// Screen rect of Pip's sprite (bottom centre on the grass, lifted by
  /// [hop] sprite heights), squashed by [scale].
  Rect pipRect({double hop = 0, (double, double) scale = (1, 1)}) {
    final (sx, sy) = scale;
    final w = pipSize * sx;
    final h = pipSize * sy;
    final feet = snap(grassY - hop * pipSize);
    return Rect.fromLTWH(x(middle) - w / 2, feet - h, w, h);
  }
}

/// 7×7 symbols drawn in each lantern, so colour is never the only cue.
const Map<Lantern, List<String>> _symbols = {
  Lantern.leaf: [
    '....XXX',
    '..XXXXX',
    '.XXXXX.',
    '.XXXX..',
    'XXXX...',
    'X.X....',
    'X......',
  ],
  Lantern.moon: [
    '..XXX..',
    '.XX....',
    'XX.....',
    'XX.....',
    'XX.....',
    '.XX....',
    '..XXX..',
  ],
  Lantern.star: [
    '...X...',
    '...X...',
    'XXXXXXX',
    '.XXXXX.',
    '..XXX..',
    '.XX.XX.',
    'X.....X',
  ],
  Lantern.drop: [
    '...X...',
    '..XXX..',
    '..XXX..',
    '.XXXXX.',
    '.XXXXX.',
    '.XXXXX.',
    '..XXX..',
  ],
};

/// Stars: (column, row, bright) on the art grid, repeated across wide
/// screens.
const List<(int, int, bool)> _stars = [
  (28, 34, true),
  (88, 22, false),
  (150, 40, true),
  (176, 120, false),
  (12, 150, true),
  (98, 170, false),
];

/// The upper branch across the screen: (from, to, top, bottom) columns and
/// rows; the first and last reach the screen's edges.
const List<(int, int, int, int)> _upperBranch = [
  (0, 40, 70, 77),
  (40, 90, 68, 75),
  (90, 150, 70, 77),
  (150, 195, 67, 75),
];

/// The lower branch from the left edge: (from, to, top, bottom).
const List<(int, int, int, int)> _lowerBranch = [
  (0, 60, 190, 196),
  (60, 120, 188, 198),
  (120, 168, 190, 196),
];

/// Leaf clusters: (x, y, w, h, light) on the upper branch (repeated) and at
/// the tip of the lower one.
const List<(int, int, int, int, bool)> _upperLeaves = [
  (8, 60, 16, 9, false),
  (10, 58, 10, 2, true),
  (84, 58, 18, 10, false),
  (88, 56, 8, 2, true),
  (168, 58, 20, 9, false),
  (172, 56, 10, 2, true),
];

const List<(int, int, int, int, bool)> _lowerLeaves = [
  (160, 182, 16, 9, false),
  (163, 180, 8, 2, true),
];

/// The grass's top edge relative to the grass line: (from, to, dy).
const List<(int, int, int)> _grassEdge = [
  (0, 20, 4),
  (20, 52, 0),
  (52, 90, 3),
  (90, 130, -1),
  (130, 168, 2),
  (168, 195, 0),
];

/// Grass blades: (x, w, h), standing on the grass edge.
const List<(int, int, int)> _blades = [
  (14, 2, 4),
  (60, 2, 4),
  (122, 2, 5),
  (176, 2, 4),
];

/// Sparkles around a lantern when the lanterns shimmer: (dx, dy) art
/// pixels from its centre.
const List<(int, int)> _sparkles = [(-15, -8), (15, -3), (-11, 12), (14, 14)];

/// Draws Lantern Echo from the game state. Shared by the engine scene
/// (inside custom renderables) and the Flutter fallback (custom painters),
/// so both look the same. Pip is drawn by the caller between [paintBack]
/// (sky, branches, lanterns and grass) and [paintFront] (sparkles and the
/// "+1").
abstract final class LanternPainter {
  /// How long the shimmer after a completed round lasts.
  static const double shimmerTime = 0.6;

  /// Sky, stars, branches, the meadow and the four lanterns.
  static void paintBack(
    Canvas canvas,
    LanternView view,
    LanternEchoGame game, {
    bool reduceMotion = false,
  }) {
    final size = view.size;
    final u = view.unit;
    final paint = Paint()..isAntiAlias = false;

    paint.color = LanternPalette.sky;
    canvas.drawRect(Offset.zero & size, paint);

    _tiles(view, (base) {
      for (final (gx, gy, bright) in _stars) {
        paint.color = bright
            ? LanternPalette.starBright
            : LanternPalette.starDim;
        canvas.drawRect(
          Rect.fromLTWH(base + gx * u, view.y(gy.toDouble()), u, u),
          paint,
        );
      }
    });

    // The upper branch reaches across the screen.
    paint.color = LanternPalette.branch;
    _tiles(view, (base) {
      for (final (from, to, top, bottom) in _upperBranch) {
        canvas.drawRect(
          Rect.fromLTRB(
            base + from * u,
            view.y(top.toDouble()),
            base + to * u,
            view.y(bottom.toDouble()),
          ),
          paint,
        );
      }
    });
    paint.color = LanternPalette.branchEdge;
    canvas.drawRect(Rect.fromLTWH(0, view.y(70), size.width, u), paint);
    _tiles(view, (base) {
      for (final (x, y, w, h, light) in _upperLeaves) {
        paint.color = light
            ? LanternPalette.leavesLight
            : LanternPalette.leaves;
        canvas.drawRect(
          Rect.fromLTWH(base + x * u, view.y(y.toDouble()), w * u, h * u),
          paint,
        );
      }
    });

    // The lower branch comes in from the left.
    paint.color = LanternPalette.branch;
    for (final (from, to, top, bottom) in _lowerBranch) {
      canvas.drawRect(
        Rect.fromLTRB(
          from == 0 ? 0 : view.x(from.toDouble()),
          view.y(top.toDouble()),
          view.x(to.toDouble()),
          view.y(bottom.toDouble()),
        ),
        paint,
      );
    }
    paint.color = LanternPalette.branchEdge;
    canvas.drawRect(
      Rect.fromLTRB(0, view.y(190), view.x(168), view.y(190) + u),
      paint,
    );
    for (final (x, y, w, h, light) in _lowerLeaves) {
      paint.color = light ? LanternPalette.leavesLight : LanternPalette.leaves;
      canvas.drawRect(
        Rect.fromLTWH(view.x(x.toDouble()), view.y(y.toDouble()), w * u, h * u),
        paint,
      );
    }

    // The meadow.
    final g = view.grassY;
    paint.color = LanternPalette.grass;
    _tiles(view, (base) {
      for (final (from, to, dy) in _grassEdge) {
        canvas.drawRect(
          Rect.fromLTRB(
            base + from * u,
            g + dy * u,
            base + to * u,
            size.height,
          ),
          paint,
        );
      }
    });
    paint.color = LanternPalette.earth;
    canvas.drawRect(
      Rect.fromLTRB(
        0,
        g + 10 * u,
        size.width,
        math.max(g + 10 * u, size.height),
      ),
      paint,
    );
    _tiles(view, (base) {
      paint.color = LanternPalette.blade;
      for (final (x, w, h) in _blades) {
        final edge = _edgeAt(x);
        canvas.drawRect(
          Rect.fromLTWH(base + x * u, g + (edge - h + 1) * u, w * u, h * u),
          paint,
        );
      }
    });

    for (final lantern in Lantern.values) {
      _lantern(canvas, view, game, lantern, reduceMotion: reduceMotion);
    }
  }

  /// Calls [draw] with the left edge of each copy of the art grid across
  /// the screen.
  static void _tiles(LanternView view, void Function(double base) draw) {
    final period = LanternView.artWidth * view.unit;
    var base = view.left;
    while (base > 0) {
      base -= period;
    }
    for (; base < view.size.width; base += period) {
      draw(base);
    }
  }

  static int _edgeAt(int x) {
    for (final (from, to, dy) in _grassEdge) {
      if (x >= from && x < to) return dy;
    }
    return 0;
  }

  /// How lit [lantern] looks right now: the body's mix toward its light
  /// (1 is fully lit) and the halo's strength.
  static ({double body, double halo, bool lit}) glow(
    LanternEchoGame game,
    Lantern lantern, {
    bool reduceMotion = false,
  }) {
    final sim = game.sim;
    final t = sim.clock;
    final lit = sim.isLit(lantern);
    var body = lit ? 1.0 : 0.0;
    var halo = 0.0;
    final from = sim.litFrom(lantern);
    final until = sim.litUntil(lantern);
    if (lit) {
      // A quick swell as it lights.
      halo = reduceMotion ? 1.0 : ((t - from) / 0.06).clamp(0.35, 1.0);
    } else if (until > 0 &&
        until.isFinite &&
        t - until < 0.12 &&
        sim.phase != LanternPhase.mistake) {
      // A soft fade as it dims (a mistake puts every light out at once).
      halo = reduceMotion ? 0.0 : 1 - (t - until) / 0.12;
    }

    // Every lantern shimmers once when a round is echoed back.
    final sinceDone = t - sim.roundDoneAt;
    if (sinceDone >= 0 && sinceDone < shimmerTime) {
      final s = reduceMotion
          ? 0.6
          : math.sin(sinceDone / shimmerTime * math.pi);
      halo = math.max(halo, 0.7 * s);
      body = math.max(body, 0.3 * s);
    }

    // The wrong lantern flickers dim.
    final sinceMistake = t - sim.mistakeAt;
    if (sim.wrong == lantern &&
        sinceMistake >= 0 &&
        sinceMistake < sim.config.flickerTime) {
      final on = reduceMotion || (sinceMistake / 0.07).floor().isEven;
      body = on ? 0.3 : 0.0;
      halo = 0;
    }

    // All four glow together at the end of the finale.
    if (sim.glowingTogether && lit) {
      final pulse = reduceMotion
          ? 0.0
          : 0.15 * math.sin((sim.finaleElapsed) * math.pi * 2.5);
      halo = 1.15 + pulse;
    }
    return (body: body, halo: halo, lit: lit);
  }

  static void _lantern(
    Canvas canvas,
    LanternView view,
    LanternEchoGame game,
    Lantern lantern, {
    required bool reduceMotion,
  }) {
    final u = view.unit;
    final s = LanternView.spot(lantern);
    final light = LanternPalette.light(lantern);
    final paint = Paint()..isAntiAlias = false;
    final dx = game.sway(lantern, reduceMotion: reduceMotion) * u;
    final (:body, :halo, :lit) = glow(
      game,
      lantern,
      reduceMotion: reduceMotion,
    );
    void rect(double x, double y, double w, double h, Color color) {
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH(view.x(x) + dx, view.y(y), w * u, h * u),
        paint,
      );
    }

    final cx = s.cx.toDouble();
    final top = s.top.toDouble();
    // The string stays put; a nudged lantern swings under it.
    paint.color = LanternPalette.string;
    canvas.drawRect(
      Rect.fromLTWH(
        view.x(cx),
        view.y(s.stringFrom.toDouble()),
        u,
        (top - s.stringFrom) * u,
      ),
      paint,
    );

    if (halo > 0) {
      final a = halo.clamp(0.0, 1.4);
      if (halo > 1) {
        rect(cx - 28, top - 14, 57, 60, light.withValues(alpha: 0.06 * a));
      }
      rect(cx - 22, top - 8, 45, 48, light.withValues(alpha: 0.10 * a));
      rect(cx - 17, top - 3, 35, 38, light.withValues(alpha: 0.18 * a));
    }

    final fill = Color.lerp(LanternPalette.body(lantern), light, body)!;
    rect(cx - 5, top, 11, 3, LanternPalette.branch);
    rect(cx - 11, top + 3, 23, 25, fill);
    rect(cx - 12, top + 5, 25, 21, fill);
    final rib = lit
        ? LanternPalette.shine.withValues(alpha: 0.35)
        : light.withValues(alpha: 0.18 + 0.2 * body);
    for (final ribX in const [-7, 0, 7]) {
      rect(cx + ribX, top + 4, 1, 23, rib);
    }
    rect(cx - 5, top + 28, 11, 3, LanternPalette.branch);
    rect(cx, top + 31, 1, 3, LanternPalette.string);

    final symbol = lit
        ? LanternPalette.symbolLit
        : light.withValues(alpha: 0.55 + 0.3 * body);
    paint.color = symbol;
    final rows = _symbols[lantern]!;
    for (var row = 0; row < rows.length; row++) {
      final line = rows[row];
      var col = 0;
      while (col < line.length) {
        if (line[col] != 'X') {
          col++;
          continue;
        }
        var end = col + 1;
        while (end < line.length && line[end] == 'X') {
          end++;
        }
        rect(cx - 3 + col, top + 12 + row, (end - col).toDouble(), 1, symbol);
        col = end;
      }
    }
  }

  /// Sparkles when the lanterns shimmer (the engine scene uses particles
  /// instead: it passes [drawSparkles] false) and the "+1" over Pip.
  ///
  /// [pointsLabel] writes the points ("+1").
  static void paintFront(
    Canvas canvas,
    LanternView view,
    LanternEchoGame game, {
    required String Function(int points) pointsLabel,
    bool reduceMotion = false,
    bool drawSparkles = true,
  }) {
    final sim = game.sim;
    final t = sim.clock;
    final u = view.unit;
    final paint = Paint()..isAntiAlias = false;
    for (final fx in game.effects) {
      final age = t - fx.clock;
      if (age < 0) continue;
      switch (fx.type) {
        case LanternEventType.roundComplete:
          if (drawSparkles && !reduceMotion && age < shimmerTime) {
            final fade = 1 - age / shimmerTime;
            for (final lantern in Lantern.values) {
              _sparkle(canvas, view, paint, lantern, age, fade);
            }
          }
          if (age < 0.9) {
            final rise = reduceMotion ? 0.0 : age * 22 * u;
            final alpha = (1 - (age - 0.45) / 0.45).clamp(0.0, 1.0);
            final pip = view.pipRect();
            _text(
              canvas,
              pointsLabel(1),
              Offset(pip.center.dx, pip.top - 6 * u - rise),
              LanternPalette.round.withValues(alpha: alpha),
              7.5 * u,
            );
          }
        case LanternEventType.finale:
          // Sparkles as the lanterns glow together.
          final together = Lantern.values.length * sim.config.finaleStep;
          final a = age - together;
          if (drawSparkles && !reduceMotion && a >= 0 && a < shimmerTime) {
            for (final lantern in Lantern.values) {
              _sparkle(canvas, view, paint, lantern, a, 1 - a / shimmerTime);
            }
          }
        case LanternEventType.echo:
        case LanternEventType.mistake:
        case LanternEventType.wait:
        case LanternEventType.watch:
        case LanternEventType.show:
        case LanternEventType.yourTurn:
        case LanternEventType.finaleLight:
        case LanternEventType.finish:
          break;
      }
    }
  }

  static void _sparkle(
    Canvas canvas,
    LanternView view,
    Paint paint,
    Lantern lantern,
    double age,
    double fade,
  ) {
    final u = view.unit;
    final centre = view.lanternCentre(lantern);
    paint.color = LanternPalette.light(lantern).withValues(alpha: fade);
    for (final (dx, dy) in _sparkles) {
      final at = centre + Offset(dx * u, (dy - age * 24) * u);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(view.snap(at.dx), view.snap(at.dy)),
          width: u,
          height: u,
        ),
        paint,
      );
    }
  }

  static void _text(
    Canvas canvas,
    String text,
    Offset centre,
    Color color,
    double fontSize,
  ) {
    if (color.a <= 0.01) return;
    // Left-aligned at an unbounded width, then centred by hand.
    final builder = ParagraphBuilder(ParagraphStyle(maxLines: 1))
      ..pushStyle(
        TextStyle(
          color: color,
          fontSize: fontSize,
          fontFamily: AppTypography.display,
          fontWeight: FontWeight.w700,
        ),
      )
      ..addText(text);
    final paragraph = builder.build()
      ..layout(const ParagraphConstraints(width: double.infinity));
    final width = paragraph.maxIntrinsicWidth;
    canvas.drawParagraph(
      paragraph,
      Offset(centre.dx - width / 2, centre.dy - paragraph.height / 2),
    );
    paragraph.dispose();
  }
}
