import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart' show PipExpression;

import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import 'glide_sim.dart';

/// A short-lived visual effect at a world point, started at [clock].
@immutable
class GlideFx {
  const GlideFx(this.type, this.x, this.y, this.clock, {this.ground = false});

  final GlideEventType type;
  final double x;
  final double y;
  final double clock;

  /// A hit on the grass.
  final bool ground;
}

/// One Leaf Glide run as the screen, the engine scene and the Flutter
/// fallback share it: the [sim], taps, recent effects, sound and haptics.
///
/// The screen drives it ([advance]) from a single ticker whichever renderer
/// is showing, so the rules run exactly once per frame. Listeners are told
/// when a HUD value (score, hearts, whole seconds, phase, the hint) changes;
/// [frame] ticks every advance for painters.
class LeafGlideGame extends ChangeNotifier {
  LeafGlideGame({
    int? seed,
    this.config = const GlideConfig(),
    this.sfx,
    this.haptics,
  }) : sim = LeafGlideSim(
         seed: seed ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff,
         config: config,
       );

  final GlideConfig config;
  final SfxService? sfx;
  final HapticsService? haptics;

  LeafGlideSim sim;

  /// Ticks on every [advance]; painters repaint on it.
  final ValueNotifier<int> frame = ValueNotifier<int>(0);

  /// Called with each event (the engine scene adds particles and shakes).
  final List<void Function(GlideEvent event)> eventListeners = [];

  /// Recent gusts, gaps, dew drops and hits, for drawing.
  final List<GlideFx> effects = [];

  /// Gaps in a row that make Pip cheer.
  static const int cheerStreak = 5;

  /// How long the bump after a hit lasts (squash and the fallback's shake).
  static const double bumpTime = 0.3;

  bool _paused = false;
  bool _slowScroll = false;
  int _hudKey = 0;
  double _lastGust = -10;
  double _lastHit = -10;

  bool get paused => _paused;

  set paused(bool value) {
    if (_paused == value) return;
    _paused = value;
    notifyListeners();
  }

  /// Scrolls 15% slower (the user asked for less motion).
  bool get slowScroll => _slowScroll;

  set slowScroll(bool value) {
    _slowScroll = value;
    sim.speedScale = value ? 0.85 : 1;
  }

  /// Whole seconds left, as the timer shows them.
  int get secondsLeft => sim.timeLeft.ceil();

  /// A gap was passed this run: the hint hides.
  bool get passedAny => sim.gapsPassed > 0;

  /// Pip's face: thinking just after a hit, cheering on a streak and at
  /// time up, sleepy when the hearts ran out, happy otherwise.
  PipExpression get expression {
    if (sim.isOver && sim.endReason == GlideEndReason.hearts) {
      return PipExpression.sleepy;
    }
    if (sim.phase == GlidePhase.finale || sim.isOver) {
      return PipExpression.cheer;
    }
    if (sim.inGrace) return PipExpression.thinking;
    if (sim.streak >= cheerStreak) return PipExpression.cheer;
    return PipExpression.happy;
  }

  /// Pip blinks while collisions are off after a hit.
  bool get blinking => sim.running && sim.inGrace;

  /// Squash and stretch for drawing Pip: (scaleX, scaleY). A little
  /// stretch on each gust, a soft squash on a hit.
  (double, double) get pipScale {
    final sinceHit = sim.clock - _lastHit;
    if (sinceHit >= 0 && sinceHit < bumpTime) {
      final u = sinceHit / bumpTime;
      final s = (1 - u) * (1 - u) * math.cos(u * math.pi * 2.5);
      return (1 + 0.14 * s, 1 - 0.12 * s);
    }
    final sinceGust = sim.clock - _lastGust;
    if (sinceGust >= 0 && sinceGust < 0.18) {
      final k = 1 - sinceGust / 0.18;
      return (1 - 0.05 * k, 1 + 0.07 * k);
    }
    return (1, 1);
  }

  /// The tiny shake after a hit, in logical pixels (the Flutter fallback;
  /// the engine scene shakes its camera instead). None with reduced motion.
  Offset shake({bool reduceMotion = false}) {
    if (reduceMotion) return Offset.zero;
    final age = sim.clock - _lastHit;
    if (age < 0 || age >= bumpTime) return Offset.zero;
    final a = 2.5 * (1 - age / bumpTime);
    return Offset(
      (math.sin(age * 70) * a).roundToDouble(),
      (math.cos(age * 55) * a * 0.6).roundToDouble(),
    );
  }

  bool get _acceptsInput =>
      !_paused &&
      (sim.phase == GlidePhase.ready || sim.phase == GlidePhase.running);

  /// A tap anywhere (or Space, or the Up arrow): a gust lifts the leaf.
  void tap() {
    if (_acceptsInput) sim.tap();
  }

  /// Starts a new run with [seed] (a fresh random seed by default).
  void restart({int? seed}) {
    sim = LeafGlideSim(
      seed: seed ?? (sim.seed * 1103515245 + 12345) & 0x7fffffff,
      config: config,
    )..speedScale = _slowScroll ? 0.85 : 1;
    effects.clear();
    _paused = false;
    _hudKey = 0;
    _lastGust = -10;
    _lastHit = -10;
    frame.value++;
    notifyListeners();
  }

  void advance(double dt) {
    if (_paused || dt <= 0) return;
    sim.advance(dt);
    for (final event in sim.takeEvents()) {
      _handle(event);
    }
    effects.removeWhere((fx) => sim.clock - fx.clock > 1.2);
    frame.value++;

    final key = Object.hash(
      sim.score,
      sim.hearts,
      secondsLeft,
      sim.phase,
      passedAny,
    );
    if (key != _hudKey) {
      _hudKey = key;
      notifyListeners();
    }
  }

  void _handle(GlideEvent event) {
    switch (event.type) {
      case GlideEventType.gust:
        _lastGust = sim.clock;
        effects.add(GlideFx(event.type, event.x, event.y, sim.clock));
        _play(Sfx.hop);
      case GlideEventType.gap:
        effects.add(GlideFx(event.type, event.x, event.y, sim.clock));
      case GlideEventType.dew:
        effects.add(GlideFx(event.type, event.x, event.y, sim.clock));
        _play(Sfx.mote);
        haptics?.light();
      case GlideEventType.hit:
        _lastHit = sim.clock;
        effects.add(
          GlideFx(
            event.type,
            event.x,
            event.y,
            sim.clock,
            ground: event.ground,
          ),
        );
        _play(Sfx.tap);
        haptics?.medium();
      case GlideEventType.start:
      case GlideEventType.timeUp:
      case GlideEventType.finish:
        break;
    }
    for (final listener in List.of(eventListeners)) {
      listener(event);
    }
  }

  void _play(Sfx sound) {
    final played = sfx?.play(sound);
    if (played != null) unawaited(played);
  }

  @override
  void dispose() {
    frame.dispose();
    eventListeners.clear();
    super.dispose();
  }
}
