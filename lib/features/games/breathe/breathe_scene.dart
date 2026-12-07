import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:just_game_engine/just_game_engine.dart' as jge;

import '../../../core/game/game_scene.dart';
import '../../../core/game/pip_renderable.dart';
import '../../../core/game/scene_stage.dart';
import '../../grove/art/pixel_art.dart';
import '../../pip/art/pip_image_cache.dart';
import 'breathe_session.dart';
import 'breathe_sim.dart';

/// How Pip and the motes move with the breath; shared by the engine scene
/// and the Flutter fallback.
abstract final class BreatheMotion {
  /// Pip's scale for a breath [fullness] (0..1).
  static double pipScale(double fullness, {bool reduceMotion = false}) =>
      1 + (reduceMotion ? 0.08 : 0.18) * fullness;

  /// Pip's base size in a ring of [side] logical pixels: a little under
  /// half the ring, whole device pixels per sprite pixel.
  static double pipSize(double side, double devicePixelRatio) =>
      16 * crispScale(side * 0.44 / 16, devicePixelRatio);

  static const int moteCount = 10;

  /// Mote [i] at scene time [t], relative to the ring centre in units of the
  /// ring radius: (x, y, alpha before fading).
  static (double, double, double) mote(int i, double t) {
    final speed = 0.09 + (i % 3) * 0.025;
    final phase = (t * speed + i * 0.137) % 1.0;
    final x = math.sin(i * 2.3) * 0.62 + math.sin(t * 0.6 + i) * 0.05;
    final y = 0.7 - phase * 1.4;
    final alpha = math.sin(phase * math.pi);
    return (x, y, alpha);
  }

  /// Paints the rising motes around [centre] in a ring of [radius].
  static void paintMotes(
    ui.Canvas canvas,
    ui.Offset centre,
    double radius,
    double t,
    double strength,
    ui.Color color,
    ui.Color accent,
  ) {
    if (strength <= 0.01) return;
    final paint = ui.Paint()..isAntiAlias = false;
    for (var i = 0; i < moteCount; i++) {
      final (x, y, a) = mote(i, t);
      final size = (i.isEven ? 4.0 : 3.0);
      paint.color = (i % 4 == 3 ? accent : color).withValues(
        alpha: (0.45 * a * strength).clamp(0.0, 1.0),
      );
      canvas.drawRect(
        ui.Rect.fromCenter(
          center: centre + ui.Offset(x * radius, y * radius),
          width: size,
          height: size,
        ),
        paint,
      );
    }
  }
}

/// Breathe in the game engine: Pip in the middle of the ring growing and
/// shrinking with the breath, and soft motes rising while breathing in.
/// Transparent, so the Flutter ring and page show around it.
class BreatheScene extends GameScene {
  BreatheScene({
    required this.session,
    required PipSpriteKey pip,
    required this.moteColor,
    required this.accentColor,
    this.devicePixelRatio = 1,
  }) : _pipKey = pip;

  final BreatheSession session;
  final ui.Color moteColor;
  final ui.Color accentColor;
  final double devicePixelRatio;
  PipSpriteKey _pipKey;

  SceneContext? _ctx;
  int _generation = 0;
  ui.Size _viewport = ui.Size.zero;
  double _time = 0;
  double _moteStrength = 0;
  final List<jge.Renderable> _renderables = [];
  PixelRenderable? _pip;

  @override
  bool get transparent => true;

  /// A level-up must not interrupt a breathing session.
  @override
  bool get defersCelebrations => true;

  bool get isBuilt => _pip != null;

  int get renderableCount => _renderables.length;

  bool get _reduceMotion => _ctx?.reduceMotion ?? false;

  @override
  Future<void> enter(SceneContext ctx) async {
    exit();
    _ctx = ctx;
    final generation = ++_generation;
    final image = await ctx.pipImages.image(_pipKey);
    if (generation != _generation) return;
    _viewport = ctx.viewport;
    final stage = ctx.engine.stage;
    void add(jge.Renderable r) {
      _renderables.add(r);
      stage.add(r);
    }

    add(
      jge.CustomRenderable(
        layer: 0,
        onRender: (canvas, _) {
          if (_reduceMotion) return;
          final radius = math.min(_viewport.width, _viewport.height) / 2;
          BreatheMotion.paintMotes(
            canvas,
            ui.Offset.zero,
            radius,
            _time,
            _moteStrength,
            moteColor,
            accentColor,
          );
        },
      ),
    );
    add(_pip = PixelRenderable(image: image, size: 1, layer: 1));
    _placePip();
  }

  void _placePip() {
    final pip = _pip;
    if (pip == null) return;
    final side = math.min(_viewport.width, _viewport.height);
    final scale = BreatheMotion.pipScale(
      session.sim.fullness,
      reduceMotion: _reduceMotion,
    );
    pip
      ..size = BreatheMotion.pipSize(side, devicePixelRatio)
      ..scaleX = scale
      ..scaleY = scale
      ..position = jge.Vector3.zero();
  }

  @override
  void update(double dt) {
    _time += dt;
    final target = session.sim.phase == BreathPhase.inhale ? 1.0 : 0.0;
    _moteStrength += (target - _moteStrength) * math.min(1, dt * 1.5);
    _placePip();
  }

  @override
  void onResize(ui.Size viewport) {
    _viewport = viewport;
    _placePip();
  }

  /// Redraws Pip for [key].
  Future<void> setPip(PipSpriteKey key) async {
    if (key == _pipKey) return;
    _pipKey = key;
    final ctx = _ctx;
    final pip = _pip;
    if (ctx == null || pip == null) return;
    final generation = _generation;
    final image = await ctx.pipImages.image(key);
    if (generation == _generation) pip.image = image;
  }

  @override
  void exit() {
    _generation++;
    final ctx = _ctx;
    if (ctx != null) {
      for (final r in _renderables) {
        ctx.engine.stage.remove(r);
      }
    }
    _renderables.clear();
    _pip = null;
  }
}
