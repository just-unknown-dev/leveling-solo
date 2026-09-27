import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';
import 'package:leveling_core/leveling_core.dart';

import 'decoration_art.dart';
import 'pixel_art.dart';

/// Colours of the grove scene. [night] matches the approved mockup; [day] is
/// the same scene at dawn for the Day theme (no stars, pollen for fireflies).
@immutable
class GrovePalette {
  const GrovePalette({
    required this.night,
    required this.sky,
    required this.starBright,
    required this.starDim,
    required this.moon,
    required this.moonShade,
    required this.hillFar,
    required this.hillNear,
    required this.ground,
    required this.groundEdge,
    required this.water,
    required this.waterLine,
    required this.lily,
    required this.lilyLight,
    required this.trunk,
    required this.leaves,
    required this.leavesShade,
    required this.glow,
    required this.board,
    required this.paper,
    required this.paperShade,
    required this.pin,
    required this.firefly,
  });

  final bool night;
  final Color sky;
  final Color starBright;
  final Color starDim;
  final Color moon;
  final Color moonShade;
  final Color hillFar;
  final Color hillNear;
  final Color ground;
  final Color groundEdge;
  final Color water;
  final Color waterLine;
  final Color lily;
  final Color lilyLight;
  final Color trunk;
  final Color leaves;
  final Color leavesShade;

  /// Glowing motes in the tree.
  final Color glow;
  final Color board;
  final Color paper;
  final Color paperShade;
  final Color pin;
  final Color firefly;

  static const GrovePalette nightPalette = GrovePalette(
    night: true,
    sky: Color(0xFF111A24),
    starBright: Color(0xFFC9D1D8),
    starDim: Color(0xFF8E9AA5),
    moon: Color(0xFFE6EDF1),
    moonShade: Color(0xFFC9D1D8),
    hillFar: Color(0xFF16222C),
    hillNear: Color(0xFF1B2B33),
    ground: Color(0xFF1E3530),
    groundEdge: Color(0xFF2C4A40),
    water: Color(0xFF1B3346),
    waterLine: Color(0xFF2A4A63),
    lily: Color(0xFF4F8A63),
    lilyLight: Color(0xFF6FA67F),
    trunk: Color(0xFF3A2E25),
    leaves: Color(0xFF2F5A45),
    leavesShade: Color(0xFF264A39),
    glow: Color(0xFFE2C46E),
    board: Color(0xFF5A4636),
    paper: Color(0xFFE6EDF1),
    paperShade: Color(0xFFC9D1D8),
    pin: Color(0xFFE08A80),
    firefly: Color(0xFFE2C46E),
  );

  static const GrovePalette dayPalette = GrovePalette(
    night: false,
    sky: Color(0xFFD9E6E6),
    starBright: Color(0xFFFFFDF8),
    starDim: Color(0xFFECF2F1),
    moon: Color(0xFFF6E9C2),
    moonShade: Color(0xFFEBD9A4),
    hillFar: Color(0xFFBBD0C8),
    hillNear: Color(0xFFA0C0B1),
    ground: Color(0xFF86AD8F),
    groundEdge: Color(0xFF9CC2A4),
    water: Color(0xFF7FAFC0),
    waterLine: Color(0xFFA9CFDB),
    lily: Color(0xFF3F7A53),
    lilyLight: Color(0xFF5E9A70),
    trunk: Color(0xFF6B5140),
    leaves: Color(0xFF4E8A63),
    leavesShade: Color(0xFF417854),
    glow: Color(0xFFE8B84E),
    board: Color(0xFF8A6A50),
    paper: Color(0xFFFFFDF8),
    paperShade: Color(0xFFE8E0D2),
    pin: Color(0xFFC9574C),
    firefly: Color(0xFFFFF6D8),
  );

  static GrovePalette of({required bool night}) =>
      night ? nightPalette : dayPalette;
}

/// A star in the grove sky.
@immutable
class GroveStar {
  const GroveStar(this.x, this.y, {this.bright = true});

  final double x;
  final double y;
  final bool bright;
}

/// The grove's game hotspots.
enum GroveHotspot { hop, breathe, boss, firefly, glide, lantern }

/// Pip's grove as pixel art on a [width]×[height] grid (the approved
/// mockup's 175×235 viewBox), drawn scaled by a whole number of device
/// pixels per grid pixel.
///
/// Static parts come from [background]; stars, glowing tree motes,
/// fireflies and Pip move over time with the pure functions below so the
/// engine scene and the Flutter fallback look the same.
abstract final class GroveArt {
  static const int width = 175;
  static const int height = 235;
  static const Size size = Size(175, 235);

  /// Pip stands here (centre of the feet), 48 grid pixels tall (3 grid
  /// pixels per sprite pixel).
  static const Offset pipFeet = Offset(74, 154);
  static const double pipSize = 48;

  static const List<GroveStar> stars = [
    GroveStar(12, 14),
    GroveStar(40, 30),
    GroveStar(66, 12),
    GroveStar(92, 38, bright: false),
    GroveStar(108, 20),
    GroveStar(24, 52, bright: false),
    GroveStar(160, 48),
    GroveStar(84, 64, bright: false),
    GroveStar(52, 76),
  ];

  /// Top-left corners of the 2×2 glowing motes in the tree.
  static const List<Offset> treeMotes = [
    Offset(138, 96),
    Offset(156, 104),
    Offset(146, 112),
  ];

  /// Where each firefly drifts around: over the meadow, around the
  /// Firefly Catch button rather than behind it.
  static const List<Offset> fireflyHomes = [
    Offset(92, 170),
    Offset(136, 225),
    Offset(78, 212),
    Offset(166, 213),
    Offset(30, 160),
  ];

  /// Top-left grid point of each hotspot button (the mockup's positions);
  /// the overlay moves buttons apart if they would overlap.
  ///
  /// Firefly Catch sits on the meadow under the tree, where the fireflies
  /// float: below the notice board, right of the pond and above the bench.
  /// Leaf Glide floats in the sky right over the tree's crown, where the
  /// leaves come from: under the moon and above Breathe. Lantern Echo hangs
  /// high in the sky on the left, well above Pip (the Shop lives in the
  /// grove's header).
  static Offset hotspotAnchor(GroveHotspot spot) => switch (spot) {
    GroveHotspot.hop => const Offset(16, 163),
    GroveHotspot.breathe => const Offset(113, 71),
    GroveHotspot.boss => const Offset(98, 159),
    GroveHotspot.firefly => const Offset(92, 185),
    GroveHotspot.glide => const Offset(84, 40),
    GroveHotspot.lantern => const Offset(6, 10),
  };

  /// Top-left grid point where a decoration's art is placed.
  static Offset decorationOrigin(GroveSlot slot) => switch (slot) {
    GroveSlot.lanternPost => const Offset(3, 146),
    GroveSlot.flowerBed => const Offset(140, 207),
    GroveSlot.bench => const Offset(106, 214),
    GroveSlot.stonePath => const Offset(84, 202),
    GroveSlot.starMobile => const Offset(125, 118),
    GroveSlot.koiPond => const Offset(38, 180),
  };

  /// The grove slot of decoration [item] (null for accessories).
  static GroveSlot? slotOf(ShopItemId item) =>
      ShopCatalog.current.byId(item.name)?.groveSlot;

  /// Grid rectangle a placed decoration covers.
  static Rect? decorationRect(ShopItemId item) {
    final slot = slotOf(item);
    final art = DecorationArt.of(item);
    if (slot == null || art == null) return null;
    final origin = decorationOrigin(slot);
    return Rect.fromLTWH(
      origin.dx,
      origin.dy,
      art.width.toDouble(),
      art.height.toDouble(),
    );
  }

  /// Where the lantern post's light sits (centre), for its glow.
  static Offset get lanternLight {
    final origin = decorationOrigin(GroveSlot.lanternPost);
    return origin + const Offset(3.5, 3.5);
  }

  /// Everything that does not move, as one piece of art.
  static PixelArt background(GrovePalette p) {
    final r = <PixelRect>[
      PixelRect(0, 0, width, height, p.sky),
      // Moon (a pale sun by day).
      PixelRect(132, 16, 10, 14, p.moon),
      PixelRect(130, 18, 14, 10, p.moon),
      PixelRect(134, 20, 2, 2, p.moonShade),
      PixelRect(138, 25, 2, 1, p.moonShade),
      // Far hills.
      ..._steps(const [
        (0, 22, 118),
        (22, 46, 110),
        (46, 70, 102),
        (70, 96, 108),
        (96, 124, 98),
        (124, 150, 106),
        (150, 175, 100),
      ], p.hillFar),
      // Near hills.
      ..._steps(const [
        (0, 30, 138),
        (30, 58, 130),
        (58, 88, 136),
        (88, 118, 126),
        (118, 148, 134),
        (148, 175, 128),
      ], p.hillNear),
      // Ground.
      PixelRect(0, 150, width, 85, p.ground),
      PixelRect(0, 150, width, 2, p.groundEdge),
      // Pond.
      PixelRect(18, 170, 54, 4, p.water),
      PixelRect(10, 174, 70, 24, p.water),
      PixelRect(18, 198, 54, 4, p.water),
      PixelRect(22, 182, 14, 1, p.waterLine),
      PixelRect(46, 190, 18, 1, p.waterLine),
      PixelRect(30, 195, 10, 1, p.waterLine),
      // Lily pads.
      PixelRect(26, 184, 9, 3, p.lily),
      PixelRect(27, 184, 4, 1, p.lilyLight),
      PixelRect(54, 176, 8, 3, p.lily),
      PixelRect(55, 176, 3, 1, p.lilyLight),
      // Tree.
      PixelRect(148, 118, 6, 34, p.trunk),
      PixelRect(136, 86, 22, 8, p.leaves),
      PixelRect(130, 92, 36, 14, p.leaves),
      PixelRect(126, 100, 44, 18, p.leaves),
      PixelRect(134, 108, 10, 4, p.leavesShade),
      PixelRect(152, 96, 8, 4, p.leavesShade),
      for (final m in treeMotes)
        PixelRect(m.dx.toInt(), m.dy.toInt(), 2, 2, p.glow),
      // Notice board (the weekly boss).
      PixelRect(106, 150, 2, 16, p.trunk),
      PixelRect(128, 150, 2, 16, p.trunk),
      PixelRect(102, 132, 32, 20, p.board),
      PixelRect(106, 135, 11, 13, p.paper),
      PixelRect(120, 136, 10, 9, p.paperShade),
      PixelRect(110, 135, 2, 2, p.pin),
    ];
    return PixelArt(width: width, height: height, rects: r);
  }

  static List<PixelRect> _steps(List<(int, int, int)> steps, Color color) => [
    for (final (from, to, top) in steps)
      PixelRect(from, top, to - from, height - top, color),
  ];

  // --- Motion (t in seconds) ---

  /// Opacity of star [i]: a slow, offset twinkle.
  static double starAlpha(int i, double t, {bool reduceMotion = false}) {
    if (reduceMotion) return stars[i].bright ? 1 : 0.8;
    final wave = math.sin(t * (0.9 + (i % 4) * 0.23) + i * 1.7);
    final base = stars[i].bright ? 0.75 : 0.55;
    return (base + wave * 0.25).clamp(0.2, 1.0);
  }

  /// Position of firefly [i] (grid pixels, whole pixels for a pixel look).
  static Offset fireflyAt(int i, double t, {bool reduceMotion = false}) {
    final home = fireflyHomes[i];
    if (reduceMotion) return home;
    final dx = math.sin(t * 0.55 + i * 1.3) * 7 + math.sin(t * 1.3 + i) * 2;
    final dy = math.cos(t * 0.45 + i * 2.1) * 5;
    return Offset(
      (home.dx + dx).roundToDouble(),
      (home.dy + dy).roundToDouble(),
    );
  }

  /// Opacity of firefly [i].
  static double fireflyAlpha(int i, double t, {bool reduceMotion = false}) {
    if (reduceMotion) return 0.8;
    return (0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * 1.6 + i * 2.4))).clamp(
      0.0,
      1.0,
    );
  }

  /// Strength (0..1) of the glow around the tree motes and the lantern.
  static double glowPulse(double t, {bool reduceMotion = false}) =>
      reduceMotion ? 0.6 : 0.6 + 0.4 * math.sin(t * 1.2);

  /// Pip's idle breathing: (scaleX, scaleY).
  static (double, double) pipSquash(double t, {bool reduceMotion = false}) {
    if (reduceMotion) return (1, 1);
    final s = math.sin(t * 2.2);
    return (1 - 0.025 * s, 1 + 0.035 * s);
  }

  /// Koi drift in the pond: horizontal offset in grid pixels.
  static double koiDrift(double t, {bool reduceMotion = false}) =>
      reduceMotion ? 0 : (math.sin(t * 0.35) * 5).roundToDouble();

  /// Paints the moving layers (stars, glow, fireflies) at grid scale.
  /// Used by the Flutter fallback; the engine scene has its own renderables
  /// calling the same functions.
  static void paintStars(
    Canvas canvas,
    GrovePalette p,
    double t, {
    bool reduceMotion = false,
  }) {
    if (!p.night) return;
    final paint = Paint()..isAntiAlias = false;
    for (var i = 0; i < stars.length; i++) {
      final star = stars[i];
      final color = star.bright ? p.starBright : p.starDim;
      paint.color = color.withValues(
        alpha: starAlpha(i, t, reduceMotion: reduceMotion),
      );
      canvas.drawRect(Rect.fromLTWH(star.x, star.y, 1, 1), paint);
    }
  }

  /// Soft halos around the tree motes (and the lantern, when placed).
  static void paintGlow(
    Canvas canvas,
    GrovePalette p,
    double t, {
    bool lantern = false,
    bool reduceMotion = false,
  }) {
    final strength = glowPulse(t, reduceMotion: reduceMotion);
    final paint = Paint()..isAntiAlias = false;
    void halo(Offset centre, double radius, double alpha) {
      paint.color = p.glow.withValues(alpha: alpha * strength);
      canvas.drawRect(
        Rect.fromCenter(center: centre, width: radius * 2, height: radius * 2),
        paint,
      );
    }

    for (final m in treeMotes) {
      halo(m + const Offset(1, 1), 3, p.night ? 0.22 : 0.12);
    }
    if (lantern) {
      final c = lanternLight;
      halo(c, 7, p.night ? 0.10 : 0.05);
      halo(c, 5, p.night ? 0.14 : 0.07);
    }
  }

  static void paintFireflies(
    Canvas canvas,
    GrovePalette p,
    double t, {
    bool reduceMotion = false,
  }) {
    final paint = Paint()..isAntiAlias = false;
    for (var i = 0; i < fireflyHomes.length; i++) {
      final pos = fireflyAt(i, t, reduceMotion: reduceMotion);
      final a = fireflyAlpha(i, t, reduceMotion: reduceMotion);
      paint.color = p.firefly.withValues(alpha: a * (p.night ? 1 : 0.7));
      canvas.drawRect(Rect.fromLTWH(pos.dx, pos.dy, 1, 1), paint);
      if (p.night) {
        paint.color = p.firefly.withValues(alpha: a * 0.18);
        canvas.drawRect(Rect.fromLTWH(pos.dx - 1, pos.dy - 1, 3, 3), paint);
      }
    }
  }
}
