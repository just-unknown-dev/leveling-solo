import 'dart:math' as math;
import 'dart:ui';

import '../../../app/theme/app_typography.dart';
import '../../grove/art/pixel_art.dart';
import 'firefly_game.dart';
import 'firefly_sim.dart';

/// Colours of the night meadow (the approved mockup; the same in both
/// themes).
abstract final class FireflyPalette {
  static const Color sky = Color(0xFF111A24);
  static const Color starBright = Color(0xFFC9D1D8);
  static const Color starDim = Color(0xFF8E9AA5);
  static const Color moon = Color(0xFFE6EDF1);
  static const Color moonShade = Color(0xFFC9D1D8);
  static const Color canopyBack = Color(0xFF1C3326);
  static const Color canopyFront = Color(0xFF244231);
  static const Color canopyLight = Color(0xFF2E5540);
  static const Color grass = Color(0xFF1B3024);
  static const Color earth = Color(0xFF172A20);
  static const Color blade = Color(0xFF2B4A34);

  /// Firefly light, also the jar count in the HUD.
  static const Color glow = Color(0xFFDFF5A0);
  static const Color glowCore = Color(0xFFF7FFE0);
  static const Color gold = Color(0xFFE2C46E);
  static const Color goldCore = Color(0xFFFFF6D6);
  static const Color puff = Color(0xFFC9D1D8);
  static const Color puffCore = Color(0xFFE6EDF1);
  static const Color sleepy = Color(0xFFA7B3BC);
  static const Color jarLid = Color(0xFF6F8A9A);
  static const Color glass = Color(0xFFA7C4D2);
  static const Color shine = Color(0xFFE6EDF1);

  /// HUD pills over the scene.
  static const Color pill = Color(0xCC0A0E12);
  static const Color pillSoft = Color(0xB30A0E12);
  static const Color pillLine = Color(0xFF26313B);
  static const Color barEmpty = Color(0xFF26313B);
}

/// Where things go on screen.
///
/// Across, the sim's field ([FireflyConfig.width] units) is scaled to fit
/// the width (centred on wide screens). Down, the fall from the canopy's
/// edge ([spawnY]) to the jar's mouth ([catchY]) is stretched to the
/// screen's height, so every screen plays the same run; below the jar's
/// mouth, and for all the art, one art pixel is [pixel] logical pixels
/// (whole device pixels, so pixels stay crisp). Pip is drawn at 1.5 art
/// pixels per sprite pixel (24 units tall, like its hitbox).
class FireflyView {
  factory FireflyView(
    Size size, {
    double devicePixelRatio = 1,
    double topInset = 0,
    FireflyConfig config = const FireflyConfig(),
  }) {
    final fit = math.max(
      1.0,
      math.min(size.width / config.width, size.height / 340),
    );
    final pixel = crispScale(fit, devicePixelRatio);
    final dpr = devicePixelRatio <= 0 ? 1.0 : devicePixelRatio;
    double snap(double v) => (v * dpr).roundToDouble() / dpr;
    final groundY = snap(size.height * 0.82);
    final catchY = groundY - config.groundDepth * pixel;
    var spawnY = snap(math.max(size.height * 0.16, topInset + 108));
    // Keep a real fall on short (landscape) screens.
    spawnY = math.min(spawnY, snap(math.max(0, catchY - 120)));
    return FireflyView._(
      size: size,
      config: config,
      unit: fit,
      pixel: pixel,
      pipPixel: crispScale(1.5 * fit, devicePixelRatio),
      fieldLeft: snap((size.width - config.width * fit) / 2),
      spawnY: spawnY,
      catchY: catchY,
      groundY: groundY,
    );
  }

  const FireflyView._({
    required this.size,
    required this.config,
    required this.unit,
    required this.pixel,
    required this.pipPixel,
    required this.fieldLeft,
    required this.spawnY,
    required this.catchY,
    required this.groundY,
  });

  final Size size;
  final FireflyConfig config;

  /// Logical pixels per world unit across.
  final double unit;

  /// Logical pixels per art pixel (crisp).
  final double pixel;

  /// Logical pixels per Pip sprite pixel (crisp).
  final double pipPixel;

  /// Screen x of the field's left edge.
  final double fieldLeft;

  /// Screen y of the canopy's edge (world y = 0).
  final double spawnY;

  /// Screen y of the jar's mouth (world y = [FireflyConfig.fallDistance]).
  final double catchY;

  /// Screen y of the grass Pip stands on.
  final double groundY;

  double get pipSize => pipPixel * 16;

  double screenX(double x) => fieldLeft + x * unit;

  double screenY(double y) {
    final d = config.fallDistance;
    if (y <= d) return spawnY + y / d * (catchY - spawnY);
    return catchY + (y - d) * pixel;
  }

  /// World x of a screen x (for pointers).
  double worldX(double x) => (x - fieldLeft) / unit;

  /// [value] rounded to the art pixel grid.
  double snap(double value) => (value / pixel).roundToDouble() * pixel;

  /// Screen point of a world point, on the art pixel grid.
  Offset toScreen(double x, double y) =>
      Offset(snap(screenX(x)), snap(screenY(y)));

  /// Screen rect of Pip's sprite (bottom centre on the feet).
  Rect pipRect(double pipX) {
    final size = pipSize;
    final left = snap(screenX(pipX) - size / 2);
    return Rect.fromLTWH(left, groundY - size, size, size);
  }

  /// Top-left of the jar (14×16 art pixels, lid included): the glass starts
  /// at the jar's mouth.
  Offset jarOrigin(double pipX) => Offset(
    snap(screenX(pipX + config.jarOffset) - 7 * pixel),
    catchY - 2 * pixel,
  );
}

/// The canopy's lower edge: (from, to, bottom) in art pixels, and where the
/// leaves catch the moonlight.
const List<(int, int, int)> _canopyBack = [
  (0, 12, 38),
  (12, 28, 48),
  (28, 44, 40),
  (44, 60, 52),
  (60, 76, 44),
  (76, 92, 56),
  (92, 108, 46),
  (108, 124, 54),
  (124, 140, 42),
  (140, 156, 50),
  (156, 170, 38),
  (170, 184, 44),
  (184, 195, 34),
];

const List<(int, int, int)> _canopyFront = [
  (0, 24, 28),
  (24, 42, 34),
  (42, 60, 26),
  (60, 78, 36),
  (78, 94, 30),
  (94, 110, 38),
  (110, 128, 28),
  (128, 146, 36),
  (146, 162, 26),
  (162, 180, 30),
  (180, 195, 22),
];

const List<(int, int, int, int)> _canopyLights = [
  (22, 30, 6, 4),
  (70, 32, 8, 4),
  (118, 30, 6, 4),
  (160, 28, 8, 4),
];

/// The canopy art is this tall; its lowest point is at the canopy's edge.
const int _canopyDepth = 56;

/// The grass's top edge relative to the ground line: (from, to, dy).
const List<(int, int, int)> _grassEdge = [
  (0, 18, 4),
  (18, 40, 0),
  (40, 66, 2),
  (66, 96, -2),
  (96, 126, 2),
  (126, 156, -1),
  (156, 176, 3),
  (176, 195, 0),
];

/// Grass blades: (x, dy, w, h) relative to the ground line.
const List<(int, int, int, int)> _blades = [
  (10, -3, 2, 4),
  (12, -5, 1, 3),
  (48, -2, 2, 4),
  (90, -4, 2, 5),
  (92, -6, 1, 3),
  (138, -3, 2, 4),
  (178, -4, 2, 5),
];

/// Stars: (x across the field 0..1, y down the sky 0..1, bright).
const List<(double, double, bool)> _stars = [
  (0.15, 0.14, false),
  (0.47, 0.11, true),
  (0.70, 0.19, false),
  (0.30, 0.26, true),
  (0.61, 0.33, false),
  (0.06, 0.36, true),
];

/// Dots of light in the jar, filled from the bottom: (x, y) in jar pixels.
const List<(int, int)> _jarDots = [
  (5, 13),
  (9, 13),
  (2, 12),
  (7, 11),
  (11, 12),
  (4, 9),
  (10, 9),
  (6, 7),
  (2, 6),
  (9, 5),
  (5, 4),
  (11, 3),
];

/// Draws Firefly Catch from the game state. Shared by the engine scene
/// (inside custom renderables) and the Flutter fallback (custom painters),
/// so both look the same. Pip is drawn by the caller between [paintBack]
/// (sky, canopy, grass and everything falling) and [paintFront] (the jar,
/// effects and the finale).
abstract final class FireflyPainter {
  /// Sky, stars, moon, canopy, grass and the falling things.
  static void paintBack(
    Canvas canvas,
    FireflyView view,
    FireflyGame game, {
    bool reduceMotion = false,
  }) {
    final size = view.size;
    final p = view.pixel;
    final t = game.sim.clock;
    final paint = Paint()..isAntiAlias = false;
    paint.color = FireflyPalette.sky;
    canvas.drawRect(Offset.zero & size, paint);

    // Stars between the canopy and the grass.
    final skyTop = view.spawnY;
    final skyHeight = view.groundY - skyTop;
    for (var i = 0; i < _stars.length; i++) {
      final (fx, fy, bright) = _stars[i];
      final twinkle = reduceMotion
          ? 0.85
          : 0.7 + 0.3 * math.sin(t * (0.7 + i * 0.17) + i * 1.9);
      paint.color =
          (bright ? FireflyPalette.starBright : FireflyPalette.starDim)
              .withValues(alpha: twinkle);
      canvas.drawRect(
        Rect.fromLTWH(
          view.snap(view.screenX(fx * view.config.width)),
          view.snap(skyTop + fy * skyHeight),
          p,
          p,
        ),
        paint,
      );
    }

    // The moon, just under the canopy on the right.
    final moon = Offset(
      view.snap(view.screenX(162)),
      view.snap(skyTop + 16 * p),
    );
    void moonRect(double x, double y, double w, double h, Color color) =>
        canvas.drawRect(
          Rect.fromLTWH(moon.dx + x * p, moon.dy + y * p, w * p, h * p),
          paint..color = color,
        );
    final moonColor = FireflyPalette.moon.withValues(alpha: 0.9);
    moonRect(2, 2, 10, 10, moonColor);
    moonRect(4, 0, 6, 14, moonColor);
    moonRect(0, 4, 14, 6, moonColor);
    moonRect(5, 5, 2, 2, FireflyPalette.moonShade);

    _canopy(canvas, view);
    _ground(canvas, view, t, reduceMotion: reduceMotion);

    // Everything falling, sinking or resting in the grass.
    final sim = game.sim;
    final fade = sim.phase == FireflyPhase.finale || sim.isOver
        ? (1 - sim.finaleProgress * 2).clamp(0.0, 1.0)
        : 1.0;
    for (final thing in sim.things) {
      var alpha = fade;
      if (thing.state == FallingState.settled) {
        final age = sim.clock - thing.settledAt;
        alpha *= 0.7 * (1 - age / sim.config.settleTime).clamp(0.0, 1.0);
      } else {
        // Lights up as it leaves the canopy.
        alpha *= (thing.y / 14).clamp(0.0, 1.0);
      }
      if (alpha <= 0.01) continue;
      final at = view.toScreen(thing.x, thing.y);
      final pulse = reduceMotion
          ? 1.0
          : 0.8 + 0.2 * math.sin(t * 2.4 + thing.id * 1.7);
      switch (thing.kind) {
        case FireflyKind.firefly:
          paintFirefly(canvas, at, p, alpha: alpha, pulse: pulse);
        case FireflyKind.golden:
          paintGolden(canvas, at, p, alpha: alpha, pulse: pulse);
        case FireflyKind.puff:
          paintPuff(canvas, at, p, alpha: alpha);
      }
    }
  }

  static void _canopy(Canvas canvas, FireflyView view) {
    final p = view.pixel;
    final paint = Paint()..isAntiAlias = false;
    final top = view.spawnY - _canopyDepth * p;
    // Leaves all the way up on tall screens.
    if (top > 0) {
      paint.color = FireflyPalette.canopyFront;
      canvas.drawRect(Rect.fromLTWH(0, 0, view.size.width, top + p), paint);
    }
    const period = 195;
    final start =
        view.fieldLeft - ((view.fieldLeft / (period * p)).ceil()) * period * p;
    for (var base = start; base < view.size.width; base += period * p) {
      void layer(List<(int, int, int)> steps, Color color) {
        paint.color = color;
        for (final (from, to, bottom) in steps) {
          canvas.drawRect(
            Rect.fromLTRB(
              base + from * p,
              top,
              base + to * p,
              top + bottom * p,
            ),
            paint,
          );
        }
      }

      layer(_canopyBack, FireflyPalette.canopyBack);
      layer(_canopyFront, FireflyPalette.canopyFront);
      paint.color = FireflyPalette.canopyLight;
      for (final (x, y, w, h) in _canopyLights) {
        canvas.drawRect(
          Rect.fromLTWH(base + x * p, top + y * p, w * p, h * p),
          paint,
        );
      }
    }
  }

  static void _ground(
    Canvas canvas,
    FireflyView view,
    double t, {
    required bool reduceMotion,
  }) {
    final p = view.pixel;
    final size = view.size;
    final ground = view.groundY;
    final paint = Paint()..isAntiAlias = false;
    const period = 195;
    final start =
        view.fieldLeft - ((view.fieldLeft / (period * p)).ceil()) * period * p;
    for (var base = start; base < size.width; base += period * p) {
      paint.color = FireflyPalette.grass;
      for (final (from, to, dy) in _grassEdge) {
        canvas.drawRect(
          Rect.fromLTRB(
            base + from * p,
            ground + dy * p,
            base + to * p,
            size.height,
          ),
          paint,
        );
      }
      paint.color = FireflyPalette.blade;
      for (final (x, dy, w, h) in _blades) {
        canvas.drawRect(
          Rect.fromLTWH(base + x * p, ground + dy * p, w * p, h * p),
          paint,
        );
      }
      // Two old fireflies asleep in the grass.
      for (final (x, dy, a) in const [(34, 22, 0.5), (150, 34, 0.4)]) {
        final glow = reduceMotion ? 1.0 : 0.75 + 0.25 * math.sin(t + x);
        paint.color = FireflyPalette.glow.withValues(alpha: a * glow);
        canvas.drawRect(
          Rect.fromLTWH(base + x * p, ground + dy * p, p, p),
          paint,
        );
      }
    }
    paint.color = FireflyPalette.earth;
    canvas.drawRect(
      Rect.fromLTRB(0, ground + 8 * p, size.width, size.height),
      paint,
    );
  }

  /// A firefly with its glow, its light at [at].
  static void paintFirefly(
    Canvas canvas,
    Offset at,
    double p, {
    double alpha = 1,
    double pulse = 1,
  }) {
    final paint = Paint()..isAntiAlias = false;
    _halo(canvas, at, p, 3, FireflyPalette.glow, 0.16 * pulse * alpha);
    paint.color = FireflyPalette.glow.withValues(alpha: 0.35 * alpha);
    canvas.drawRect(Rect.fromLTWH(at.dx - p, at.dy - p, 3 * p, 3 * p), paint);
    paint.color = FireflyPalette.glowCore.withValues(alpha: alpha);
    canvas.drawRect(Rect.fromLTWH(at.dx, at.dy, p, p), paint);
  }

  /// A soft square glow [r] art pixels around the pixel at [at], its
  /// corners cut so it reads round.
  static void _halo(
    Canvas canvas,
    Offset at,
    double p,
    int r,
    Color color,
    double alpha,
  ) {
    if (alpha <= 0) return;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = color.withValues(alpha: alpha);
    final side = (2 * r + 1) * p;
    canvas
      ..drawRect(
        Rect.fromLTWH(at.dx - r * p, at.dy - (r - 1) * p, side, side - 2 * p),
        paint,
      )
      ..drawRect(
        Rect.fromLTWH(at.dx - (r - 1) * p, at.dy - r * p, side - 2 * p, p),
        paint,
      )
      ..drawRect(
        Rect.fromLTWH(at.dx - (r - 1) * p, at.dy + r * p, side - 2 * p, p),
        paint,
      );
  }

  /// A golden mote: a small four-pointed star, its centre at [at].
  static void paintGolden(
    Canvas canvas,
    Offset at,
    double p, {
    double alpha = 1,
    double pulse = 1,
  }) {
    final paint = Paint()..isAntiAlias = false;
    _halo(canvas, at, p, 4, FireflyPalette.gold, 0.16 * pulse * alpha);
    paint.color = FireflyPalette.gold.withValues(alpha: alpha);
    canvas
      ..drawRect(Rect.fromLTWH(at.dx, at.dy - 3 * p, p, 7 * p), paint)
      ..drawRect(Rect.fromLTWH(at.dx - 3 * p, at.dy, 7 * p, p), paint)
      ..drawRect(Rect.fromLTWH(at.dx - p, at.dy - p, 3 * p, 3 * p), paint);
    paint.color = FireflyPalette.goldCore.withValues(alpha: alpha);
    canvas.drawRect(Rect.fromLTWH(at.dx, at.dy, p, p), paint);
  }

  /// A sleepy dandelion puff with its little "Z", centred on [at].
  static void paintPuff(
    Canvas canvas,
    Offset at,
    double p, {
    double alpha = 1,
  }) {
    final paint = Paint()..isAntiAlias = false;
    final o = at - Offset(6 * p, 6 * p);
    void rect(double x, double y, double w, double h, Color color, double a) {
      paint.color = color.withValues(alpha: a * alpha);
      canvas.drawRect(
        Rect.fromLTWH(o.dx + x * p, o.dy + y * p, w * p, h * p),
        paint,
      );
    }

    rect(0, 0, 12, 12, FireflyPalette.puff, 0.08);
    rect(3, 3, 6, 6, FireflyPalette.puff, 0.35);
    rect(5, 1, 2, 1, FireflyPalette.puff, 0.6);
    rect(1, 5, 1, 2, FireflyPalette.puff, 0.6);
    rect(10, 5, 1, 2, FireflyPalette.puff, 0.6);
    rect(5, 10, 2, 1, FireflyPalette.puff, 0.6);
    rect(5, 5, 2, 2, FireflyPalette.puffCore, 1);
    // Z.
    rect(14, -6, 3, 1, FireflyPalette.sleepy, 1);
    rect(16, -5, 1, 1, FireflyPalette.sleepy, 1);
    rect(15, -4, 1, 1, FireflyPalette.sleepy, 1);
    rect(14, -3, 3, 1, FireflyPalette.sleepy, 1);
  }

  /// Rows of the jar's 13 that glow for [count] points (full at 45).
  static int jarFillRows(double count) {
    if (count <= 0) return 0;
    return (13 * count / 45).ceil().clamp(1, 13);
  }

  /// The jar, its light, the effects and the fireflies flying home.
  ///
  /// [pointsLabel] writes a catch's points ("+1"). The engine scene draws
  /// its sparkles as particles and passes [drawSparkles] false.
  static void paintFront(
    Canvas canvas,
    FireflyView view,
    FireflyGame game, {
    required String Function(int points) pointsLabel,
    bool reduceMotion = false,
    bool drawSparkles = true,
  }) {
    final sim = game.sim;
    final t = sim.clock;
    final p = view.pixel;
    final paint = Paint()..isAntiAlias = false;
    final jar = view.jarOrigin(sim.pipX);
    void rect(double x, double y, double w, double h, Color color) {
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH(jar.dx + x * p, jar.dy + y * p, w * p, h * p),
        paint,
      );
    }

    final finale = sim.phase == FireflyPhase.finale || sim.isOver;
    final inJar = finale
        ? sim.score * (1 - sim.finaleProgress)
        : sim.score.toDouble();

    // The jar glows while catches count double.
    if (sim.glowing && !finale) {
      final pulse = reduceMotion ? 1.0 : 0.85 + 0.15 * math.sin(t * 2.2);
      final outer = FireflyPalette.glow.withValues(alpha: 0.07 * pulse);
      rect(-6, -2, 26, 20, outer);
      rect(-4, -4, 22, 2, outer);
      rect(-4, 18, 22, 2, outer);
      final inner = FireflyPalette.glow.withValues(alpha: 0.12 * pulse);
      rect(-3, 0, 20, 17, inner);
      rect(-2, -1, 18, 1, inner);
      rect(-2, 17, 18, 1, inner);
    }
    rect(1, 0, 12, 2, FireflyPalette.jarLid);
    rect(0, 2, 14, 14, FireflyPalette.glass.withValues(alpha: 0.28));
    final rows = jarFillRows(inJar);
    if (rows > 0) {
      rect(
        1,
        15 - rows.toDouble(),
        12,
        rows.toDouble(),
        FireflyPalette.glow.withValues(alpha: sim.glowing ? 0.45 : 0.3),
      );
      final dots = math.min(_jarDots.length, (inJar.ceil() + 2) ~/ 3);
      for (var i = 0; i < dots; i++) {
        final (x, y) = _jarDots[i];
        if (y < 15 - rows) continue;
        final a = reduceMotion ? 1.0 : 0.7 + 0.3 * math.sin(t * 1.8 + i * 2.1);
        rect(
          x.toDouble(),
          y.toDouble(),
          1,
          1,
          FireflyPalette.glowCore.withValues(alpha: a),
        );
      }
    }
    final edge = FireflyPalette.glass.withValues(alpha: 0.7);
    rect(0, 2, 1, 14, edge);
    rect(13, 2, 1, 14, edge);
    rect(0, 15, 14, 1, edge);
    rect(2, 3, 2, 4, FireflyPalette.shine.withValues(alpha: 0.35));

    // Sparkles and points of recent catches.
    for (final fx in game.effects) {
      final age = t - fx.clock;
      if (age < 0 || fx.type != FireflyEventType.caught) continue;
      final golden = fx.kind == FireflyKind.golden;
      final color = golden ? FireflyPalette.gold : FireflyPalette.glow;
      final at = view.toScreen(fx.x, fx.y);
      if (drawSparkles && !reduceMotion && age < 0.4) {
        final reach = (2 + age * (golden ? 26 : 18)) * p;
        paint.color = color.withValues(alpha: 1 - age / 0.4);
        for (final d in const [
          Offset(1, 0),
          Offset(-1, 0),
          Offset(0, 1),
          Offset(0, -1),
          Offset(0.7, 0.7),
          Offset(-0.7, 0.7),
          Offset(0.7, -0.7),
          Offset(-0.7, -0.7),
        ]) {
          final c = at + d * reach;
          canvas.drawRect(
            Rect.fromLTWH(view.snap(c.dx), view.snap(c.dy), p, p),
            paint,
          );
        }
      }
      if (age < 0.9) {
        final rise = reduceMotion ? 0.0 : age * 22 * p;
        final alpha = (1 - (age - 0.45) / 0.45).clamp(0.0, 1.0);
        _text(
          canvas,
          pointsLabel(fx.points),
          Offset(at.dx, view.catchY - 10 * p - rise),
          color.withValues(alpha: alpha),
          7.5 * p,
        );
      }
    }

    // Time's up: every caught firefly flies home.
    if (finale && !reduceMotion) {
      _flyHome(canvas, view, game);
    }
  }

  static void _flyHome(Canvas canvas, FireflyView view, FireflyGame game) {
    final sim = game.sim;
    final count = math.min(sim.caught, 40);
    if (count == 0) return;
    final p = view.pixel;
    final time = sim.finaleElapsed + (sim.isOver ? sim.config.finaleTime : 0);
    final mouth = view.jarOrigin(sim.pipX) + Offset(7 * p, 2 * p);
    for (var i = 0; i < count; i++) {
      final age = time - i * 0.5 / count;
      if (age <= 0) continue;
      // Spread from 0..1 per firefly, the same every frame.
      final f = (i * 0.618034) % 1;
      final g = (i * 0.414214 + 0.3) % 1;
      final rise = age * (80 + 60 * f) * view.unit;
      final drift =
          (g - 0.5) * 90 * view.unit * math.min(1, age * 1.4) +
          math.sin(age * 3 + i) * 5 * view.unit * math.min(1, age * 2);
      final alpha = (1 - (age - 0.9) / 0.6).clamp(0.0, 1.0);
      if (alpha <= 0) continue;
      final at = Offset(
        view.snap(mouth.dx + drift),
        view.snap(mouth.dy - rise),
      );
      if (at.dy < -8 * p) continue;
      if (i < sim.goldenCaught) {
        paintGolden(canvas, at, p, alpha: alpha);
      } else {
        paintFirefly(canvas, at, p, alpha: alpha);
      }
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
