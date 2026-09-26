import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:just_game_engine/just_game_engine.dart' as jge;

import '../../../core/game/game_scene.dart';
import '../../../core/game/pip_renderable.dart';
import '../../pip/art/pip_image_cache.dart';
import 'hop_painter.dart';
import 'pip_hop_game.dart';
import 'pip_hop_sim.dart';

/// Pip Hop in the game engine: draws [game]'s state (dusk sky, parallax
/// hills, water ripples, pads, motes, the jump arc), Pip with squash and
/// stretch, and splash particles; pointers go to the game.
///
/// The screen advances the game from one ticker whichever renderer shows,
/// so [update] only moves the renderables.
class PipHopScene extends GameScene {
  PipHopScene({
    required this.game,
    required PipSpriteKey pip,
    this.devicePixelRatio = 1,
  }) : _pipKey = pip;

  final PipHopGame game;
  final double devicePixelRatio;
  PipSpriteKey _pipKey;

  SceneContext? _ctx;
  int _generation = 0;
  HopView _view = HopView(const ui.Size(360, 640));
  final List<jge.Renderable> _renderables = [];
  PixelRenderable? _pip;
  final Set<int> _pointers = {};

  bool get _reduceMotion => _ctx?.reduceMotion ?? false;

  /// Whether the scene is entered and built.
  bool get isBuilt => _pip != null;

  /// Number of renderables the scene added to the engine.
  int get renderableCount => _renderables.length;

  HopView get view => _view;

  @override
  Future<void> enter(SceneContext ctx) async {
    exit();
    _ctx = ctx;
    final generation = ++_generation;
    final image = await ctx.pipImages.image(_pipKey);
    if (generation != _generation) return;

    _view = HopView(ctx.viewport, devicePixelRatio: devicePixelRatio);
    final rendering = ctx.engine.rendering;
    void add(jge.Renderable r) {
      _renderables.add(r);
      rendering.addRenderable(r);
    }

    add(
      jge.CustomRenderable(
        layer: 0,
        onRender: (canvas, _) => _local(canvas, () {
          HopPainter.paintBack(
            canvas,
            _view,
            game,
            reduceMotion: _reduceMotion,
          );
        }),
      ),
    );
    add(_pip = PixelRenderable(image: image, size: _view.pipSize, layer: 1));
    add(
      jge.CustomRenderable(
        layer: 2,
        onRender: (canvas, _) => _local(canvas, () {
          HopPainter.paintFront(
            canvas,
            _view,
            game,
            reduceMotion: _reduceMotion,
            drawSplashDroplets: false,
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
    final rect = _view.pipRect(sim, game.cameraX);
    final (sx, sy) = sim.pipScale;
    pip
      ..size = _view.pipSize
      ..scaleX = sx
      ..scaleY = sy
      ..position = _world(rect.center)
      // Blink while waiting on the checkpoint after a splash.
      ..visible =
          sim.phase != HopPhase.respawning ||
          _reduceMotion ||
          (sim.clock * 8).floor().isEven;
  }

  void _onEvent(HopEvent event) {
    final ctx = _ctx;
    if (ctx == null || event.type != HopEventType.splash || _reduceMotion) {
      return;
    }
    final s = _view.scale;
    final at = _view.toScreen(event.x, 0, game.cameraX);
    final emitter = jge.ParticleEmitter(
      position: _world(at),
      maxParticles: 24,
      emissionRate: 0,
      particleLifetime: 0.7,
      lifetimeVariation: 0.2,
      startSize: 2 * s,
      endSize: 0.6 * s,
      sizeVariation: 0.4 * s,
      startColor: HopPalette.splash,
      endColor: HopPalette.splash.withValues(alpha: 0),
      emissionAngle: -math.pi / 2,
      emissionSpread: math.pi * 0.35,
      speed: 80 * s,
      speedVariation: 25 * s,
      renderer: jge.SquareParticleRenderer(),
      forces: [jge.GravityForce(ui.Offset(0, 260 * s))],
      layer: 3,
    );
    ctx.engine.rendering.addManagedEmitter(
      emitter
        ..burst(18)
        ..isEmitting = false,
    );
  }

  @override
  void update(double dt) => _placePip();

  @override
  void onPointer(ScenePointer pointer) {
    switch (pointer.phase) {
      case ScenePointerPhase.down:
        _pointers.add(pointer.pointer);
        game.press();
      case ScenePointerPhase.up:
      case ScenePointerPhase.cancel:
        _pointers.remove(pointer.pointer);
        if (_pointers.isEmpty) game.release();
      case ScenePointerPhase.move:
        break;
    }
  }

  @override
  void onResize(ui.Size viewport) {
    _view = HopView(viewport, devicePixelRatio: devicePixelRatio);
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
    game.eventListeners.remove(_onEvent);
    final ctx = _ctx;
    if (ctx != null) {
      for (final r in _renderables) {
        ctx.engine.rendering.removeRenderable(r);
      }
    }
    _renderables.clear();
    _pointers.clear();
    _pip = null;
  }
}
