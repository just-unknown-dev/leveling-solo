import 'dart:math' as math;
import 'dart:ui';

import 'package:just_game_engine/just_game_engine.dart' as jge;

/// Trauma-based screen shake on an engine's output camera, as
/// just_game_engine 1.x's `Camera.shake` worked.
///
/// just_game_engine 2 shakes only virtual cameras (through impulses), and a
/// virtual camera would take the output camera's position and zoom away
/// from the scenes, which place the camera themselves. So this nudges the
/// output camera directly: each update it takes back the last offset and
/// roll, lets the trauma decay, and applies a new, smaller one. The noise,
/// the falloff (trauma squared) and the decay are 1.x's.
///
/// Something must call [update] each engine update: `GameHost` does, before
/// the scene's update, as 1.x's camera task ran before it. (It is not an
/// update task of its own: the engine can't take a new task while it runs
/// its tasks, and a shake starts from inside a scene's update.)
///
/// Get an engine's shake with `engine.cameraShake`.
class CameraShake {
  CameraShake._(this._engine);

  static final Expando<CameraShake> _shakes = Expando<CameraShake>(
    'CameraShake',
  );

  /// The shake of [engine]'s output camera (one per engine).
  static CameraShake of(jge.Engine engine) =>
      _shakes[engine] ??= CameraShake._(engine);

  final jge.Engine _engine;

  /// Largest offset (world units per axis) at full trauma.
  double maxOffset = 20;

  /// Largest roll (radians) at full trauma.
  double maxAngle = 0.05;

  /// Trauma lost per second.
  double decayRate = 1;

  double _trauma = 0;
  double _time = 0;
  Offset _offset = Offset.zero;
  double _angle = 0;

  /// Current trauma, from 0 (still) to 1.
  double get trauma => _trauma;

  /// Adds [amount] (0..1) of trauma, up to 1.
  void addTrauma(double amount) {
    _trauma = (_trauma + amount).clamp(0.0, 1.0);
  }

  /// Shakes by about [intensity] world units, settling in about [duration]
  /// seconds.
  void shake(double intensity, double duration) {
    addTrauma((intensity / maxOffset).clamp(0.0, 1.0));
    if (duration > 0) decayRate = 1 / duration;
  }

  /// Moves the shake on by [dt] seconds.
  void update(double dt) {
    if (dt <= 0) return;
    if (_trauma > 0) {
      _trauma = (_trauma - decayRate * dt).clamp(0.0, 1.0);
      _time += dt;
    } else if (_offset == Offset.zero && _angle == 0) {
      return;
    }
    _apply();
  }

  /// Runs [read] against the camera as it stands without the shake, e.g. to
  /// turn a pointer into world coordinates.
  T steady<T>(T Function() read) {
    if (_offset == Offset.zero && _angle == 0) return read();
    final camera = _engine.camera.mainCamera;
    camera
      ..position -= _offset
      ..rotation -= _angle;
    try {
      return read();
    } finally {
      camera
        ..position += _offset
        ..rotation += _angle;
    }
  }

  /// Takes the shake off the camera and forgets it.
  void reset() {
    if (_engine.isInitialized) {
      _engine.camera.mainCamera
        ..position -= _offset
        ..rotation -= _angle;
    }
    _offset = Offset.zero;
    _angle = 0;
    _trauma = 0;
    _time = 0;
    decayRate = 1;
  }

  void _apply() {
    final falloff = _trauma * _trauma;
    final offset = _trauma <= 0
        ? Offset.zero
        : Offset(
            _noise(1, _time) * maxOffset * falloff,
            _noise(2, _time) * maxOffset * falloff,
          );
    final angle = _trauma <= 0 ? 0.0 : _noise(3, _time) * maxAngle * falloff;
    _engine.camera.mainCamera
      ..position += offset - _offset
      ..rotation += angle - _angle;
    _offset = offset;
    _angle = angle;
  }

  /// Deterministic multi-octave noise in [-1, 1].
  static double _noise(int seed, double t) =>
      math.sin(seed * 7919 + t * 3.7) * 0.5 +
      math.sin(seed * 1613 + t * 7.3) * 0.3 +
      math.sin(seed * 3167 + t * 11.1) * 0.2;
}

/// `engine.cameraShake`: the engine's [CameraShake].
extension CameraShakeOfEngine on jge.Engine {
  CameraShake get cameraShake => CameraShake.of(this);
}
