import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import 'pip_hop_sim.dart';

/// A short-lived visual effect at a world point, started at [clock].
@immutable
class HopFx {
  const HopFx(this.type, this.x, this.y, this.clock);

  final HopEventType type;
  final double x;
  final double y;
  final double clock;
}

/// One Pip Hop run as the screen, the engine scene and the Flutter fallback
/// share it: the [sim], a smoothed camera, recent effects, sound and
/// haptics.
///
/// The screen drives it ([advance]) from a single ticker whichever renderer
/// is showing, so the rules run exactly once per frame. Listeners are told
/// when a HUD value (hearts, motes, whole seconds, phase) changes; [frame]
/// ticks every advance for painters.
class PipHopGame extends ChangeNotifier {
  PipHopGame({
    int? seed,
    this.config = const HopConfig(),
    this.sfx,
    this.haptics,
  }) : sim = PipHopSim(
         seed: seed ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff,
         config: config,
       );

  final HopConfig config;
  final SfxService? sfx;
  final HapticsService? haptics;

  PipHopSim sim;

  /// Ticks on every [advance]; painters repaint on it.
  final ValueNotifier<int> frame = ValueNotifier<int>(0);

  /// Called with each event (the engine scene adds particles).
  final List<void Function(HopEvent event)> eventListeners = [];

  /// Recent splashes and collected motes, for drawing.
  final List<HopFx> effects = [];

  double _cameraX = 0;
  bool _paused = false;
  int _hudKey = 0;
  int _hops = 0;

  /// World x at the Pip column of the screen (eases back after a splash).
  double get cameraX => _cameraX;

  bool get paused => _paused;

  /// Hops so far this run (the hint hides after a few).
  int get hops => _hops;

  set paused(bool value) {
    if (_paused == value) return;
    _paused = value;
    if (value) sim.release();
    notifyListeners();
  }

  /// Whole seconds left, as the timer shows them.
  int get secondsLeft => sim.timeLeft.ceil();

  void press() {
    if (_paused) return;
    sim.press();
  }

  void release() => sim.release();

  /// Starts a new run with [seed] (a fresh random seed by default).
  void restart({int? seed}) {
    sim = PipHopSim(
      seed: seed ?? (sim.seed * 1103515245 + 12345) & 0x7fffffff,
      config: config,
    );
    effects.clear();
    _cameraX = sim.pipX;
    _paused = false;
    _hops = 0;
    _hudKey = 0;
    frame.value++;
    notifyListeners();
  }

  void advance(double dt) {
    if (_paused || dt <= 0) return;
    sim.advance(dt);
    for (final event in sim.takeEvents()) {
      _handle(event);
    }
    final target = sim.pipX;
    final gap = target - _cameraX;
    if (gap.abs() > 4) {
      // Ease back to the checkpoint after a splash.
      _cameraX += gap * math.min(1, dt * 7);
    } else {
      _cameraX = target;
    }
    effects.removeWhere((fx) => sim.clock - fx.clock > 1.2);
    frame.value++;

    final key = Object.hash(
      sim.hearts,
      sim.motesCollected,
      secondsLeft,
      sim.phase,
      _hops > 2,
    );
    if (key != _hudKey) {
      _hudKey = key;
      notifyListeners();
    }
  }

  void _handle(HopEvent event) {
    switch (event.type) {
      case HopEventType.hop:
        _hops++;
        _play(Sfx.hop);
      case HopEventType.mote:
        effects.add(HopFx(event.type, event.x, event.y, sim.clock));
        _play(Sfx.mote);
        haptics?.selection();
      case HopEventType.splash:
        effects.add(HopFx(event.type, event.x, event.y, sim.clock));
        _play(Sfx.splash);
        haptics?.medium();
      case HopEventType.land:
      case HopEventType.start:
      case HopEventType.respawn:
      case HopEventType.finish:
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
