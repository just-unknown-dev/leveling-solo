import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart' show PipExpression;

import '../../../core/game/game_scene.dart';
import '../../../core/game/pip_renderable.dart';
import '../../pip/art/pip_image_cache.dart';
import 'firefly_game.dart';
import 'firefly_painter.dart';
import 'firefly_sim.dart';

String _plainPoints(int points) => '+$points';

/// Firefly Catch in the game engine: draws [game]'s state (night sky,
/// canopy, meadow, everything falling, the jar and the finale), Pip with
/// its happy, cheering and sleepy faces, and catch sparkles as particles;
/// pointers go to the game.
///
/// The screen advances the game from one ticker whichever renderer shows,
/// so [update] only moves the renderables.
class FireflyScene extends GameScene {
  FireflyScene({
    required this.game,
    required PipSpriteKey pip,
    this.devicePixelRatio = 1,
    this.pointsLabel = _plainPoints,
    double topInset = 0,
  }) : _pipKey = pip,
       _topInset = topInset;

  final FireflyGame game;
  final double devicePixelRatio;

  /// Writes a catch's points ("+1").
  final String Function(int points) pointsLabel;

  PipSpriteKey _pipKey;
  double _topInset;

  SceneContext? _ctx;
  int _generation = 0;
  ui.Size _viewport = const ui.Size(360, 640);
  late FireflyView _view = FireflyView(_viewport, config: game.config);
  final List<jge.Renderable> _renderables = [];
  final Map<PipExpression, ui.Image> _faces = {};
  PixelRenderable? _pip;

  static const List<PipExpression> _expressions = [
    PipExpression.happy,
    PipExpression.cheer,
    PipExpression.sleepy,
  ];

  bool get _reduceMotion => _ctx?.reduceMotion ?? false;

  /// Whether the scene is entered and built.
  bool get isBuilt => _pip != null;

  /// Number of renderables the scene added to the engine.
  int get renderableCount => _renderables.length;

  FireflyView get view => _view;

  /// The face Pip shows right now.
  PipExpression? get face {
    final pip = _pip;
    if (pip == null) return null;
    for (final entry in _faces.entries) {
      if (identical(entry.value, pip.image)) return entry.key;
    }
    return null;
  }

  /// Space the system UI takes at the top (the canopy starts below it).
  double get topInset => _topInset;

  set topInset(double value) {
    if (value == _topInset) return;
    _topInset = value;
    _rebuildView();
  }

  void _rebuildView() {
    _view = FireflyView(
      _viewport,
      devicePixelRatio: devicePixelRatio,
      topInset: _topInset,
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

  /// Pip's three faces. One at a time: the cache answers with synchronous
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
    _view = FireflyView(
      _viewport,
      devicePixelRatio: devicePixelRatio,
      topInset: _topInset,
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
          FireflyPainter.paintBack(
            canvas,
            _view,
            game,
            reduceMotion: _reduceMotion,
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
          FireflyPainter.paintFront(
            canvas,
            _view,
            game,
            pointsLabel: pointsLabel,
            reduceMotion: _reduceMotion,
            drawSparkles: false,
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
    final rect = _view.pipRect(game.sim.pipX);
    final face = _faces[game.expression];
    if (face != null) pip.image = face;
    pip
      ..size = _view.pipSize
      ..position = _world(rect.center);
  }

  void _onEvent(FireflyEvent event) {
    final ctx = _ctx;
    if (ctx == null || event.type != FireflyEventType.caught || _reduceMotion) {
      return;
    }
    final p = _view.pixel;
    final golden = event.kind == FireflyKind.golden;
    final color = golden ? FireflyPalette.gold : FireflyPalette.glow;
    final at = _view.toScreen(event.x, event.y);
    final emitter = jge.ParticleEmitter(
      position: _world(at),
      maxParticles: 16,
      emissionRate: 0,
      particleLifetime: 0.4,
      lifetimeVariation: 0.1,
      startSize: 1.5 * p,
      endSize: 0.5 * p,
      sizeVariation: 0.3 * p,
      startColor: color,
      endColor: color.withValues(alpha: 0),
      emissionSpread: math.pi * 2,
      speed: (golden ? 60 : 44) * p,
      speedVariation: 12 * p,
      renderer: jge.SquareParticleRenderer(),
      layer: 3,
    );
    ctx.engine.rendering.addManagedEmitter(
      emitter
        ..burst(golden ? 12 : 8)
        ..isEmitting = false,
    );
  }

  @override
  void update(double dt) => _placePip();

  @override
  void onPointer(ScenePointer pointer) {
    final local = pointer.local;
    switch (pointer.phase) {
      case ScenePointerPhase.down:
        game.pointerDown(
          pointer.pointer,
          _view.worldX(local.dx),
          rightHalf: local.dx >= _view.size.width / 2,
        );
      case ScenePointerPhase.move:
        game.pointerMove(pointer.pointer, _view.worldX(local.dx));
      case ScenePointerPhase.up:
        game.pointerUp(pointer.pointer);
      case ScenePointerPhase.cancel:
        game.pointerCancel(pointer.pointer);
    }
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
