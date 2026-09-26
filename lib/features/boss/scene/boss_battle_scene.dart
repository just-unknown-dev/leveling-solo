import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/painting.dart' show TextStyle, Shadow;
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_typography.dart';
import '../../../core/game/game_scene.dart';
import '../../../core/game/pip_renderable.dart';
import '../../../core/game/sfx_service.dart';
import '../../pip/art/pip_image_cache.dart';
import '../art/boss_art.dart';

/// Colours of the battle stage (taken from the theme by the screen).
class BossBattleColors {
  const BossBattleColors({
    required this.background,
    required this.ground,
    required this.damage,
    required this.spark,
  });

  final Color background;

  /// The thin ground line both fighters stand on.
  final Color ground;

  /// Floating damage numbers.
  final Color damage;

  /// Hit sparks.
  final Color spark;
}

/// One strike in the replay: a single hit, or several hits combined.
class BossStrike {
  const BossStrike({required this.damage, this.hits = 1});

  final int damage;

  /// How many hits this strike stands for (more than 1 for the summary).
  final int hits;

  @override
  bool operator ==(Object other) =>
      other is BossStrike && other.damage == damage && other.hits == hits;

  @override
  int get hashCode => Object.hash(damage, hits);

  @override
  String toString() => 'BossStrike($damage, $hits)';
}

/// Where the fighters stand for a surface of a given size, in world units
/// (origin at the centre, y down). Shared with the Flutter fallback stage.
class BossStageLayout {
  factory BossStageLayout(Size viewport) {
    final w = viewport.width;
    final h = viewport.height;
    // Whole logical pixels per art pixel keep the sprites crisp.
    final bossCell = math.max(2, (math.min(h * 0.58, w * 0.42) / 16).floor());
    final pipCell = math.max(2, (bossCell * 0.62).round());
    final bossSize = bossCell * 16.0;
    final pipSize = pipCell * 16.0;
    final groundY = h * 0.28;
    return BossStageLayout._(
      viewport: viewport,
      groundY: groundY,
      bossSize: bossSize,
      pipSize: pipSize,
      bossX: w * 0.22,
      pipX: -w * 0.27,
    );
  }

  const BossStageLayout._({
    required this.viewport,
    required this.groundY,
    required this.bossSize,
    required this.pipSize,
    required this.bossX,
    required this.pipX,
  });

  final Size viewport;
  final double groundY;
  final double bossSize;
  final double pipSize;

  /// Centre x of the boss and of Pip at rest.
  final double bossX;
  final double pipX;

  /// Centre y of [art] drawn [size] tall with its lowest row on the ground
  /// ([lift] cells higher, for bosses that float).
  static double centreY(
    double groundY,
    double size, {
    int baseline = 16,
    int lift = 0,
  }) {
    final cell = size / 16;
    return groundY - baseline * cell + size / 2 - lift * cell;
  }

  double bossY(BossId id) {
    final art = BossArt.of(id);
    return centreY(
      groundY,
      bossSize,
      baseline: art.baseline,
      lift: art.hovers ? 1 : 0,
    );
  }

  double get pipY => centreY(groundY, pipSize);

  /// Pip's x when it strikes: just in front of the boss.
  double get pipStrikeX => bossX - bossSize * 0.42 - pipSize * 0.25;
}

/// The weekly boss battle: Pip and the boss on a small stage, replaying the
/// hits the user has not seen yet.
///
/// Each strike: Pip hops at the boss, the boss squashes (and the camera
/// shakes a little), sparks fly, a gold damage number floats up, and the
/// hit sound and a light haptic play. More than [maxStrikes] hits are
/// replayed as that many strikes, the last one combining the rest. When
/// the replay ends [onDone] is called (the screen marks the hits seen).
///
/// With reduced motion there is no hopping, squashing, shaking or idle
/// bobbing: numbers just fade in and out.
class BossBattleScene extends GameScene {
  BossBattleScene({
    required this.boss,
    required this.pip,
    required this.colors,
    required this.damageText,
    this.onReplayStart,
    this.onHit,
    this.onDone,
  });

  /// Most strikes one replay shows.
  static const int maxStrikes = 10;

  /// Seconds before the first strike.
  static const double startDelay = 0.5;

  /// Seconds per strike (reduced motion: [calmStrikeSeconds]).
  static const double strikeSeconds = 0.75;
  static const double calmStrikeSeconds = 0.6;

  /// Seconds a damage number stays up.
  static const double floaterSeconds = 0.9;

  static const double _impactAt = 0.22;

  final BossId boss;

  /// How Pip looks (level, accessories, Night/Day).
  final PipSpriteKey pip;
  final BossBattleColors colors;

  /// Text of a damage number, e.g. "−8".
  final String Function(int damage) damageText;

  /// Called when the scene enters with hits still to replay, with the
  /// boss's HP before them (the screen rewinds its HP bar to it).
  final void Function(int hp)? onReplayStart;

  /// Called at each impact with the boss's HP after it.
  final void Function(int hpAfter)? onHit;

  /// Called once a replay has finished.
  final void Function()? onDone;

  SceneContext? _ctx;
  BossStageLayout? _layout;
  PixelRenderable? _pip;
  PixelRenderable? _boss;
  jge.RectangleRenderable? _ground;
  final List<_Floater> _floaters = [];
  final List<jge.ParticleEmitter> _emitters = [];

  List<BossStrike> _strikes = const [];
  int _next = 0;
  int _hp = 0;
  double _clock = 0;
  double _strikeTime = 0;
  bool _impactDone = false;
  bool _replaying = false;
  double _defeatFade = 0;
  bool _defeated = false;
  double _time = 0;

  /// Strikes still to replay (for tests).
  List<BossStrike> get pendingStrikes => _strikes.sublist(_next);

  /// Whether a replay is queued or running.
  bool get replaying => _replaying;

  /// The boss's HP as the replay has shown it so far.
  int get shownHp => _hp;

  /// Renderables and emitters the scene has added (for tests).
  int get liveEffects => _floaters.length + _emitters.length;

  bool get _entered => _ctx != null;

  /// Groups [hits] into at most [maxStrikes] strikes: the first ones one by
  /// one, the last strike combining the rest.
  static List<BossStrike> strikesFor(List<BossHit> hits) {
    if (hits.length <= maxStrikes) {
      return [for (final hit in hits) BossStrike(damage: hit.damage)];
    }
    final single = hits.take(maxStrikes - 1);
    final rest = hits.skip(maxStrikes - 1);
    return [
      for (final hit in single) BossStrike(damage: hit.damage),
      BossStrike(
        damage: rest.fold(0, (sum, hit) => sum + hit.damage),
        hits: rest.length,
      ),
    ];
  }

  /// Queues [hits] for replay, the boss starting at [hpBefore] HP. An empty
  /// list shows the boss at [hpBefore] with nothing to replay.
  void replay(List<BossHit> hits, {required int hpBefore}) {
    _strikes = strikesFor(hits);
    _next = 0;
    _hp = hpBefore;
    _clock = 0;
    _strikeTime = 0;
    _impactDone = false;
    _replaying = _strikes.isNotEmpty;
    _defeated = hpBefore <= 0;
    _defeatFade = _defeated ? 1 : 0;
  }

  @override
  Future<void> enter(SceneContext ctx) async {
    final pipImage = await ctx.pipImages.image(pip);
    final bossImage = await BossImages.image(boss);
    _ctx = ctx;
    final layout = _layout = BossStageLayout(ctx.viewport);
    final rendering = ctx.engine.rendering;
    rendering.backgroundColor = colors.background;

    final ground = _ground = jge.RectangleRenderable(
      size: Size(layout.viewport.width, 2),
      fillColor: colors.ground,
      position: jge.Vector3(0, layout.groundY + 1, 0),
      layer: 0,
    );
    final pipSprite = _pip = PixelRenderable(
      image: pipImage,
      size: layout.pipSize,
      position: jge.Vector3(layout.pipX, layout.pipY, 0),
      layer: 1,
    );
    final bossSprite = _boss = PixelRenderable(
      image: bossImage,
      size: layout.bossSize,
      position: jge.Vector3(layout.bossX, layout.bossY(boss), 0),
      layer: 1,
    );
    rendering
      ..addRenderable(ground)
      ..addRenderable(pipSprite)
      ..addRenderable(bossSprite);
    _clock = 0;
    _strikeTime = 0;
    _impactDone = false;
    _place();
    if (_replaying) onReplayStart?.call(_hp);
  }

  @override
  void onResize(Size viewport) {
    if (!_entered) return;
    final layout = _layout = BossStageLayout(viewport);
    _ground
      ?..size = Size(viewport.width, 2)
      ..position.y = layout.groundY + 1;
    _pip?.size = layout.pipSize;
    _boss?.size = layout.bossSize;
    _place();
  }

  @override
  void update(double dt) {
    final ctx = _ctx;
    if (ctx == null) return;
    _time += dt;
    _updateFloaters(dt);
    _emitters.removeWhere((e) => e.isComplete);

    if (_replaying) {
      _clock += dt;
      if (_clock >= startDelay) _advanceStrike(ctx, dt);
    }
    if (_defeated && _defeatFade < 1) {
      _defeatFade = math.min(1, _defeatFade + dt / 0.6);
    }
    _place();
  }

  void _advanceStrike(SceneContext ctx, double dt) {
    if (_next >= _strikes.length) return;
    final length = ctx.reduceMotion ? calmStrikeSeconds : strikeSeconds;
    _strikeTime += dt;
    if (!_impactDone && _strikeTime >= _impactAt) {
      _impactDone = true;
      _impact(ctx, _strikes[_next]);
    }
    if (_strikeTime >= length) {
      _next++;
      _strikeTime = 0;
      _impactDone = false;
      if (_next >= _strikes.length) _finish();
    }
  }

  void _impact(SceneContext ctx, BossStrike strike) {
    final layout = _layout!;
    _hp = math.max(0, _hp - strike.damage);
    unawaited(ctx.sfx.play(Sfx.bossHit));
    ctx.haptics.light();
    onHit?.call(_hp);

    final bossTop = layout.bossY(boss) - layout.bossSize * 0.45;
    final contact = jge.Vector3(
      layout.bossX - layout.bossSize * 0.38,
      layout.bossY(boss),
      0,
    );
    _spawnSparks(ctx, contact, strike.hits > 1 ? 18 : 10);
    _spawnFloater(
      ctx,
      damageText(strike.damage),
      Offset(layout.bossX + layout.bossSize * 0.2, bossTop),
      big: strike.hits > 1,
    );
    if (!ctx.reduceMotion) {
      // Trauma-based: 10 is a gentle ~5 px nudge, 14 a firmer one.
      ctx.engine.rendering.camera.shake(strike.hits > 1 ? 14 : 10, 0.4);
    }
    if (_hp <= 0 && !_defeated) {
      _defeated = true;
      _defeatFade = 0;
      _spawnSparks(ctx, jge.Vector3(layout.bossX, layout.bossY(boss), 0), 24);
    }
  }

  void _finish() {
    _replaying = false;
    onDone?.call();
  }

  void _spawnSparks(SceneContext ctx, jge.Vector3 at, int count) {
    final emitter = jge.ParticleEmitter(
      maxParticles: count,
      emissionRate: 0,
      particleLifetime: 0.45,
      lifetimeVariation: 0.15,
      startSize: 5,
      endSize: 1.5,
      sizeVariation: 1,
      startColor: colors.spark,
      endColor: colors.spark.withValues(alpha: 0),
      speed: ctx.reduceMotion ? 50 : 110,
      speedVariation: 40,
      renderer: jge.SquareParticleRenderer(),
      forces: const [jge.DragForce(coefficient: 0.12)],
      position: at,
      layer: 2,
    );
    emitter
      ..burst(count)
      ..isEmitting = false;
    ctx.engine.rendering.addManagedEmitter(emitter);
    _emitters.add(emitter);
  }

  void _spawnFloater(
    SceneContext ctx,
    String text,
    Offset at, {
    required bool big,
  }) {
    final renderable = jge.TextRenderable(
      text: text,
      textStyle: TextStyle(
        fontFamily: AppTypography.display,
        fontSize: big ? 30 : 24,
        fontWeight: FontWeight.w700,
        color: colors.damage,
        shadows: [
          Shadow(color: colors.damage.withValues(alpha: 0.35), blurRadius: 12),
        ],
      ),
      position: jge.Vector3(at.dx, at.dy, 0),
      layer: 3,
    );
    ctx.engine.rendering.addRenderable(renderable);
    _floaters.add(_Floater(renderable, at, rise: ctx.reduceMotion ? 0 : 40));
  }

  void _updateFloaters(double dt) {
    final rendering = _ctx?.engine.rendering;
    for (final floater in [..._floaters]) {
      floater.age += dt;
      final p = (floater.age / floaterSeconds).clamp(0.0, 1.0);
      floater.renderable
        ..position.y =
            floater.start.dy - floater.rise * Curves.easeOut.transform(p)
        ..opacity = p < 0.15
            ? p / 0.15
            : 1 - math.pow((p - 0.15) / 0.85, 2).toDouble();
      if (p >= 1) {
        rendering?.removeRenderable(floater.renderable);
        _floaters.remove(floater);
      }
    }
  }

  /// Positions Pip and the boss for the current moment.
  void _place() {
    final ctx = _ctx;
    final layout = _layout;
    final pipSprite = _pip;
    final bossSprite = _boss;
    if (ctx == null || layout == null || pipSprite == null) return;
    if (bossSprite == null) return;
    final calm = ctx.reduceMotion;

    var pipX = layout.pipX;
    var pipLift = calm ? 0.0 : math.sin(_time * 2.2).abs() * 2;
    var squash = 0.0;
    if (_replaying && _clock >= startDelay && !calm) {
      final t = _strikeTime;
      if (t < _impactAt) {
        final p = Curves.easeIn.transform(t / _impactAt);
        pipX = _lerp(layout.pipX, layout.pipStrikeX, p);
        pipLift = 4 * layout.pipSize * 0.35 * p * (1 - p) + 2;
      } else if (t < 0.55) {
        final p = Curves.easeOut.transform((t - 0.3).clamp(0, 0.25) / 0.25);
        pipX = _lerp(layout.pipStrikeX, layout.pipX, p);
        pipLift = 4 * layout.pipSize * 0.25 * p * (1 - p);
      }
      if (t >= _impactAt && t < 0.5) {
        squash = 0.18 * (1 - Curves.easeOut.transform((t - _impactAt) / 0.28));
      }
    }
    pipSprite
      ..position.x = pipX
      ..position.y = layout.pipY - pipLift;

    final breathe = calm ? 0.0 : math.sin(_time * 1.6) * 0.02;
    final scaleY = 1 - squash + breathe;
    final scaleX = 1 + squash - breathe / 2;
    final art = BossArt.of(boss);
    final hover = art.hovers && !calm ? math.sin(_time * 1.3) * 3 : 0.0;
    bossSprite
      ..scaleX = scaleX
      ..scaleY = scaleY
      ..position.x = layout.bossX
      // Squash towards the ground, not the centre.
      ..position.y =
          layout.bossY(boss) + layout.bossSize * (1 - scaleY) / 2 + hover
      ..opacity = 1 - 0.65 * _defeatFade;
  }

  @override
  void exit() {
    final rendering = _ctx?.engine.rendering;
    if (rendering != null) {
      for (final renderable in [
        ?_ground,
        ?_pip,
        ?_boss,
        for (final f in _floaters) f.renderable,
      ]) {
        rendering.removeRenderable(renderable);
      }
      for (final emitter in _emitters) {
        rendering.removeManagedEmitter(emitter);
      }
    }
    _floaters.clear();
    _emitters.clear();
    _ground = null;
    _pip = null;
    _boss = null;
    _ctx = null;
    // A later enter continues the replay after the last strike that landed.
    if (_impactDone) {
      _next++;
      if (_replaying && _next >= _strikes.length) _finish();
    }
    _clock = 0;
    _strikeTime = 0;
    _impactDone = false;
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

class _Floater {
  _Floater(this.renderable, this.start, {required this.rise});

  final jge.TextRenderable renderable;
  final Offset start;
  final double rise;
  double age = 0;
}
