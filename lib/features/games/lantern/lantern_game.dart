import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart' show PipExpression;

import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import 'lantern_sim.dart';

/// A short-lived visual effect, started at [clock].
@immutable
class LanternFx {
  const LanternFx(this.type, this.clock, {this.lantern});

  final LanternEventType type;
  final double clock;
  final Lantern? lantern;
}

/// One Lantern Echo run as the screen, the engine scene and the Flutter
/// fallback share it: the [sim], taps, recent effects, sound and haptics.
///
/// The screen drives it ([advance]) from a single ticker whichever renderer
/// is showing, so the rules run exactly once per frame. Taps are handled at
/// once (their chime should not wait for a frame). Listeners are told when
/// a HUD value (round, hearts, phase, progress, the lit lanterns, the hint)
/// changes; [frame] ticks every advance for painters.
class LanternEchoGame extends ChangeNotifier {
  LanternEchoGame({
    int? seed,
    this.config = const LanternConfig(),
    this.sfx,
    this.haptics,
  }) : sim = LanternEchoSim(
         seed: seed ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff,
         config: config,
       );

  final LanternConfig config;
  final SfxService? sfx;
  final HapticsService? haptics;

  LanternEchoSim sim;

  /// Ticks on every [advance] and tap; painters repaint on it.
  final ValueNotifier<int> frame = ValueNotifier<int>(0);

  /// Called with each event (the engine scene adds particles, the screen
  /// announces lanterns for screen readers).
  final List<void Function(LanternEvent event)> eventListeners = [];

  /// Recent echoes, completed rounds, mistakes and ignored taps, for
  /// drawing.
  final List<LanternFx> effects = [];

  /// How long an ignored tap's "wait" nudge lasts.
  static const double waitTime = 0.45;

  /// How long Pip's hop on a completed round (or wince on a mistake) lasts.
  static const double bumpTime = 0.35;

  bool _paused = false;
  bool _slowPlayback = false;
  int _hudKey = 0;
  double _lastWait = -10;

  bool get paused => _paused;

  set paused(bool value) {
    if (_paused == value) return;
    _paused = value;
    notifyListeners();
  }

  /// Plays the sequence 20% slower (the user asked for less motion).
  bool get slowPlayback => _slowPlayback;

  set slowPlayback(bool value) {
    _slowPlayback = value;
    sim.playbackScale = value ? 1.2 : 1;
  }

  /// A round was echoed back this run: the hint hides.
  bool get completedAny => sim.score > 0;

  /// The run is still being played (not the finale or over).
  bool get playing =>
      sim.phase != LanternPhase.finale && sim.phase != LanternPhase.over;

  /// An ignored tap nudged the status pill a moment ago.
  bool get waiting => sim.clock - _lastWait < waitTime;

  /// Pip's face: thinking while the lanterns play and after a mistake,
  /// happy on the player's turn, cheering on a completed round and a
  /// perfect run.
  PipExpression get expression => switch (sim.phase) {
    LanternPhase.watch || LanternPhase.mistake => PipExpression.thinking,
    LanternPhase.input => PipExpression.happy,
    LanternPhase.roundComplete => PipExpression.cheer,
    LanternPhase.finale || LanternPhase.over =>
      sim.endReason == LanternEndReason.perfect
          ? PipExpression.cheer
          : PipExpression.happy,
  };

  /// Pip's little hop on a completed round, in sprite heights (0 at rest).
  /// None with reduced motion.
  double pipHop({bool reduceMotion = false}) {
    if (reduceMotion) return 0;
    final age = sim.clock - sim.roundDoneAt;
    if (age < 0 || age >= bumpTime) return 0;
    return math.sin(age / bumpTime * math.pi) * 0.18;
  }

  /// Squash and stretch for drawing Pip: (scaleX, scaleY). A stretch on the
  /// hop, a soft squash on a mistake.
  (double, double) pipScale({bool reduceMotion = false}) {
    if (reduceMotion) return (1, 1);
    final sinceMistake = sim.clock - sim.mistakeAt;
    if (sinceMistake >= 0 && sinceMistake < bumpTime) {
      final u = sinceMistake / bumpTime;
      final s = (1 - u) * math.sin(u * math.pi);
      return (1 + 0.1 * s, 1 - 0.08 * s);
    }
    final sinceDone = sim.clock - sim.roundDoneAt;
    if (sinceDone >= 0 && sinceDone < bumpTime) {
      final s = math.sin(sinceDone / bumpTime * math.pi);
      return (1 - 0.05 * s, 1 + 0.07 * s);
    }
    return (1, 1);
  }

  /// Sideways nudge (in art pixels) of a lantern tapped while the lanterns
  /// play: a little sway. None with reduced motion.
  double sway(Lantern lantern, {bool reduceMotion = false}) {
    if (reduceMotion) return 0;
    for (final fx in effects.reversed) {
      if (fx.type != LanternEventType.wait || fx.lantern != lantern) continue;
      final age = sim.clock - fx.clock;
      if (age < 0 || age >= 0.3) return 0;
      const swing = [1.0, -1.0, 1.0, 0.0];
      return swing[(age / 0.075).floor().clamp(0, swing.length - 1)];
    }
    return 0;
  }

  bool get _acceptsTaps => !_paused && playing;

  /// The player taps [lantern] (a lantern button, a key or an arrow).
  void tap(Lantern lantern) {
    if (!_acceptsTaps) return;
    sim.tap(lantern);
    _drain();
    frame.value++;
    _notifyIfHudChanged();
  }

  /// Starts a new run with [seed] (a fresh random seed by default).
  void restart({int? seed}) {
    sim = LanternEchoSim(
      seed: seed ?? (sim.seed * 1103515245 + 12345) & 0x7fffffff,
      config: config,
    )..playbackScale = _slowPlayback ? 1.2 : 1;
    effects.clear();
    _paused = false;
    _hudKey = 0;
    _lastWait = -10;
    frame.value++;
    notifyListeners();
  }

  void advance(double dt) {
    if (_paused || dt <= 0) return;
    sim.advance(dt);
    _drain();
    effects.removeWhere((fx) => sim.clock - fx.clock > 1.5);
    frame.value++;
    _notifyIfHudChanged();
  }

  void _notifyIfHudChanged() {
    final key = Object.hash(
      sim.round,
      sim.score,
      sim.hearts,
      sim.phase,
      sim.progress,
      sim.litMask,
      waiting,
    );
    if (key != _hudKey) {
      _hudKey = key;
      notifyListeners();
    }
  }

  void _drain() {
    for (final event in sim.takeEvents()) {
      _handle(event);
    }
  }

  static Sfx chimeOf(Lantern lantern) => switch (lantern) {
    Lantern.leaf => Sfx.lantern1,
    Lantern.moon => Sfx.lantern2,
    Lantern.star => Sfx.lantern3,
    Lantern.drop => Sfx.lantern4,
  };

  void _handle(LanternEvent event) {
    final lantern = event.lantern;
    switch (event.type) {
      case LanternEventType.show:
      case LanternEventType.finaleLight:
        if (lantern != null) _play(chimeOf(lantern));
      case LanternEventType.echo:
        effects.add(LanternFx(event.type, sim.clock, lantern: lantern));
        if (lantern != null) _play(chimeOf(lantern));
        haptics?.selection();
      case LanternEventType.wait:
        _lastWait = sim.clock;
        effects.add(LanternFx(event.type, sim.clock, lantern: lantern));
      case LanternEventType.roundComplete:
        effects.add(LanternFx(event.type, sim.clock));
        haptics?.light();
      case LanternEventType.mistake:
        effects.add(LanternFx(event.type, sim.clock, lantern: lantern));
        _play(Sfx.tap);
        haptics?.medium();
      case LanternEventType.finale:
        effects.add(LanternFx(event.type, sim.clock));
      case LanternEventType.watch:
      case LanternEventType.yourTurn:
      case LanternEventType.finish:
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
