import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import 'breathe_sim.dart';

/// One breathing exercise as the screen, the engine scene and the Flutter
/// fallback share it: the [sim], sounds and haptics at each step.
///
/// The screen advances it from one ticker. Listeners hear about changes to
/// what the text shows (phase, count, breath, holding); [frame] ticks on
/// every advance for the ring and Pip.
class BreatheSession extends ChangeNotifier {
  BreatheSession({this.sfx, this.haptics, BreatheSim? sim})
    : sim = sim ?? BreatheSim();

  final SfxService? sfx;
  final HapticsService? haptics;
  BreatheSim sim;

  final ValueNotifier<int> frame = ValueNotifier<int>(0);

  bool _paused = false;
  int _textKey = 0;

  bool get paused => _paused;

  set paused(bool value) {
    if (_paused == value) return;
    _paused = value;
    notifyListeners();
  }

  void press() {
    sim.press();
    _notifyIfChanged();
  }

  void release() {
    sim.release();
    _notifyIfChanged();
  }

  void restart() {
    sim = BreatheSim(
      pattern: sim.pattern,
      cycles: sim.cycles,
      leadIn: sim.leadIn,
    );
    _paused = false;
    _textKey = 0;
    frame.value++;
    notifyListeners();
  }

  void advance(double dt) {
    if (_paused || dt <= 0) return;
    sim.advance(dt);
    for (final event in sim.takeEvents()) {
      if (event.type != BreatheEventType.phase) continue;
      switch (event.phase) {
        case BreathPhase.inhale:
          _play(Sfx.breatheIn);
          haptics?.selection();
        case BreathPhase.exhale:
          _play(Sfx.breatheOut);
          haptics?.selection();
        default:
          break;
      }
    }
    frame.value++;
    _notifyIfChanged();
  }

  void _notifyIfChanged() {
    final key = Object.hash(sim.phase, sim.count, sim.cycle, sim.holding);
    if (key == _textKey) return;
    _textKey = key;
    notifyListeners();
  }

  void _play(Sfx sound) {
    final played = sfx?.play(sound);
    if (played != null) unawaited(played);
  }

  @override
  void dispose() {
    frame.dispose();
    super.dispose();
  }
}
