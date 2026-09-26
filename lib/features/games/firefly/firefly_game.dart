import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart' show PipExpression;

import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import 'firefly_sim.dart';

/// A short-lived visual effect at a world point, started at [clock].
@immutable
class FireflyFx {
  const FireflyFx(
    this.type,
    this.x,
    this.y,
    this.clock, {
    this.kind,
    this.points = 0,
  });

  final FireflyEventType type;
  final double x;
  final double y;
  final double clock;
  final FireflyKind? kind;
  final int points;
}

class _Touch {
  _Touch(this.downX, this.downClock, {required this.rightHalf}) : x = downX;

  final double downX;
  final double downClock;
  final bool rightHalf;
  double x;
  bool dragging = false;
}

/// One Firefly Catch run as the screen, the engine scene and the Flutter
/// fallback share it: the [sim], touch and key input, recent effects,
/// sound and haptics.
///
/// The screen drives it ([advance]) from a single ticker whichever renderer
/// is showing, so the rules run exactly once per frame. Listeners are told
/// when a HUD value (score, whole seconds, streak, glow, phase) changes;
/// [frame] ticks every advance for painters.
///
/// Touches: a drag (or a finger held still for a moment) makes Pip glide
/// toward the finger; a quick tap on the left or right half of the screen
/// steps Pip that way.
class FireflyGame extends ChangeNotifier {
  FireflyGame({
    int? seed,
    this.config = const FireflyConfig(),
    this.sfx,
    this.haptics,
  }) : sim = FireflySim(
         seed: seed ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff,
         config: config,
       );

  final FireflyConfig config;
  final SfxService? sfx;
  final HapticsService? haptics;

  FireflySim sim;

  /// Ticks on every [advance]; painters repaint on it.
  final ValueNotifier<int> frame = ValueNotifier<int>(0);

  /// Called with each event (the engine scene adds particles).
  final List<void Function(FireflyEvent event)> eventListeners = [];

  /// Recent catches, for sparkles and points.
  final List<FireflyFx> effects = [];

  /// A touch shorter than this without moving is a tap (a step).
  static const double tapTime = 0.25;

  /// A touch held this long without moving starts gliding toward it.
  static const double holdTime = 0.18;

  /// A touch moving this far (world units) is a drag.
  static const double dragSlop = 4;

  final Map<int, _Touch> _touches = {};
  int? _dragPointer;
  int _keyDirection = 0;
  bool _paused = false;
  bool _slowFalls = false;
  int _hudKey = 0;

  bool get paused => _paused;

  set paused(bool value) {
    if (_paused == value) return;
    _paused = value;
    if (value) _releaseInput();
    notifyListeners();
  }

  /// Falls 20% slower (the user asked for less motion).
  bool get slowFalls => _slowFalls;

  set slowFalls(bool value) {
    _slowFalls = value;
    sim.fallScale = value ? 0.8 : 1;
  }

  /// Whole seconds left, as the timer shows them.
  int get secondsLeft => sim.timeLeft.ceil();

  /// Something reached the jar (or Pip) this run: the hint hides.
  bool get caughtAny => sim.caught > 0 || sim.puffsCaught > 0;

  /// Pip's face: sleepy while yawning, cheering on a streak, a glowing jar
  /// or at the end, happy otherwise.
  PipExpression get expression {
    if (sim.yawning) return PipExpression.sleepy;
    if (sim.phase == FireflyPhase.finale || sim.isOver) {
      return PipExpression.cheer;
    }
    if (sim.glowing || sim.streak >= 3) return PipExpression.cheer;
    return PipExpression.happy;
  }

  bool get _acceptsInput =>
      !_paused &&
      (sim.phase == FireflyPhase.ready || sim.phase == FireflyPhase.running);

  /// A finger went down at world x [x] on the [rightHalf] of the screen or
  /// the left.
  void pointerDown(int pointer, double x, {required bool rightHalf}) {
    if (!_acceptsInput) return;
    sim.start();
    _touches[pointer] = _Touch(x, sim.clock, rightHalf: rightHalf);
  }

  void pointerMove(int pointer, double x) {
    final touch = _touches[pointer];
    if (touch == null || !_acceptsInput) return;
    touch.x = x;
    if (!touch.dragging && (x - touch.downX).abs() > dragSlop) {
      _drag(pointer, touch);
    } else if (touch.dragging && _dragPointer == pointer) {
      sim.setTarget(x);
    }
  }

  void pointerUp(int pointer) {
    final touch = _touches.remove(pointer);
    if (touch == null) return;
    if (_dragPointer == pointer) _dragPointer = null;
    if (!touch.dragging &&
        _acceptsInput &&
        sim.clock - touch.downClock <= tapTime) {
      sim.nudge(touch.rightHalf ? 1 : -1);
    }
  }

  void pointerCancel(int pointer) {
    _touches.remove(pointer);
    if (_dragPointer == pointer) _dragPointer = null;
  }

  void _drag(int pointer, _Touch touch) {
    touch.dragging = true;
    _dragPointer = pointer;
    sim.setTarget(touch.x);
  }

  /// An arrow key is held toward [direction] (-1 or 1), or released (0).
  void keyDirection(int direction) {
    if (direction != 0 && !_acceptsInput) return;
    _keyDirection = direction;
    sim.setDirection(direction);
  }

  /// Steps Pip left (-1) or right (1), like a tap.
  void nudge(int direction) {
    if (!_acceptsInput) return;
    sim.nudge(direction);
  }

  /// Starts the run (when it waits for the first touch).
  void start() {
    if (_acceptsInput) sim.start();
  }

  void _releaseInput() {
    _touches.clear();
    _dragPointer = null;
    if (_keyDirection != 0) {
      _keyDirection = 0;
      sim.setDirection(0);
    }
  }

  /// Starts a new run with [seed] (a fresh random seed by default).
  void restart({int? seed}) {
    sim = FireflySim(
      seed: seed ?? (sim.seed * 1103515245 + 12345) & 0x7fffffff,
      config: config,
    )..fallScale = _slowFalls ? 0.8 : 1;
    effects.clear();
    _touches.clear();
    _dragPointer = null;
    _keyDirection = 0;
    _paused = false;
    _hudKey = 0;
    frame.value++;
    notifyListeners();
  }

  void advance(double dt) {
    if (_paused || dt <= 0) return;
    sim.advance(dt);
    // A finger held still for a moment glides Pip toward it.
    for (final MapEntry(key: pointer, value: touch) in _touches.entries) {
      if (!touch.dragging &&
          _dragPointer == null &&
          sim.clock - touch.downClock >= holdTime) {
        _drag(pointer, touch);
      }
    }
    for (final event in sim.takeEvents()) {
      _handle(event);
    }
    effects.removeWhere((fx) => sim.clock - fx.clock > 1.2);
    frame.value++;

    final key = Object.hash(
      sim.score,
      secondsLeft,
      sim.streak,
      sim.glowLeft,
      sim.phase,
      sim.yawning,
      caughtAny,
    );
    if (key != _hudKey) {
      _hudKey = key;
      notifyListeners();
    }
  }

  void _handle(FireflyEvent event) {
    switch (event.type) {
      case FireflyEventType.caught:
        effects.add(
          FireflyFx(
            event.type,
            event.x,
            event.y,
            sim.clock,
            kind: event.kind,
            points: event.points,
          ),
        );
        if (event.kind == FireflyKind.golden) {
          _play(Sfx.purchase);
          haptics?.medium();
        } else {
          _play(Sfx.mote);
          haptics?.light();
        }
      case FireflyEventType.puff:
        _play(Sfx.tap);
      case FireflyEventType.start:
      case FireflyEventType.miss:
      case FireflyEventType.glow:
      case FireflyEventType.glowEnd:
      case FireflyEventType.timeUp:
      case FireflyEventType.finish:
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
