import 'dart:math' as math;
import 'dart:ui';

import '../../grove/art/pixel_art.dart';
import 'pip_hop_game.dart';
import 'pip_hop_sim.dart';

/// Colours of the dusk pond (the approved mockup; the same in both themes).
abstract final class HopPalette {
  static const Color sky = Color(0xFF141C28);
  static const Color starBright = Color(0xFFC9D1D8);
  static const Color starDim = Color(0xFF8E9AA5);
  static const Color hillFar = Color(0xFF1A2432);
  static const Color hillNear = Color(0xFF1E2B38);
  static const Color water = Color(0xFF16283A);
  static const Color waterLine = Color(0xFF22405A);
  static const Color pad = Color(0xFF4F8A63);
  static const Color padLight = Color(0xFF6FA67F);
  static const Color padShade = Color(0xFF3F7352);
  static const Color mote = Color(0xFFE2C46E);
  static const Color arc = Color(0xFF7FC8C0);
  static const Color splash = Color(0xFFA6DCD5);
}

/// Where things go on screen: a pixel grid scale, the water line and the
/// column Pip runs in. World y points up from the water surface; screen y
/// points down.
class HopView {
  HopView(this.size, {double devicePixelRatio = 1})
    : scale = crispScale(
        math.max(1, math.min(size.width / 195, size.height / 300)),
        devicePixelRatio,
      ),
      // 1.5 world units per sprite pixel: Pip (16 px) is 24 units tall, the
      // same as its hitbox (HopConfig.bodyHeight / bodyHalfWidth).
      pipPixel = crispScale(
        1.5 * math.max(1, math.min(size.width / 195, size.height / 300)),
        devicePixelRatio,
      ),
      waterY = (size.height * 0.78).roundToDouble(),
      pipColumn = (size.width * 0.3).roundToDouble();

  final Size size;

  /// Logical pixels per world unit.
  final double scale;

  /// Logical pixels per Pip sprite pixel (Pip is 16 sprite pixels).
  final double pipPixel;

  /// Screen y of the pads' top (world y = 0).
  final double waterY;

  /// Screen x of Pip.
  final double pipColumn;

  double get pipSize => pipPixel * 16;

  /// Visible world units left and right of Pip.
  double get worldLeft => pipColumn / scale;
  double get worldRight => (size.width - pipColumn) / scale;

  Offset toScreen(double x, double y, double cameraX) =>
      Offset(pipColumn + (x - cameraX) * scale, waterY - y * scale);

  /// Screen rect of Pip's sprite (bottom centre on the feet).
  Rect pipRect(PipHopSim sim, double cameraX) {
    final feet = toScreen(sim.pipX, sim.pipY, cameraX);
    final (sx, sy) = sim.pipScale;
    final w = pipSize * sx;
    final h = pipSize * sy;
    return Rect.fromLTWH(feet.dx - w / 2, feet.dy - h, w, h);
  }

  /// Screen area Pip is drawn in (above the water surface).
  Rect get aboveWater =>
      Rect.fromLTRB(0, 0, size.width, waterY + surfaceDepth * scale);

  /// The water surface sits this far below the pads' top.
  static const double surfaceDepth = 4;
}

const List<(int, int, int)> _farHills = [
  (0, 24, 68),
  (24, 52, 78),
  (52, 80, 84),
  (80, 112, 76),
  (112, 140, 88),
  (140, 170, 80),
  (170, 195, 86),
];

const List<(int, int, int)> _nearHills = [
  (0, 36, 38),
  (36, 70, 46),
  (70, 104, 40),
  (104, 138, 50),
  (138, 170, 42),
  (170, 195, 48),
];

const List<(double, double, bool)> _stars = [
  (0.10, 0.14, false),
  (0.31, 0.22, true),
  (0.53, 0.17, false),
  (0.77, 0.24, true),
  (0.90, 0.15, false),
  (0.18, 0.31, true),
  (0.66, 0.33, false),
];

/// Draws Pip Hop's world from the game state. Shared by the engine scene
/// (inside custom renderables) and the Flutter fallback (custom painters),
/// so both look the same. Pip itself is drawn by the caller between
/// [paintBack] and [paintFront], so the water in front hides a sinking Pip.
abstract final class HopPainter {
  /// Sky, stars and parallax hills.
  static void paintBack(
    Canvas canvas,
    HopView view,
    PipHopGame game, {
    bool reduceMotion = false,
  }) {
    final size = view.size;
    final s = view.scale;
    final paint = Paint()..isAntiAlias = false;
    paint.color = HopPalette.sky;
    canvas.drawRect(Offset.zero & size, paint);

    final t = game.sim.clock;
    final skyHeight = view.waterY;
    for (var i = 0; i < _stars.length; i++) {
      final (fx, fy, bright) = _stars[i];
      final twinkle = reduceMotion
          ? 0.8
          : 0.6 + 0.4 * math.sin(t * (0.8 + i * 0.21) + i * 1.9);
      paint.color = (bright ? HopPalette.starBright : HopPalette.starDim)
          .withValues(alpha: twinkle.clamp(0.0, 1.0));
      final x = (fx * size.width / s).floorToDouble() * s;
      final y = (fy * skyHeight / s).floorToDouble() * s;
      canvas.drawRect(Rect.fromLTWH(x, y, s, s), paint);
    }

    _hills(canvas, view, game.cameraX * 0.2, _farHills, HopPalette.hillFar);
    _hills(canvas, view, game.cameraX * 0.45, _nearHills, HopPalette.hillNear);
  }

  static void _hills(
    Canvas canvas,
    HopView view,
    double offset,
    List<(int, int, int)> steps,
    Color color,
  ) {
    final s = view.scale;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = color;
    const period = 195.0;
    final start = -(offset % period);
    final bottom = view.waterY + HopView.surfaceDepth * s;
    for (var base = start; base * s < view.size.width; base += period) {
      for (final (from, to, height) in steps) {
        final left = ((base + from) * s).floorToDouble();
        final right = ((base + to) * s).ceilToDouble();
        if (right < 0) continue;
        final top = view.waterY - height * s;
        canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), paint);
      }
    }
  }

  /// Water, ripples, pads, motes, the jump arc and effects.
  static void paintFront(
    Canvas canvas,
    HopView view,
    PipHopGame game, {
    bool reduceMotion = false,
    bool drawSplashDroplets = true,
  }) {
    final sim = game.sim;
    final size = view.size;
    final s = view.scale;
    final cam = game.cameraX;
    final paint = Paint()..isAntiAlias = false;
    final t = sim.clock;

    // Water body.
    final surface = view.waterY + HopView.surfaceDepth * s;
    paint.color = HopPalette.water;
    canvas.drawRect(Rect.fromLTRB(0, surface, size.width, size.height), paint);
    paint.color = HopPalette.waterLine;
    canvas.drawRect(Rect.fromLTWH(0, surface, size.width, s), paint);

    // Ripples drift with the pads and shimmer a little.
    const rows = <(double, double, double)>[
      (16, 18, 0),
      (30, 26, 60),
      (54, 22, 25),
      (66, 16, 90),
    ];
    const spacing = 120.0;
    for (final (depth, width, phase) in rows) {
      final y = surface + depth * s;
      if (y > size.height) continue;
      final shimmer = reduceMotion ? 0.0 : math.sin(t * 1.3 + phase) * 3;
      final first =
          ((cam - view.worldLeft - phase) / spacing).floorToDouble() * spacing +
          phase;
      for (var x = first; x < cam + view.worldRight + spacing; x += spacing) {
        final p = view.toScreen(x + shimmer, 0, cam);
        canvas.drawRect(
          Rect.fromLTWH(
            p.dx.floorToDouble(),
            y,
            (width * s).roundToDouble(),
            s,
          ),
          paint,
        );
      }
    }

    // Lily pads.
    for (final pad in sim.pads) {
      final a = view.toScreen(pad.left, 0, cam);
      final b = view.toScreen(pad.right, 0, cam);
      if (b.dx < 0 || a.dx > size.width) continue;
      final w = b.dx - a.dx;
      final top = view.waterY;
      paint.color = HopPalette.pad;
      canvas.drawRect(
        Rect.fromLTRB(a.dx + 3 * s, top, b.dx - 3 * s, top + 2 * s),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTRB(a.dx, top + 2 * s, b.dx, top + 7 * s),
        paint,
      );
      paint.color = HopPalette.padShade;
      canvas.drawRect(
        Rect.fromLTRB(a.dx + 2 * s, top + 6 * s, b.dx - 2 * s, top + 7 * s),
        paint,
      );
      paint.color = HopPalette.padLight;
      canvas.drawRect(
        Rect.fromLTWH(a.dx + 4 * s, top, math.min(10 * s, w / 2), s),
        paint,
      );
      // The lily pad's notch.
      if (w > 16 * s) {
        paint.color = HopPalette.water;
        final notch = (a.dx + w * 0.68).floorToDouble();
        canvas
          ..drawRect(Rect.fromLTWH(notch, top, 2 * s, 2 * s), paint)
          ..drawRect(Rect.fromLTWH(notch + s * 0.5, top + 2 * s, s, s), paint);
      }
    }

    // Motes.
    for (final m in sim.motes) {
      if (m.collected) continue;
      final bob = reduceMotion ? 0.0 : (math.sin(t * 2 + m.id) > 0 ? 1.0 : 0.0);
      final c = view.toScreen(m.x, m.y + bob, cam);
      if (c.dx < -8 * s || c.dx > size.width + 8 * s) continue;
      paint.color = HopPalette.mote.withValues(alpha: 0.18);
      canvas.drawRect(
        Rect.fromCenter(center: c, width: 6 * s, height: 6 * s),
        paint,
      );
      paint.color = HopPalette.mote;
      canvas.drawRect(
        Rect.fromCenter(center: c, width: 2 * s, height: 2 * s),
        paint,
      );
    }

    // Where the current hop will come down (if let go now).
    if (!sim.grounded && sim.phase == HopPhase.running) {
      _arc(canvas, view, game);
    }

    // Effects.
    for (final fx in game.effects) {
      final age = t - fx.clock;
      if (age < 0) continue;
      switch (fx.type) {
        case HopEventType.splash:
          _splash(canvas, view, cam, fx, age, drawSplashDroplets);
        case HopEventType.mote:
          _sparkle(canvas, view, cam, fx, age);
        default:
          break;
      }
    }
  }

  static void _arc(Canvas canvas, HopView view, PipHopGame game) {
    final sim = game.sim;
    final c = sim.config;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = HopPalette.arc.withValues(alpha: 0.7);
    var x = sim.pipX;
    var y = sim.pipY;
    var vy = sim.pipVy;
    final v = sim.speed;
    const dt = 1 / 30;
    final dot = math.max(1.0, view.scale * 0.8);
    for (var i = 0; i < 60; i++) {
      x += v * dt;
      vy -= c.gravity * dt;
      y += vy * dt;
      if (y <= 0) break;
      if (i.isOdd) continue;
      final p = view.toScreen(x, y + 4, game.cameraX);
      canvas.drawRect(
        Rect.fromCenter(center: p, width: dot, height: dot),
        paint,
      );
    }
  }

  static void _splash(
    Canvas canvas,
    HopView view,
    double cam,
    HopFx fx,
    double age,
    bool droplets,
  ) {
    final s = view.scale;
    final paint = Paint()..isAntiAlias = false;
    final fade = (1 - age / 1.0).clamp(0.0, 1.0);
    // Rings spreading on the surface.
    final centre = view.toScreen(fx.x, 0, cam);
    final surface = view.waterY + HopView.surfaceDepth * s;
    for (var ring = 0; ring < 2; ring++) {
      final r = (6 + age * (26 + ring * 14)) * s;
      paint.color = HopPalette.splash.withValues(alpha: 0.5 * fade);
      canvas
        ..drawRect(
          Rect.fromLTWH(centre.dx - r, surface + ring * 2 * s, 4 * s, s),
          paint,
        )
        ..drawRect(
          Rect.fromLTWH(
            centre.dx + r - 4 * s,
            surface + ring * 2 * s,
            4 * s,
            s,
          ),
          paint,
        );
    }
    if (!droplets || age > 0.8) return;
    for (var i = 0; i < 7; i++) {
      final angle = -math.pi / 2 + (i - 3) * 0.32;
      final speed = 70 + (i % 3) * 18;
      final dx = math.cos(angle) * speed * age;
      final dy = -math.sin(angle) * speed * age - 0.5 * 300 * age * age;
      final p = view.toScreen(fx.x + dx, -dy, cam);
      if (p.dy > surface) continue;
      paint.color = HopPalette.splash.withValues(alpha: fade);
      canvas.drawRect(
        Rect.fromCenter(center: p, width: 2 * s, height: 2 * s),
        paint,
      );
    }
  }

  static void _sparkle(
    Canvas canvas,
    HopView view,
    double cam,
    HopFx fx,
    double age,
  ) {
    if (age > 0.45) return;
    final s = view.scale;
    final c = view.toScreen(fx.x, fx.y, cam);
    final reach = (2 + age * 16) * s;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = HopPalette.mote.withValues(alpha: 1 - age / 0.45);
    for (final d in const [
      Offset(1, 0),
      Offset(-1, 0),
      Offset(0, 1),
      Offset(0, -1),
    ]) {
      canvas.drawRect(
        Rect.fromCenter(center: c + d * reach, width: s, height: s),
        paint,
      );
    }
  }
}
