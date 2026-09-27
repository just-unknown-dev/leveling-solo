import 'dart:math' as math;
import 'dart:ui';

import '../../../app/theme/app_typography.dart';
import '../../grove/art/pixel_art.dart';
import 'glide_game.dart';
import 'glide_sim.dart';

/// Colours of the dusk sky (the approved mockup; the same in both themes).
abstract final class GlidePalette {
  /// Sky bands, top to bottom.
  static const Color sky = Color(0xFF1A1C33);
  static const Color sky2 = Color(0xFF201F3A);
  static const Color sky3 = Color(0xFF272441);
  static const Color sky4 = Color(0xFF2E2946);
  static const Color starBright = Color(0xFFC9D1D8);
  static const Color starDim = Color(0xFF8E9AA5);
  static const Color cloud = Color(0xFF2C2A48);
  static const Color cloudLow = Color(0xFF342F50);
  static const Color undergrowth = Color(0xFF1F2A2A);
  static const Color grass = Color(0xFF1B3024);
  static const Color grassBlade = Color(0xFF23402F);
  static const Color branch = Color(0xFF3B2F27);
  static const Color branchEdge = Color(0xFF4A3A2E);
  static const Color leaves = Color(0xFF2E5540);
  static const Color leavesLight = Color(0xFF3F6E52);
  static const Color canopyBack = Color(0xFF233F31);
  static const Color dew = Color(0xFFA6D8F0);
  static const Color shine = Color(0xFFFFFFFF);

  /// Pip's leaf, also the score pill in the HUD.
  static const Color leaf = Color(0xFFE0A77A);
  static const Color leafShade = Color(0xFFB97C4E);
  static const Color leafLight = Color(0xFFF4D6BE);
  static const Color score = Color(0xFFF0C9A6);
  static const Color wind = Color(0xFFE6EDF1);

  /// HUD pills over the scene.
  static const Color pill = Color(0xCC0A0E12);
}

/// Where things go on screen.
///
/// One world unit is [unit] logical pixels (whole device pixels, so the
/// pixel art stays crisp), chosen so at least [minVisibleWidth] units show
/// across and the play area ([GlideConfig.playHeight]) fits between the
/// HUD and a strip of grass. The canopy's edge (world y = 0) is at
/// [ceilingY], the grass (world y = playHeight) at [groundY]; on tall
/// screens the spare height goes to the canopy and the grass. The leaf
/// stays in the [column]; the world scrolls past it. Pip is drawn at 1.5
/// units per sprite pixel (24 units tall).
class GlideView {
  factory GlideView(
    Size size, {
    double devicePixelRatio = 1,
    double topInset = 0,
    double bottomInset = 0,
    GlideConfig config = const GlideConfig(),
  }) {
    final dpr = devicePixelRatio <= 0 ? 1.0 : devicePixelRatio;
    double snap(double v) => (v * dpr).roundToDouble() / dpr;
    final top = topInset + hudSpace;
    final height = config.playHeight;
    final fit = math.max(
      0.5,
      math.min(
        size.width / minVisibleWidth,
        (size.height - top - bottomInset) / (height + minGrass),
      ),
    );
    final unit = crispScale(fit, dpr);
    final playPx = height * unit;
    final spare = math.max(
      0.0,
      size.height - top - bottomInset - playPx - minGrass * unit,
    );
    final ceilingY = snap(top + spare * 0.4);
    return GlideView._(
      size: size,
      config: config,
      devicePixelRatio: dpr,
      unit: unit,
      pipPixel: crispScale(1.5 * unit, dpr),
      ceilingY: ceilingY,
      groundY: ceilingY + playPx,
      column: snap(size.width * 0.3),
    );
  }

  const GlideView._({
    required this.size,
    required this.config,
    required this.devicePixelRatio,
    required this.unit,
    required this.pipPixel,
    required this.ceilingY,
    required this.groundY,
    required this.column,
  });

  /// Room left for the HUD row above the canopy's edge.
  static const double hudSpace = 74;

  /// At least this many world units show across.
  static const double minVisibleWidth = 150;

  /// At least this much grass (world units) below the play area.
  static const double minGrass = 24;

  final Size size;
  final GlideConfig config;
  final double devicePixelRatio;

  /// Logical pixels per world unit (and per art pixel).
  final double unit;

  /// Logical pixels per Pip sprite pixel (crisp).
  final double pipPixel;

  /// Screen y of the canopy's edge (world y = 0).
  final double ceilingY;

  /// Screen y of the grass (world y = [GlideConfig.playHeight]).
  final double groundY;

  /// Screen x of the leaf.
  final double column;

  double get pipSize => pipPixel * 16;

  /// World units visible left and right of the leaf.
  double get worldLeft => column / unit;
  double get worldRight => (size.width - column) / unit;

  /// [value] on whole device pixels.
  double snap(double value) =>
      (value * devicePixelRatio).roundToDouble() / devicePixelRatio;

  double screenX(double x, double distance) => column + (x - distance) * unit;

  double screenY(double y) => ceilingY + y * unit;

  /// Screen point of a world point, on whole device pixels.
  Offset toScreen(double x, double y, double distance) =>
      Offset(snap(screenX(x, distance)), snap(screenY(y)));

  /// Screen centre of the leaf.
  Offset leafCentre(LeafGlideSim sim) => Offset(column, snap(screenY(sim.y)));

  /// Screen rect of Pip's sprite before tilting (bottom centre on its feet,
  /// just on the leaf), squashed by [scale].
  Rect pipRect(LeafGlideSim sim, {(double, double) scale = (1, 1)}) {
    final centre = leafCentre(sim);
    final (sx, sy) = scale;
    final w = pipSize * sx;
    final h = pipSize * sy;
    final feet = centre.dy - config.pipLift * unit;
    return Rect.fromLTWH(centre.dx - w / 2, feet - h, w, h);
  }

  /// Where the centre of [rect] (Pip) goes when the rider tilts by [tilt]
  /// around the leaf's centre [pivot].
  static Offset tilted(Offset point, Offset pivot, double tilt) {
    final d = point - pivot;
    final c = math.cos(tilt);
    final s = math.sin(tilt);
    return pivot + Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c);
  }
}

/// Sky bands: where each starts, as a share of the screen height (the
/// mockup's 0, 140, 250 and 340 of 422).
const List<(double, Color)> _bands = [
  (0, GlidePalette.sky),
  (140 / 422, GlidePalette.sky2),
  (250 / 422, GlidePalette.sky3),
  (340 / 422, GlidePalette.sky4),
];

/// Stars: (x across 0..1, y down the play area 0..1, bright).
const List<(double, double, bool)> _stars = [
  (0.12, 0.10, true),
  (0.36, 0.04, false),
  (0.50, 0.17, true),
  (0.77, 0.07, false),
  (0.91, 0.22, true),
  (0.24, 0.28, false),
];

/// Clouds: (x across 0..1, y down the play area 0..1, parallax, low), each
/// a long bar with a shorter one on top (the mockup's).
const List<(double, double, double, bool)> _clouds = [
  (0.08, 0.24, 0.12, false),
  (0.66, 0.40, 0.18, false),
  (0.21, 0.66, 0.26, true),
];

/// The undergrowth's skyline above the grass: (from, to, height) in units.
const List<(int, int, int)> _undergrowth = [
  (0, 14, 12),
  (14, 30, 20),
  (30, 52, 14),
  (52, 74, 24),
  (74, 96, 16),
  (96, 120, 22),
  (120, 142, 14),
  (142, 166, 20),
  (166, 195, 15),
];

/// The canopy's lower edge relative to the ceiling: (from, to, depth).
const List<(int, int, int)> _canopyBack = [
  (0, 16, 3),
  (16, 34, 6),
  (34, 52, 2),
  (52, 70, 7),
  (70, 88, 4),
  (88, 108, 7),
  (108, 126, 3),
  (126, 146, 6),
  (146, 164, 2),
  (164, 180, 5),
  (180, 195, 3),
];

const List<(int, int, int)> _canopyFront = [
  (0, 20, -2),
  (20, 40, 1),
  (40, 58, -3),
  (58, 78, 2),
  (78, 96, -1),
  (96, 116, 3),
  (116, 134, -2),
  (134, 154, 1),
  (154, 174, -3),
  (174, 195, 0),
];

/// Light on the canopy: (x, y from the ceiling, w, h).
const List<(int, int, int, int)> _canopyLights = [
  (10, -7, 6, 3),
  (62, -5, 8, 3),
  (120, -8, 6, 3),
  (168, -6, 6, 3),
];

/// Grass tufts along the course: (x, w, h), every 64 units.
const List<(int, int, int)> _tufts = [
  (6, 2, 3),
  (8, 1, 5),
  (31, 2, 2),
  (47, 1, 4),
];

/// The leaf, 40×8 art pixels: (x, y, w, h, colour) from its top-left.
const List<(int, int, int, int, Color)> _leafArt = [
  (4, 2, 32, 4, GlidePalette.leaf),
  (8, 0, 24, 2, GlidePalette.leaf),
  (8, 6, 24, 2, GlidePalette.leafShade),
  (0, 3, 4, 2, GlidePalette.leaf),
  (36, 3, 4, 1, GlidePalette.leafShade),
  (6, 4, 28, 1, GlidePalette.leafShade),
  (12, 1, 6, 1, GlidePalette.leafLight),
];

/// The pile of leaves, relative to its centre on the grass line: a soft
/// mound of fallen leaves ([GlideConfig.pileHeight] tall) with a few
/// strays.
const List<(int, int, int, int, Color)> _pileArt = [
  (-26, -3, 52, 3, GlidePalette.leafShade),
  (-22, -6, 44, 3, GlidePalette.leaf),
  (-16, -8, 32, 2, GlidePalette.leaf),
  (-9, -9, 18, 1, GlidePalette.leaf),
  (-20, -5, 8, 1, GlidePalette.leafLight),
  (2, -8, 7, 1, GlidePalette.leafLight),
  (-11, -7, 6, 1, GlidePalette.leafShade),
  (9, -5, 9, 1, GlidePalette.leafShade),
  (-4, -4, 10, 1, GlidePalette.leafLight),
  (-31, -2, 5, 2, GlidePalette.leaf),
  (26, -2, 6, 2, GlidePalette.leafShade),
];

/// Wind streaks behind the leaf after a gust: (dx, dy, length, alpha) from
/// the leaf's centre.
const List<(int, int, int, double)> _streaks = [
  (-50, -10, 14, 0.35),
  (-44, -4, 18, 0.25),
  (-52, 2, 12, 0.3),
];

/// Draws Leaf Glide from the game state. Shared by the engine scene (inside
/// custom renderables) and the Flutter fallback (custom painters), so both
/// look the same. Pip is drawn by the caller between [paintBack] (sky,
/// branches, dew and the leaf) and [paintFront] (bumps, sparkles and
/// points).
abstract final class GlidePainter {
  /// Sky, stars, clouds, undergrowth, grass, branches, the canopy, dew, the
  /// pile of leaves at the end, wind streaks and the leaf.
  ///
  /// The engine scene draws the wind streaks as particles and passes
  /// [drawStreaks] false.
  static void paintBack(
    Canvas canvas,
    GlideView view,
    LeafGlideGame game, {
    bool reduceMotion = false,
    bool drawStreaks = true,
  }) {
    final sim = game.sim;
    final size = view.size;
    final u = view.unit;
    final t = sim.clock;
    final paint = Paint()..isAntiAlias = false;

    for (var i = 0; i < _bands.length; i++) {
      final (from, color) = _bands[i];
      final to = i + 1 < _bands.length ? _bands[i + 1].$1 : 1.0;
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTRB(
          0,
          view.snap(from * size.height),
          size.width,
          view.snap(to * size.height),
        ),
        paint,
      );
    }

    final playHeight = view.groundY - view.ceilingY;
    for (var i = 0; i < _stars.length; i++) {
      final (fx, fy, bright) = _stars[i];
      final twinkle = reduceMotion
          ? 0.85
          : 0.65 + 0.35 * math.sin(t * (0.7 + i * 0.19) + i * 1.9);
      paint.color = (bright ? GlidePalette.starBright : GlidePalette.starDim)
          .withValues(alpha: twinkle.clamp(0.0, 1.0));
      canvas.drawRect(
        Rect.fromLTWH(
          view.snap(fx * size.width),
          view.snap(view.ceilingY + fy * playHeight),
          u,
          u,
        ),
        paint,
      );
    }

    // Clouds drift slower than the branches (still with reduced motion).
    for (final (fx, fy, parallax, low) in _clouds) {
      final w = (low ? 26 : 32) * u;
      final span = size.width + w;
      final shift = reduceMotion ? 0.0 : sim.distance * parallax * u;
      final x = view.snap((fx * size.width - shift) % span - w / 2);
      final y = view.snap(view.ceilingY + fy * playHeight);
      paint.color = low ? GlidePalette.cloudLow : GlidePalette.cloud;
      final bar = low ? 3 * u : 4 * u;
      canvas
        ..drawRect(Rect.fromLTWH(x, y, w, bar), paint)
        ..drawRect(Rect.fromLTWH(x + w * 0.22, y - bar, w * 0.5, bar), paint);
    }

    // The undergrowth's skyline (half speed, still with reduced motion).
    _repeat(view, reduceMotion ? 0 : sim.distance * 0.5, 195, (base) {
      paint.color = GlidePalette.undergrowth;
      for (final (from, to, height) in _undergrowth) {
        canvas.drawRect(
          Rect.fromLTRB(
            base + from * u,
            view.groundY - height * u,
            base + to * u,
            view.groundY,
          ),
          paint,
        );
      }
    });

    // Grass, with tufts moving with the branches.
    paint.color = GlidePalette.grass;
    canvas.drawRect(
      Rect.fromLTRB(0, view.groundY, size.width, size.height),
      paint,
    );
    _repeat(view, sim.distance, 64, (base) {
      paint.color = GlidePalette.grassBlade;
      for (final (x, w, h) in _tufts) {
        canvas.drawRect(
          Rect.fromLTWH(base + x * u, view.groundY - (h - 1) * u, w * u, h * u),
          paint,
        );
      }
    });

    // Branches fade away while the leaf settles at the end.
    final finale = sim.phase == GlidePhase.finale || sim.isOver;
    final branchAlpha = sim.endReason == GlideEndReason.time && finale
        ? (1 - sim.finaleProgress * 1.6).clamp(0.0, 1.0)
        : 1.0;
    if (branchAlpha > 0) {
      final fade = branchAlpha < 1;
      if (fade) {
        canvas.saveLayer(
          Offset.zero & size,
          Paint()..color = GlidePalette.shine.withValues(alpha: branchAlpha),
        );
      }
      for (final pair in sim.pairs) {
        final x = view.screenX(pair.x, sim.distance);
        if (x < -40 * u || x > size.width + 40 * u) continue;
        _pair(canvas, view, pair, view.snap(x));
      }
      if (fade) canvas.restore();
    }
    // Over the branches' roots.
    _canopy(canvas, view, sim.distance);
    if (branchAlpha > 0) {
      for (final pair in sim.pairs) {
        final dewY = pair.dewY;
        if (dewY == null || pair.dewTaken) continue;
        final bob = reduceMotion
            ? 0.0
            : (math.sin(t * 2.2 + pair.id) > 0 ? 1.0 : 0.0);
        final at = view.toScreen(pair.x, dewY - bob, sim.distance);
        if (at.dx < -8 * u || at.dx > size.width + 8 * u) continue;
        paintDew(canvas, at, u, alpha: branchAlpha);
      }
    }

    if (finale && sim.endReason == GlideEndReason.time) {
      final at = view.toScreen(sim.pileX, 0, sim.distance);
      final alpha = (sim.finaleProgress * 4).clamp(0.0, 1.0);
      final origin = Offset(at.dx, view.groundY);
      for (final (x, y, w, h, color) in _pileArt) {
        paint.color = color.withValues(alpha: alpha);
        canvas.drawRect(
          Rect.fromLTWH(origin.dx + x * u, origin.dy + y * u, w * u, h * u),
          paint,
        );
      }
    }

    if (drawStreaks && !reduceMotion) {
      for (final fx in game.effects) {
        final age = t - fx.clock;
        if (fx.type != GlideEventType.gust || age < 0 || age > 0.4) continue;
        final fade = 1 - age / 0.4;
        for (final (dx, dy, length, alpha) in _streaks) {
          final at = view.toScreen(
            fx.x + dx - age * 40,
            fx.y + dy,
            sim.distance,
          );
          paint.color = GlidePalette.wind.withValues(alpha: alpha * fade);
          canvas.drawRect(Rect.fromLTWH(at.dx, at.dy, length * u, u), paint);
        }
      }
    }

    paintLeaf(canvas, view.leafCentre(sim), u, sim.tilt);
  }

  /// Calls [draw] with the left edge of each [period]-unit tile of art
  /// scrolled by [offset] units, across the screen.
  static void _repeat(
    GlideView view,
    double offset,
    int period,
    void Function(double base) draw,
  ) {
    final u = view.unit;
    final width = period * u;
    final start = view.snap(-((offset * u) % width));
    for (var base = start; base < view.size.width; base += width) {
      draw(base);
    }
  }

  /// A branch from the canopy and one from the undergrowth, their tips
  /// edging the gap, with a twig on each; centred on screen x [x].
  static void _pair(Canvas canvas, GlideView view, BranchPair pair, double x) {
    final u = view.unit;
    final paint = Paint()..isAntiAlias = false;
    void rect(double left, double top, double w, double h, Color color) {
      paint.color = color;
      canvas.drawRect(Rect.fromLTWH(x + left * u, top, w * u, h * u), paint);
    }

    // The art reaches a unit past the hitbox: grazing it is free.
    final tipBottom = view.snap(view.screenY(pair.gapTop + 1));
    final tipTop = view.snap(view.screenY(pair.gapBottom - 1));
    final above = tipBottom - 4 * u;
    final below = view.size.height - (tipTop + 4 * u);

    // From the canopy.
    paint.color = GlidePalette.branch;
    canvas.drawRect(Rect.fromLTWH(x - 6 * u, 0, 12 * u, above), paint);
    paint.color = GlidePalette.branchEdge;
    canvas.drawRect(Rect.fromLTWH(x - 6 * u, 0, 2 * u, above), paint);
    final v = pair.variant;
    final twigTop = tipBottom - (44 + 12 * v) * u;
    if (twigTop > view.ceilingY + 8 * u) {
      _twig(canvas, x, twigTop, u, left: v.isEven);
    }
    rect(-12, tipBottom - 14 * u, 24, 10, GlidePalette.leaves);
    rect(-10, tipBottom - 4 * u, 20, 4, GlidePalette.leaves);
    rect(-8, tipBottom - 12 * u, 6, 3, GlidePalette.leavesLight);
    rect(2, tipBottom - 2 * u, 4, 2, GlidePalette.leavesLight);

    // From the undergrowth.
    paint.color = GlidePalette.branch;
    canvas.drawRect(
      Rect.fromLTWH(x - 6 * u, tipTop + 4 * u, 12 * u, below),
      paint,
    );
    paint.color = GlidePalette.branchEdge;
    canvas.drawRect(
      Rect.fromLTWH(x - 6 * u, tipTop + 4 * u, 2 * u, below),
      paint,
    );
    final twigBottom = tipTop + (48 + 10 * v) * u;
    if (twigBottom < view.groundY - 12 * u) {
      _twig(canvas, x, twigBottom, u, left: v.isOdd);
    }
    rect(-10, tipTop, 20, 4, GlidePalette.leaves);
    rect(-12, tipTop + 4 * u, 24, 10, GlidePalette.leaves);
    rect(-8, tipTop + 5 * u, 6, 3, GlidePalette.leavesLight);
    rect(3, tipTop + 10 * u, 4, 2, GlidePalette.leavesLight);
  }

  static void _twig(
    Canvas canvas,
    double x,
    double y,
    double u, {
    required bool left,
  }) {
    final paint = Paint()..isAntiAlias = false;
    final stick = left ? x - 18 * u : x + 6 * u;
    final cluster = left ? x - 24 * u : x + 14 * u;
    paint.color = GlidePalette.branch;
    canvas.drawRect(Rect.fromLTWH(stick, y, 12 * u, 3 * u), paint);
    paint.color = GlidePalette.leaves;
    canvas.drawRect(Rect.fromLTWH(cluster, y - 4 * u, 10 * u, 7 * u), paint);
    paint.color = GlidePalette.leavesLight;
    canvas.drawRect(
      Rect.fromLTWH(cluster + 2 * u, y - 3 * u, 4 * u, 2 * u),
      paint,
    );
  }

  /// The canopy: leaves from the top of the screen to the soft ceiling,
  /// moving with the branches.
  static void _canopy(Canvas canvas, GlideView view, double distance) {
    final u = view.unit;
    final paint = Paint()..isAntiAlias = false;
    final edge = view.ceilingY;
    paint.color = GlidePalette.leaves;
    canvas.drawRect(Rect.fromLTWH(0, 0, view.size.width, edge - 3 * u), paint);
    _repeat(view, distance, 195, (base) {
      paint.color = GlidePalette.canopyBack;
      for (final (from, to, depth) in _canopyBack) {
        canvas.drawRect(
          Rect.fromLTRB(
            base + from * u,
            edge - 4 * u,
            base + to * u,
            edge + depth * u,
          ),
          paint,
        );
      }
      paint.color = GlidePalette.leaves;
      for (final (from, to, depth) in _canopyFront) {
        canvas.drawRect(
          Rect.fromLTRB(
            base + from * u,
            edge - 4 * u,
            base + to * u,
            edge + depth * u,
          ),
          paint,
        );
      }
      paint.color = GlidePalette.leavesLight;
      for (final (x, y, w, h) in _canopyLights) {
        canvas.drawRect(
          Rect.fromLTWH(base + x * u, edge + y * u, w * u, h * u),
          paint,
        );
      }
    });
  }

  /// The leaf (40×8 art pixels of [p]) centred on [centre], tilted by
  /// [tilt] radians.
  static void paintLeaf(Canvas canvas, Offset centre, double p, double tilt) {
    final paint = Paint()..isAntiAlias = false;
    canvas
      ..save()
      ..translate(centre.dx, centre.dy);
    if (tilt != 0) canvas.rotate(tilt);
    for (final (x, y, w, h, color) in _leafArt) {
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH((x - 20) * p, (y - 4) * p, w * p, h * p),
        paint,
      );
    }
    canvas.restore();
  }

  /// A dew drop (6×7 art pixels of [p]) centred on [centre].
  static void paintDew(
    Canvas canvas,
    Offset centre,
    double p, {
    double alpha = 1,
  }) {
    final paint = Paint()..isAntiAlias = false;
    final o = centre - Offset(3 * p, 3 * p);
    void rect(double x, double y, double w, double h, Color color, double a) {
      paint.color = color.withValues(alpha: a * alpha);
      canvas.drawRect(
        Rect.fromLTWH(o.dx + x * p, o.dy + y * p, w * p, h * p),
        paint,
      );
    }

    rect(0, 0, 6, 7, GlidePalette.dew, 0.16);
    rect(2, 1, 2, 1, GlidePalette.dew, 1);
    rect(1, 2, 4, 3, GlidePalette.dew, 1);
    rect(2, 5, 2, 1, GlidePalette.dew, 1);
    rect(2, 2, 1, 1, GlidePalette.shine, 1);
  }

  /// Bumps after hits, dew sparkles and the points of gaps and dew drops.
  ///
  /// [pointsLabel] writes the points ("+1"). The engine scene draws dew
  /// sparkles as particles (unless the user asked for less motion) and
  /// passes [drawSparkles] false.
  static void paintFront(
    Canvas canvas,
    GlideView view,
    LeafGlideGame game, {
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
      final at = view.toScreen(fx.x, fx.y, sim.distance);
      switch (fx.type) {
        case GlideEventType.hit:
          if (age > 0.4) continue;
          // A soft bump: bits of leaf (or grass) puff out and fade.
          final fade = 1 - age / 0.4;
          paint.color =
              (fx.ground ? GlidePalette.grassBlade : GlidePalette.leavesLight)
                  .withValues(alpha: fade);
          final reach = (reduceMotion ? 6 : 4 + age * 30) * u;
          for (var i = 0; i < 6; i++) {
            final a = -math.pi / 2 + (i - 2.5) * 0.55;
            final c = at + Offset(math.cos(a), math.sin(a)) * reach;
            canvas.drawRect(
              Rect.fromCenter(
                center: Offset(view.snap(c.dx), view.snap(c.dy)),
                width: 2 * u,
                height: 2 * u,
              ),
              paint,
            );
          }
        case GlideEventType.dew:
          if (drawSparkles && age < 0.4) {
            final reach = (reduceMotion ? 4 : 2 + age * 18) * u;
            paint.color = GlidePalette.dew.withValues(alpha: 1 - age / 0.4);
            for (final d in const [
              Offset(1, 0),
              Offset(-1, 0),
              Offset(0, 1),
              Offset(0, -1),
            ]) {
              final c = at + d * reach;
              canvas.drawRect(
                Rect.fromCenter(
                  center: Offset(view.snap(c.dx), view.snap(c.dy)),
                  width: u,
                  height: u,
                ),
                paint,
              );
            }
          }
          _points(
            canvas,
            view,
            pointsLabel(1),
            at,
            age,
            GlidePalette.dew,
            reduceMotion: reduceMotion,
          );
        case GlideEventType.gap:
          // Floats up over Pip's head.
          _points(
            canvas,
            view,
            pointsLabel(1),
            Offset(view.column, view.snap(view.screenY(fx.y - 24))),
            age,
            GlidePalette.score,
            reduceMotion: reduceMotion,
          );
        case GlideEventType.gust:
        case GlideEventType.start:
        case GlideEventType.timeUp:
        case GlideEventType.finish:
          break;
      }
    }
  }

  static void _points(
    Canvas canvas,
    GlideView view,
    String text,
    Offset at,
    double age,
    Color color, {
    required bool reduceMotion,
  }) {
    if (age >= 0.9) return;
    final u = view.unit;
    final rise = reduceMotion ? 0.0 : age * 22 * u;
    final alpha = (1 - (age - 0.45) / 0.45).clamp(0.0, 1.0);
    _text(
      canvas,
      text,
      Offset(at.dx, at.dy - 10 * u - rise),
      color.withValues(alpha: alpha),
      7.5 * u,
    );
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
