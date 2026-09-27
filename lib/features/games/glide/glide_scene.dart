import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart' show PipExpression;

import '../../../core/game/game_scene.dart';
import '../../../core/game/pip_renderable.dart';
import '../../pip/art/pip_image_cache.dart';
import 'glide_game.dart';
import 'glide_painter.dart';
import 'glide_sim.dart';

String _plainPoints(int points) => '+$points';

/// Leaf Glide in the game engine: draws [game]'s state (the dusk sky, the
/// branches, dew and the leaf), Pip riding the leaf with its happy,
/// cheering, thinking and sleepy faces, wind streaks and dew sparkles as
/// particles, and a tiny camera shake on a hit; pointers go to the game.
///
/// The screen advances the game from one ticker whichever renderer shows,
/// so [update] only moves the renderables.
class LeafGlideScene extends GameScene {
  LeafGlideScene({
    required this.game,
    required PipSpriteKey pip,
    this.devicePixelRatio = 1,
    this.pointsLabel = _plainPoints,
    double topInset = 0,
    double bottomInset = 0,
  }) : _pipKey = pip,
       _topInset = topInset,
       _bottomInset = bottomInset;

  final LeafGlideGame game;
  final double devicePixelRatio;

  /// Writes the points of a gap or a dew drop ("+1").
  final String Function(int points) pointsLabel;

  PipSpriteKey _pipKey;
  double _topInset;
  double _bottomInset;

  SceneContext? _ctx;
  int _generation = 0;
  ui.Size _viewport = const ui.Size(360, 640);
  late GlideView _view = GlideView(_viewport, config: game.config);
  final List<jge.Renderable> _renderables = [];
  final Map<PipExpression, ui.Image> _faces = {};
  PixelRenderable? _pip;

  static const List<PipExpression> _expressions = [
    PipExpression.happy,
    PipExpression.cheer,
    PipExpression.thinking,
    PipExpression.sleepy,
  ];

  bool get _reduceMotion => _ctx?.reduceMotion ?? false;

  /// Whether the scene is entered and built.
  bool get isBuilt => _pip != null;

  /// Number of renderables the scene added to the engine.
  int get renderableCount => _renderables.length;

  GlideView get view => _view;

  /// Pip's renderable (null until entered).
  PixelRenderable? get pip => _pip;

  /// The face Pip shows right now.
  PipExpression? get face {
    final pip = _pip;
    if (pip == null) return null;
    for (final entry in _faces.entries) {
      if (identical(entry.value, pip.image)) return entry.key;
    }
    return null;
  }

  /// Space the system UI takes at the top and bottom.
  void setInsets({required double top, required double bottom}) {
    if (top == _topInset && bottom == _bottomInset) return;
    _topInset = top;
    _bottomInset = bottom;
    _rebuildView();
  }

  void _rebuildView() {
    _view = GlideView(
      _viewport,
      devicePixelRatio: devicePixelRatio,
      topInset: _topInset,
      bottomInset: _bottomInset,
      config: game.config,
    );
    _placePip();
  }

  PipSpriteKey _keyFor(PipExpression expression) => PipSpriteKey(
    level: _pipKey.level,
    expression: expression,
    sashArea: _pipKey.sashArea,
    accessories: _pipKey.accessories,
    night: _pipKey.night,
  );

  /// Pip's faces. One at a time: the cache answers with synchronous
  /// futures, which `Future.wait` does not expect.
  Future<Map<PipExpression, ui.Image>> _loadFaces(PipImageCache cache) async {
    return {for (final e in _expressions) e: await cache.image(_keyFor(e))};
  }

  @override
  Future<void> enter(SceneContext ctx) async {
    exit();
    _ctx = ctx;
    final generation = ++_generation;
    final faces = await _loadFaces(ctx.pipImages);
    if (generation != _generation) return;

    _faces
      ..clear()
      ..addAll(faces);
    _viewport = ctx.viewport;
    _view = GlideView(
      _viewport,
      devicePixelRatio: devicePixelRatio,
      topInset: _topInset,
      bottomInset: _bottomInset,
      config: game.config,
    );
    final rendering = ctx.engine.rendering;
    void add(jge.Renderable r) {
      _renderables.add(r);
      rendering.addRenderable(r);
    }

    add(
      jge.CustomRenderable(
        layer: 0,
        onRender: (canvas, _) => _local(canvas, () {
          GlidePainter.paintBack(
            canvas,
            _view,
            game,
            reduceMotion: _reduceMotion,
            drawStreaks: false,
          );
        }),
      ),
    );
    add(
      _pip = PixelRenderable(
        image: faces[PipExpression.happy]!,
        size: _view.pipSize,
        layer: 1,
      ),
    );
    add(
      jge.CustomRenderable(
        layer: 2,
        onRender: (canvas, _) => _local(canvas, () {
          GlidePainter.paintFront(
            canvas,
            _view,
            game,
            pointsLabel: pointsLabel,
            reduceMotion: _reduceMotion,
            // Particles sparkle instead, unless the user asked for less
            // motion.
            drawSparkles: _reduceMotion,
          );
        }),
      ),
    );
    game.eventListeners.add(_onEvent);
    _placePip();
  }

  /// Runs [draw] with the canvas origin at the viewport's top-left.
  void _local(ui.Canvas canvas, void Function() draw) {
    final size = _view.size;
    canvas
      ..save()
      ..translate(-size.width / 2, -size.height / 2);
    draw();
    canvas.restore();
  }

  jge.Vector3 _world(ui.Offset local) => jge.Vector3(
    local.dx - _view.size.width / 2,
    local.dy - _view.size.height / 2,
    0,
  );

  void _placePip() {
    final pip = _pip;
    if (pip == null) return;
    final sim = game.sim;
    final (sx, sy) = game.pipScale;
    final rect = _view.pipRect(sim);
    final pivot = _view.leafCentre(sim);
    // Squash around the feet, then tilt with the leaf around its centre.
    final squashed = ui.Offset(
      rect.center.dx,
      rect.bottom - rect.height * sy / 2,
    );
    final tilt = sim.tilt;
    final face = _faces[game.expression];
    if (face != null) pip.image = face;
    pip
      ..size = _view.pipSize
      ..scaleX = sx
      ..scaleY = sy
      ..rotation = tilt
      ..position = _world(GlideView.tilted(squashed, pivot, tilt));
    // Blinks while collisions are off after a hit (dims with less motion).
    if (game.blinking) {
      pip
        ..visible = _reduceMotion || (sim.clock * 8).floor().isEven
        ..opacity = _reduceMotion ? 0.6 : 1;
    } else {
      pip
        ..visible = true
        ..opacity = 1;
    }
  }

  void _onEvent(GlideEvent event) {
    final ctx = _ctx;
    if (ctx == null) return;
    switch (event.type) {
      case GlideEventType.gust:
        if (!_reduceMotion) _streaks(ctx);
      case GlideEventType.dew:
        if (!_reduceMotion) _sparkle(ctx, event);
      case GlideEventType.hit:
        if (!_reduceMotion) ctx.engine.rendering.camera.shake(6, 0.28);
      case GlideEventType.start:
      case GlideEventType.gap:
      case GlideEventType.timeUp:
      case GlideEventType.finish:
        break;
    }
  }

  /// A few wind streaks blowing back from behind the leaf.
  void _streaks(SceneContext ctx) {
    final u = _view.unit;
    final behind = _view.leafCentre(game.sim) - ui.Offset(22 * u, 3 * u);
    final emitter = jge.ParticleEmitter(
      position: _world(behind),
      maxParticles: 4,
      emissionRate: 0,
      particleLifetime: 0.4,
      lifetimeVariation: 0.1,
      startSize: 16 * u,
      endSize: 6 * u,
      sizeVariation: 3 * u,
      startColor: GlidePalette.wind.withValues(alpha: 0.35),
      endColor: GlidePalette.wind.withValues(alpha: 0),
      emissionAngle: math.pi,
      emissionSpread: 0.5,
      speed: 70 * u,
      speedVariation: 15 * u,
      renderer: _StreakRenderer(thickness: u),
      layer: 3,
    );
    ctx.engine.rendering.addManagedEmitter(
      emitter
        ..burst(3)
        ..isEmitting = false,
    );
  }

  void _sparkle(SceneContext ctx, GlideEvent event) {
    final u = _view.unit;
    final at = _view.toScreen(event.x, event.y, game.sim.distance);
    final emitter = jge.ParticleEmitter(
      position: _world(at),
      maxParticles: 10,
      emissionRate: 0,
      particleLifetime: 0.4,
      lifetimeVariation: 0.1,
      startSize: 1.5 * u,
      endSize: 0.5 * u,
      sizeVariation: 0.3 * u,
      startColor: GlidePalette.dew,
      endColor: GlidePalette.dew.withValues(alpha: 0),
      emissionSpread: math.pi * 2,
      speed: 40 * u,
      speedVariation: 10 * u,
      renderer: jge.SquareParticleRenderer(),
      layer: 3,
    );
    ctx.engine.rendering.addManagedEmitter(
      emitter
        ..burst(8)
        ..isEmitting = false,
    );
  }

  @override
  void update(double dt) => _placePip();

  @override
  void onPointer(ScenePointer pointer) {
    if (pointer.phase == ScenePointerPhase.down) game.tap();
  }

  @override
  void onResize(ui.Size viewport) {
    _viewport = viewport;
    _rebuildView();
  }

  /// Redraws Pip for [key] (its expression is ignored: the game picks it).
  Future<void> setPip(PipSpriteKey key) async {
    if (key == _pipKey) return;
    _pipKey = key;
    final ctx = _ctx;
    if (ctx == null || _pip == null) return;
    final generation = _generation;
    final faces = await _loadFaces(ctx.pipImages);
    if (generation != _generation) return;
    _faces
      ..clear()
      ..addAll(faces);
    _placePip();
  }

  @override
  void exit() {
    _generation++;
    game.eventListeners.remove(_onEvent);
    final ctx = _ctx;
    if (ctx != null) {
      for (final r in _renderables) {
        ctx.engine.rendering.removeRenderable(r);
      }
    }
    _renderables.clear();
    _pip = null;
  }
}

/// Draws a particle as a thin horizontal streak, as long as its size.
class _StreakRenderer extends jge.ParticleRenderer {
  _StreakRenderer({required this.thickness});

  final double thickness;
  final ui.Paint _paint = ui.Paint()..isAntiAlias = false;

  @override
  void render(ui.Canvas canvas, jge.Particle particle) {
    _paint.color = particle.currentColor;
    canvas.drawRect(
      ui.Rect.fromCenter(
        center: particle.position,
        width: particle.currentSize,
        height: thickness,
      ),
      _paint,
    );
  }
}
