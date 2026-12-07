import 'package:just_game_engine/just_game_engine.dart' as jge;

/// Number tweens for a scene's storyboard, stepped by the scene's own
/// `update`.
///
/// just_game_engine 2 removed its tween animations (`engine.animation`);
/// its effects count fixed ticks and work on entities, while the scenes
/// animate renderables directly, in seconds. A tween here works as 1.x's
/// did: each step adds to its clock, then sets the eased share of the way
/// from start to end. Nothing changes before the first step, and the last
/// step lands exactly on the end value before the tween is dropped.
class SceneTweens {
  final List<_Tween> _tweens = [];

  /// Tweens still running.
  int get length => _tweens.length;

  bool get isEmpty => _tweens.isEmpty;

  /// Moves from [start] to [end] over [duration] seconds, passing each
  /// step's value to [onUpdate].
  void add(
    double start,
    double end,
    double duration,
    void Function(double value) onUpdate, {
    jge.EasingFunction easing = jge.Easings.linear,
  }) => _tweens.add(_Tween(start, end, duration, onUpdate, easing));

  /// Steps every tween by [dt] seconds and drops the finished ones.
  void update(double dt) {
    if (_tweens.isEmpty) return;
    // A callback may add or clear tweens: step the ones running now.
    for (final tween in List.of(_tweens)) {
      tween.step(dt);
    }
    _tweens.removeWhere((tween) => tween.isComplete);
  }

  /// Stops every tween where it is.
  void clear() => _tweens.clear();
}

class _Tween {
  _Tween(this.start, this.end, this.duration, this.onUpdate, this.easing);

  final double start;
  final double end;
  final double duration;
  final void Function(double value) onUpdate;
  final jge.EasingFunction easing;

  double _time = 0;

  bool get isComplete => _time >= duration;

  void step(double dt) {
    if (isComplete) return;
    _time += dt;
    final t = duration <= 0 ? 1.0 : (_time / duration).clamp(0.0, 1.0);
    onUpdate(start + (end - start) * easing(t));
  }
}
