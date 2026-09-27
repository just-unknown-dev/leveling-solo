import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart' show PipExpression;

import '../../../core/game/game_scene.dart';
import '../../../core/game/pip_renderable.dart';
import '../../pip/art/pip_image_cache.dart';
import 'lantern_game.dart';
import 'lantern_painter.dart';
import 'lantern_sim.dart';

String _plainPoints(int points) => '+$points';

/// Lantern Echo in the game engine: draws [game]'s state (the night meadow,
/// the branches and the four lanterns with their glow halos), Pip on the
/// grass with its thinking, happy and cheering faces, and a soft shimmer of
/// particles when a lantern is echoed, a round is completed and in the
/// finale.
///
/// The lanterns' buttons are Flutter widgets over the scene, and the screen
/// advances the game from one ticker whichever renderer shows, so [update]
/// only moves Pip.
class LanternEchoScene extends GameScene {
  LanternEchoScene({
    required this.game,
    required PipSpriteKey pip,
    this.devicePixelRatio = 1,
    this.pointsLabel = _plainPoints,
    double topInset = 0,
    double bottomInset = 0,
  }) : _pipKey = pip,
       _topInset = topInset,
       _bottomInset = bottomInset;

  final LanternEchoGame game;
  final double devicePixelRatio;

  /// Writes the points of a completed round ("+1").
  final String Function(int points) pointsLabel;

  PipSpriteKey _pipKey;
  double _topInset;
  double _bottomInset;

  SceneContext? _ctx;
  int _generation = 0;
  ui.Size _viewport = const ui.Size(360, 640);
  late LanternView _view = LanternView(_viewport);
  final List<jge.Renderable> _renderables = [];
  final Map<PipExpression, ui.Image> _faces = {};
  PixelRenderable? _pip;

  static const List<PipExpression> _expressions = [
    PipExpression.happy,
    PipExpression.cheer,
    PipExpression.thinking,
  ];

  bool get _reduceMotion => _ctx?.reduceMotion ?? false;

  /// Whether the scene is entered and built.
  bool get isBuilt => _pip != null;

  /// Number of renderables the scene added to the engine.
  int get renderableCount => _renderables.length;

  LanternView get view => _view;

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
    _view = LanternView(
      _viewport,
      devicePixelRatio: devicePixelRatio,
      topInset: _topInset,
      bottomInset: _bottomInset,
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
    _view = LanternView(
      _viewport,
      devicePixelRatio: devicePixelRatio,
      topInset: _topInset,
      bottomInset: _bottomInset,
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
          LanternPainter.paintBack(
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
        image: faces[PipExpression.thinking]!,
        size: _view.pipSize,
        layer: 1,
      ),
    );
    add(
      jge.CustomRenderable(
        layer: 2,
        onRender: (canvas, _) => _local(canvas, () {
          LanternPainter.paintFront(
            canvas,
            _view,
            game,
            pointsLabel: pointsLabel,
            reduceMotion: _reduceMotion,
            // Particles shimmer instead.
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
    final reduceMotion = _reduceMotion;
    final (sx, sy) = game.pipScale(reduceMotion: reduceMotion);
    final rect = _view.pipRect(hop: game.pipHop(reduceMotion: reduceMotion));
    final face = _faces[game.expression];
    if (face != null) pip.image = face;
    // Squash around the feet.
    pip
      ..size = _view.pipSize
      ..scaleX = sx
      ..scaleY = sy
      ..position = _world(
        ui.Offset(rect.center.dx, rect.bottom - rect.height * sy / 2),
      );
  }

  void _onEvent(LanternEvent event) {
    final ctx = _ctx;
    final lantern = event.lantern;
    if (ctx == null || _reduceMotion) return;
    switch (event.type) {
      case LanternEventType.echo:
        if (lantern != null) _shimmer(ctx, lantern, count: 4, rise: 30);
      case LanternEventType.roundComplete:
        for (final l in Lantern.values) {
          _shimmer(ctx, l, count: 8, rise: 45);
        }
      case LanternEventType.finaleLight:
        if (lantern != null) _shimmer(ctx, lantern, count: 10, rise: 50);
      case LanternEventType.watch:
      case LanternEventType.show:
      case LanternEventType.yourTurn:
      case LanternEventType.wait:
      case LanternEventType.mistake:
      case LanternEventType.finale:
      case LanternEventType.finish:
        break;
    }
  }

  /// Soft motes of [lantern]'s light drifting up from it.
  void _shimmer(
    SceneContext ctx,
    Lantern lantern, {
    required int count,
    required double rise,
  }) {
    final u = _view.unit;
    final light = LanternPalette.light(lantern);
    final emitter = jge.ParticleEmitter(
      position: _world(_view.lanternCentre(lantern)),
      maxParticles: count + 2,
      emissionRate: 0,
      particleLifetime: 0.6,
      lifetimeVariation: 0.15,
      startSize: 1.5 * u,
      endSize: 0.5 * u,
      sizeVariation: 0.3 * u,
      startColor: light,
      endColor: light.withValues(alpha: 0),
      emissionAngle: -math.pi / 2,
      emissionSpread: math.pi * 0.9,
      speed: rise * u,
      speedVariation: rise * 0.3 * u,
      renderer: jge.SquareParticleRenderer(),
      layer: 3,
    );
    ctx.engine.rendering.addManagedEmitter(
      emitter
        ..burst(count)
        ..isEmitting = false,
    );
  }

  @override
  void update(double dt) => _placePip();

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
