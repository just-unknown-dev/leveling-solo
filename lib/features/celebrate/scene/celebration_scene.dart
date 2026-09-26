import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/game/game_scene.dart';
import '../../../core/game/pip_renderable.dart';
import '../../pip/art/pip_image_cache.dart';

/// Which celebration a [CelebrationScene] plays.
enum CelebrationKind {
  /// 3.2 s: glow → spin and flash → evolve → rank card with confetti.
  rankUp,

  /// 1.4 s: sparkle burst → the new mark pops in → settle.
  levelUp,
}

/// Where a celebration is in its storyboard.
enum CelebrationBeat {
  /// Not started (Pip's images are loading, or no engine).
  waiting,

  /// Rank up: the screen dims and Pip gathers light. Level up: sparkles.
  gather,

  /// Rank up: spin and flash. Level up: the new mark pops in.
  transform,

  /// Rank up: the new form with magic particles. Level up: settling.
  reveal,

  /// Rank up only: time for the rank card; confetti falls.
  card,

  /// Over (the last particles may still be fading).
  done,
}

/// Builds the sprite key for Pip at a level with an expression (the host
/// adds the user's sash colour, accessories and Night/Day palette).
typedef PipKeyBuilder =
    PipSpriteKey Function(int level, PipExpression expression);

/// Colours of a celebration, taken from the theme.
@immutable
class CelebrationColors {
  const CelebrationColors({
    required this.from,
    required this.to,
    required this.reward,
    required this.mana,
    required this.light,
    required this.rays,
  });

  /// Colours for a moment from rank [from] to rank [to] in theme [tokens].
  factory CelebrationColors.of(
    AppTokens tokens, {
    required PlayerRank from,
    required PlayerRank to,
  }) => CelebrationColors(
    from: tokens.gem(from).stroke,
    to: tokens.gem(to).stroke,
    reward: tokens.reward,
    mana: tokens.mana,
    light: tokens.isNight ? tokens.text : tokens.surface,
    rays: tokens.isNight ? tokens.text : tokens.reward,
  );

  /// Accent of the rank before (the glow while Pip gathers light).
  final ui.Color from;

  /// Accent of the rank reached (glow, particles and confetti after).
  final ui.Color to;

  /// XP gold.
  final ui.Color reward;
  final ui.Color mana;

  /// The flash.
  final ui.Color light;

  /// The light rays around Pip.
  final ui.Color rays;
}

/// The engine half of a level-up or rank-up celebration: Pip drawn from
/// pixel images, a soft glow, light rays, tweens, particles and (unless the
/// user reduces motion) a camera shake and flash.
///
/// Transparent: it is drawn over Flutter UI (a scrim or a bottom sheet),
/// which also shows the text. [beat] tells that UI where the storyboard is,
/// e.g. when to bring in the rank card. World units are logical pixels.
class CelebrationScene extends GameScene {
  /// The rank-up cutscene, Pip [pipSize] pixels wide at [anchor] (surface
  /// pixels; null: centred, a little above the middle).
  CelebrationScene.rankUp({
    required this.fromLevel,
    required this.toLevel,
    this.anchor,
    this.pipSize = 128,
    PipKeyBuilder? pipKey,
    CelebrationColors? colors,
  }) : kind = CelebrationKind.rankUp,
       _pipKey = pipKey ?? _defaultKey,
       colors = colors ?? _nightColors(fromLevel, toLevel);

  /// The level-up sparkle, Pip [pipSize] pixels wide at [anchor] (surface
  /// pixels; null: centred).
  CelebrationScene.levelUp({
    required this.fromLevel,
    required this.toLevel,
    this.anchor,
    this.pipSize = 96,
    PipKeyBuilder? pipKey,
    CelebrationColors? colors,
  }) : kind = CelebrationKind.levelUp,
       _pipKey = pipKey ?? _defaultKey,
       colors = colors ?? _nightColors(fromLevel, toLevel);

  static PipSpriteKey _defaultKey(int level, PipExpression expression) =>
      PipSpriteKey(level: level, expression: expression);

  static CelebrationColors _nightColors(int from, int to) =>
      CelebrationColors.of(
        AppTokens.night,
        from: PlayerRank.forLevel(from),
        to: PlayerRank.forLevel(to),
      );

  final CelebrationKind kind;
  final int fromLevel;
  final int toLevel;
  final ui.Offset? anchor;
  final double pipSize;
  final CelebrationColors colors;
  final PipKeyBuilder _pipKey;

  /// Where the storyboard is.
  final Signal<CelebrationBeat> beat = Signal<CelebrationBeat>(
    CelebrationBeat.waiting,
  );

  /// Length of the storyboard in seconds.
  double get duration => kind == CelebrationKind.rankUp ? 3.2 : 1.4;

  /// Seconds since the storyboard started.
  double get time => _time;

  bool get isComplete => beat.value == CelebrationBeat.done;

  /// Pip as drawn now (null before the images loaded).
  @visibleForTesting
  PixelRenderable? get pip => _pip;

  @override
  bool get transparent => true;

  @override
  bool get defersCelebrations => false;

  SceneContext? _ctx;
  int _generation = 0;
  double _time = 0;
  int _nextCue = 0;
  List<(double, void Function())> _cues = const [];

  final Map<PipExpression, ui.Image> _fromImages = {};
  final Map<PipExpression, ui.Image> _toImages = {};
  final List<jge.Renderable> _renderables = [];
  final List<jge.ParticleEmitter> _emitters = [];
  final List<jge.Animation> _animations = [];
  final List<jge.CameraEffect> _effects = [];
  PixelRenderable? _pip;
  _Glow? _glow;
  _Rays? _rays;

  bool get _reduceMotion => _ctx?.reduceMotion ?? false;

  @override
  Future<void> enter(SceneContext ctx) async {
    exit();
    _ctx = ctx;
    final generation = ++_generation;
    _time = 0;
    _nextCue = 0;
    beat.value = CelebrationBeat.waiting;

    final fromExpressions = kind == CelebrationKind.rankUp
        ? const [PipExpression.neutral, PipExpression.happy]
        : const [PipExpression.happy];
    final toExpression = kind == CelebrationKind.rankUp
        ? PipExpression.cheer
        : PipExpression.happy;
    try {
      for (final expression in fromExpressions) {
        _fromImages[expression] = await ctx.pipImages.image(
          _pipKey(fromLevel, expression),
        );
      }
      _toImages[toExpression] = await ctx.pipImages.image(
        _pipKey(toLevel, toExpression),
      );
    } catch (error) {
      // Celebrate without Pip rather than not at all.
      debugPrint('CelebrationScene: no Pip images: $error');
    }
    if (generation != _generation) return;

    final glow = _Glow(color: colors.from, layer: 1);
    final rays = _Rays(color: colors.rays, layer: 2);
    _add(_glow = glow);
    _add(_rays = rays);
    final image = _fromImages[fromExpressions.first];
    if (image != null) {
      _add(_pip = PixelRenderable(image: image, size: pipSize, layer: 3));
    }
    _place(ctx.viewport);
    _cues = kind == CelebrationKind.rankUp ? _rankUpCues() : _levelUpCues();
    _runCues();
  }

  @override
  void onResize(ui.Size viewport) => _place(viewport);

  @override
  void update(double dt) {
    if (_ctx == null || beat.value == CelebrationBeat.waiting) return;
    _time += dt;
    _runCues();
    _rays?.rotation += dt * 0.35;
  }

  /// Jumps to the end: Pip and the glow go, the cutscene is done.
  void skip() {
    if (_ctx == null) return;
    _time = duration;
    _nextCue = _cues.length;
    for (final animation in _animations) {
      _ctx?.engine.animation.removeAnimation(animation);
    }
    _animations.clear();
    if (kind == CelebrationKind.rankUp) {
      _pip?.visible = false;
      _glow?.alpha = 0;
      _rays?.alpha = 0;
    } else {
      _showTo();
      _pip
        ?..scaleX = 1
        ..scaleY = 1
        ..scale.setValues(1, 1, 1);
    }
    beat.value = CelebrationBeat.done;
  }

  @override
  void exit() {
    _generation++;
    final ctx = _ctx;
    if (ctx != null && ctx.engine.isInitialized) {
      final engine = ctx.engine;
      for (final emitter in _emitters) {
        engine.rendering.removeManagedEmitter(emitter);
      }
      for (final renderable in _renderables) {
        engine.rendering.removeRenderable(renderable);
      }
      for (final animation in _animations) {
        engine.animation.removeAnimation(animation);
      }
      for (final effect in _effects) {
        engine.rendering.camera.effectManager.removeEffect(effect);
      }
    }
    _emitters.clear();
    _renderables.clear();
    _animations.clear();
    _effects.clear();
    _fromImages.clear();
    _toImages.clear();
    _pip = null;
    _glow = null;
    _rays = null;
    _cues = const [];
    _ctx = null;
  }

  // --- Storyboards --------------------------------------------------------

  List<(double, void Function())> _rankUpCues() => [
    (0, _rankGather),
    (0.8, _rankSpin),
    (1.55, _rankEvolve),
    (1.6, () => beat.value = CelebrationBeat.reveal),
    (2.4, _rankCard),
    (3.2, () => beat.value = CelebrationBeat.done),
  ];

  List<(double, void Function())> _levelUpCues() => [
    (0, _levelBurst),
    (0.5, _levelPop),
    (1.0, () => beat.value = CelebrationBeat.reveal),
    (1.4, () => beat.value = CelebrationBeat.done),
  ];

  void _runCues() {
    while (_nextCue < _cues.length && _cues[_nextCue].$1 <= _time + 1e-9) {
      _cues[_nextCue++].$2();
    }
  }

  /// 0.0 s: the screen dims (Flutter scrim), Pip gathers light.
  void _rankGather() {
    beat.value = CelebrationBeat.gather;
    final glow = _glow!;
    _tween(0, 0.32, 0.8, (v) => glow.alpha = v, jge.Easings.easeOutSine);
    _tween(pipSize * 0.4, pipSize * 0.7, 0.8, (v) => glow.radius = v);
    final pip = _pip;
    if (pip != null) {
      _animate(
        jge.ScaleTween(
          start: 1,
          end: 1.04,
          target: pip,
          duration: 0.8,
          easing: jge.Easings.easeInOutSine,
        ),
      );
    }
    _emit(
      jge.ParticleEmitter(
        position: _centre,
        maxParticles: 24,
        emissionRate: _reduceMotion ? 12 : 28,
        duration: 0.7,
        particleLifetime: 0.9,
        startSize: 4,
        endSize: 1,
        sizeVariation: 1,
        startColor: colors.from,
        endColor: colors.from.withValues(alpha: 0),
        speed: pipSize * 0.5,
        speedVariation: pipSize * 0.2,
        renderer: jge.SquareParticleRenderer(),
        forces: [
          jge.AttractorForce(
            center: _centre.toOffset(),
            strength: pipSize,
            radius: pipSize * 1.4,
          ),
          const jge.DragForce(coefficient: 0.08),
        ],
        layer: 4,
      ),
    );
  }

  /// 0.8 s: Pip spins and grows, light rays open.
  void _rankSpin() {
    beat.value = CelebrationBeat.transform;
    final pip = _pip;
    if (pip != null) {
      pip.image = _fromImages[PipExpression.happy] ?? pip.image;
      if (!_reduceMotion) {
        _animate(
          jge.RotationTween(
            start: 0,
            end: math.pi * 2,
            target: pip,
            duration: 0.75,
            easing: jge.Easings.easeInCubic,
          ),
        );
      }
      _animate(
        jge.ScaleTween(
          start: 1.04,
          end: 1.12,
          target: pip,
          duration: 0.75,
          easing: jge.Easings.easeInQuad,
        ),
      );
    }
    final rays = _rays!;
    _tween(0, 0.35, 0.3, (v) => rays.alpha = v);
    final glow = _glow!;
    _tween(0, 1, 0.75, (v) {
      glow.color = ui.Color.lerp(colors.from, colors.rays, v * 0.5)!;
    });
  }

  /// 1.55 s: flash, Pip takes its new form, magic particles.
  void _rankEvolve() {
    final ctx = _ctx!;
    if (!_reduceMotion) {
      final flash = _SoftFlash(colors.light);
      _effects.add(flash);
      ctx.engine.rendering.camera
        ..effectManager.addEffect(flash)
        ..shake(3, 0.35);
    }
    ctx.haptics.light();
    _showTo();
    final pip = _pip;
    if (pip != null) {
      pip
        ..rotation = 0
        ..scale.setValues(1.06, 1.06, 1.06);
      _squash(pip, amount: 0.16, duration: 0.7);
    }
    final glow = _glow!;
    glow.color = colors.to;
    _tween(0.45, 0.3, 0.6, (v) => glow.alpha = v);
    final rays = _rays!;
    _tween(0.35, 0, 0.5, (v) => rays.alpha = v);
    final count = _reduceMotion ? 8 : 18;
    for (final color in [colors.to, colors.reward]) {
      _emit(
        _pixelBurst(
          color: color,
          count: count,
          speed: pipSize * 0.9,
          lifetime: 1.1,
          size: 5,
          gravity: -pipSize * 0.15,
        ),
      );
    }
  }

  /// 2.4 s: Pip hands over to the rank card; confetti.
  void _rankCard() {
    beat.value = CelebrationBeat.card;
    final pip = _pip;
    if (pip != null) {
      _animate(
        jge.OpacityTween(
          start: 1,
          end: 0,
          target: pip,
          duration: 0.4,
          easing: jge.Easings.easeInQuad,
        ),
      );
    }
    final glow = _glow!;
    _tween(glow.alpha, 0, 0.5, (v) => glow.alpha = v);
    final count = _reduceMotion ? 6 : 16;
    for (final color in [colors.to, colors.reward, colors.mana]) {
      _emit(
        _pixelBurst(
          color: color,
          count: count,
          speed: pipSize * 2,
          lifetime: 2.2,
          size: 5,
          gravity: pipSize * 1.3,
          angle: -math.pi / 2,
          spread: math.pi * 0.9,
          spin: true,
        ),
      );
    }
  }

  /// 0.0 s: a sparkle burst around Pip, which crouches a little.
  void _levelBurst() {
    beat.value = CelebrationBeat.gather;
    final count = _reduceMotion ? 5 : 10;
    for (final color in [colors.mana, colors.reward]) {
      _emit(
        _pixelBurst(
          color: color,
          count: count,
          speed: pipSize * 1.3,
          lifetime: 0.9,
          size: 9,
          gravity: 0,
          renderer: jge.StarParticleRenderer(),
          spin: true,
        ),
      );
    }
    final pip = _pip;
    if (pip == null || _reduceMotion) return;
    _tween(0, 1, 0.45, (v) {
      pip
        ..scaleX = 1 + 0.06 * v
        ..scaleY = 1 - 0.08 * v;
    }, jge.Easings.easeOutQuad);
  }

  /// 0.5 s: the new mark pops in and Pip settles.
  void _levelPop() {
    beat.value = CelebrationBeat.transform;
    _showTo();
    final pip = _pip;
    if (pip != null) {
      if (_reduceMotion) {
        pip
          ..scaleX = 1
          ..scaleY = 1;
      } else {
        _animate(
          jge.ScaleTween(
            start: 1.12,
            end: 1,
            target: pip,
            duration: 0.5,
            easing: jge.Easings.easeOutCubic,
          ),
        );
        _squash(pip, amount: 0.14, duration: 0.5);
      }
    }
    _emit(
      _pixelBurst(
        color: colors.reward,
        count: _reduceMotion ? 3 : 6,
        speed: pipSize * 0.6,
        lifetime: 0.7,
        size: 4,
        gravity: 0,
      ),
    );
  }

  // --- Helpers ------------------------------------------------------------

  void _showTo() {
    final pip = _pip;
    final image = _toImages.values.firstOrNull;
    if (pip != null && image != null) {
      pip
        ..image = image
        ..opacity = 1
        ..visible = true;
    }
  }

  /// Stretch then a damped wobble back to rest (squash and stretch).
  void _squash(
    PixelRenderable pip, {
    required double amount,
    required double duration,
  }) {
    if (_reduceMotion) return;
    _tween(0, 1, duration, (u) {
      final s = (1 - u) * (1 - u) * math.cos(u * math.pi * 3);
      pip
        ..scaleX = 1 - amount * 0.7 * s
        ..scaleY = 1 + amount * s;
    });
  }

  void _tween(
    double start,
    double end,
    double duration,
    void Function(double value) onUpdate, [
    jge.Easing easing = jge.Easings.linear,
  ]) => _animate(
    jge.TweenAnimation<double>(
      start: start,
      end: end,
      lerp: (a, b, t) => a + (b - a) * t,
      onUpdate: onUpdate,
      duration: duration,
      easing: easing,
    ),
  );

  void _animate(jge.Animation animation) {
    _animations.add(animation);
    _ctx?.engine.animation.addAnimation(animation);
  }

  void _emit(jge.ParticleEmitter emitter) {
    _emitters.add(emitter);
    _ctx?.engine.rendering.addManagedEmitter(emitter);
  }

  void _add(jge.Renderable renderable) {
    _renderables.add(renderable);
    _ctx?.engine.rendering.addRenderable(renderable);
  }

  jge.Vector3 get _centre {
    final pip = _pip;
    return pip == null ? _anchorWorld() : jge.Vector3.copy(pip.position);
  }

  jge.Vector3 _anchorWorld() {
    final ctx = _ctx;
    if (ctx == null) return jge.Vector3.zero();
    final viewport = ctx.viewport;
    final local =
        anchor ??
        (kind == CelebrationKind.rankUp
            ? ui.Offset(viewport.width / 2, viewport.height * 0.42)
            : viewport.center(ui.Offset.zero));
    final world = ctx.engine.rendering.camera.screenToWorld(local);
    return jge.Vector3(world.dx, world.dy, 0);
  }

  void _place(ui.Size viewport) {
    final at = _anchorWorld();
    _pip?.position.setFrom(at);
    _glow?.position.setFrom(at);
    _rays
      ?..position.setFrom(at)
      ..distance = pipSize * 0.62;
  }

  jge.ParticleEmitter _pixelBurst({
    required ui.Color color,
    required int count,
    required double speed,
    required double lifetime,
    required double size,
    required double gravity,
    double angle = 0,
    double spread = math.pi * 2,
    bool spin = false,
    jge.ParticleRenderer? renderer,
  }) =>
      jge.ParticleEmitter(
          position: _centre,
          maxParticles: count,
          emissionRate: 0,
          particleLifetime: lifetime,
          lifetimeVariation: lifetime * 0.3,
          startSize: size,
          endSize: size * 0.5,
          sizeVariation: size * 0.3,
          startColor: color,
          endColor: color.withValues(alpha: 0),
          emissionAngle: angle,
          emissionSpread: spread,
          speed: speed,
          speedVariation: speed * 0.45,
          angularVelocity: spin ? math.pi : 0,
          angularVelocityVariation: spin ? math.pi * 2 : 0,
          renderer: renderer ?? jge.SquareParticleRenderer(),
          forces: [
            if (gravity != 0) jge.GravityForce(ui.Offset(0, gravity)),
            const jge.DragForce(coefficient: 0.07),
          ],
          layer: 4,
        )
        ..burst(count)
        ..isEmitting = false;
}

/// A soft radial glow behind Pip (alpha in the gradient, no offscreen
/// layer).
class _Glow extends jge.Renderable {
  _Glow({required this.color, super.layer});

  ui.Color color;
  double radius = 0;
  double alpha = 0;

  final ui.Paint _paint = ui.Paint();

  @override
  void render(ui.Canvas canvas, ui.Size size) {
    if (alpha <= 0.001 || radius <= 0) return;
    final centre = ui.Offset(position.x, position.y);
    _paint.shader = ui.Gradient.radial(
      centre,
      radius,
      [color.withValues(alpha: alpha.clamp(0, 1)), color.withValues(alpha: 0)],
      const [0, 1],
    );
    canvas.drawCircle(centre, radius, _paint);
  }

  @override
  ui.Rect? getBounds() => ui.Rect.fromCircle(
    center: ui.Offset(position.x, position.y),
    radius: radius,
  );
}

/// Four short light rays around Pip (the storyboard's "spin and flash").
class _Rays extends jge.Renderable {
  _Rays({required this.color, super.layer});

  final ui.Color color;
  double alpha = 0;
  double distance = 80;

  final ui.Paint _paint = ui.Paint();

  @override
  void render(ui.Canvas canvas, ui.Size size) {
    if (alpha <= 0.001) return;
    _paint.color = color.withValues(alpha: alpha.clamp(0, 1));
    final length = distance * 0.45;
    final width = math.max(2.0, distance * 0.05);
    canvas
      ..save()
      ..translate(position.x, position.y)
      ..rotate(rotation);
    for (var i = 0; i < 4; i++) {
      canvas
        ..drawRect(
          ui.Rect.fromLTWH(-width / 2, -distance - length / 2, width, length),
          _paint,
        )
        ..rotate(math.pi / 2);
    }
    canvas.restore();
  }

  @override
  ui.Rect? getBounds() => ui.Rect.fromCircle(
    center: ui.Offset(position.x, position.y),
    radius: distance * 1.3,
  );
}

/// A gentle screen flash: [peak] opacity of [color], fading out.
class _SoftFlash extends jge.CameraEffect {
  _SoftFlash(this.color);

  final ui.Color color;
  static const double peak = 0.35;
  static const double length = 0.45;

  double _t = 0;
  final ui.Paint _paint = ui.Paint();

  @override
  void update(double dt) => _t += dt;

  @override
  void render(ui.Canvas canvas, ui.Size size) {
    final left = 1 - _t / length;
    if (left <= 0) return;
    _paint.color = color.withValues(alpha: peak * left * left);
    canvas.drawRect(ui.Offset.zero & size, _paint);
  }

  @override
  bool get isComplete => _t >= length;
}
