import 'dart:math' as math;

/// Steps of a breath, plus the lead-in and the end.
enum BreathPhase { ready, inhale, holdIn, exhale, holdOut, done }

/// Seconds for each step of one breath.
class BreathPattern {
  const BreathPattern({
    required this.inhale,
    required this.holdIn,
    required this.exhale,
    required this.holdOut,
  });

  /// Box breathing: 4 seconds in, hold, out, hold.
  static const BreathPattern box = BreathPattern(
    inhale: 4,
    holdIn: 4,
    exhale: 4,
    holdOut: 4,
  );

  /// The steps of one breath, in order.
  static const List<BreathPhase> steps = [
    BreathPhase.inhale,
    BreathPhase.holdIn,
    BreathPhase.exhale,
    BreathPhase.holdOut,
  ];

  final double inhale;
  final double holdIn;
  final double exhale;
  final double holdOut;

  double get cycleLength => inhale + holdIn + exhale + holdOut;

  double duration(BreathPhase phase) => switch (phase) {
    BreathPhase.inhale => inhale,
    BreathPhase.holdIn => holdIn,
    BreathPhase.exhale => exhale,
    BreathPhase.holdOut => holdOut,
    BreathPhase.ready || BreathPhase.done => 0,
  };
}

enum BreatheEventType { phase, finish }

/// A phase started (or the exercise finished).
class BreatheEvent {
  const BreatheEvent(this.type, this.phase, this.cycle);

  final BreatheEventType type;
  final BreathPhase phase;

  /// 1-based breath the phase belongs to.
  final int cycle;

  @override
  String toString() => 'BreatheEvent(${type.name}, ${phase.name}, $cycle)';
}

/// Guided breathing: a short lead-in, then [cycles] breaths of [pattern].
///
/// Holding the screen is guidance only: the pattern keeps going whatever
/// the user does, nothing can fail, and [syncedSeconds] just counts the
/// time the finger matched the breath (down while breathing in and holding,
/// up while breathing out and resting).
class BreatheSim {
  BreatheSim({
    this.pattern = BreathPattern.box,
    this.cycles = 6,
    this.leadIn = 3,
  }) : assert(cycles > 0),
       _boundaries = _buildBoundaries(pattern, cycles, leadIn);

  final BreathPattern pattern;
  final int cycles;

  /// Seconds of "Get ready" before the first breath.
  final double leadIn;

  /// Start time of every phase in order (after the lead-in), then the end.
  final List<double> _boundaries;

  double _elapsed = 0;
  int _index = -1;
  bool _holding = false;
  double _synced = 0;
  final List<BreatheEvent> _events = [];

  static List<double> _buildBoundaries(
    BreathPattern pattern,
    int cycles,
    double leadIn,
  ) {
    final out = <double>[];
    var t = leadIn;
    for (var c = 0; c < cycles; c++) {
      for (final step in BreathPattern.steps) {
        out.add(t);
        t += pattern.duration(step);
      }
    }
    out.add(t);
    return out;
  }

  /// Seconds since the start, lead-in included.
  double get elapsed => _elapsed;

  /// Length of the whole exercise, lead-in included.
  double get totalDuration => _boundaries.last;

  /// Seconds of breathing (lead-in excluded), for the play record.
  double get breathingSeconds =>
      (_elapsed - leadIn).clamp(0.0, cycles * pattern.cycleLength);

  int get durationSeconds => breathingSeconds.round();

  bool get isDone => _index >= _boundaries.length - 1;
  bool get holding => _holding;
  double get syncedSeconds => _synced;

  BreathPhase get phase {
    if (_index < 0) return BreathPhase.ready;
    if (isDone) return BreathPhase.done;
    return BreathPattern.steps[_index % BreathPattern.steps.length];
  }

  /// 1-based breath (0 during the lead-in, [cycles] when done).
  int get cycle {
    if (_index < 0) return 0;
    if (isDone) return cycles;
    return _index ~/ BreathPattern.steps.length + 1;
  }

  /// Breaths fully completed.
  int get completedCycles {
    if (_index < 0) return 0;
    if (isDone) return cycles;
    return _index ~/ BreathPattern.steps.length;
  }

  double get phaseDuration {
    if (_index < 0) return leadIn;
    if (isDone) return 0;
    return _boundaries[_index + 1] - _boundaries[_index];
  }

  double get phaseElapsed {
    if (_index < 0) return _elapsed;
    if (isDone) return 0;
    return _elapsed - _boundaries[_index];
  }

  /// 0..1 through the current phase (or the lead-in).
  double get phaseProgress {
    final d = phaseDuration;
    if (d <= 0) return isDone ? 1 : 0;
    return (phaseElapsed / d).clamp(0.0, 1.0);
  }

  /// The number to show: counts up 1..4 within a phase; counts down 3, 2, 1
  /// during the lead-in; 0 when done.
  int get count {
    if (_index < 0) return math.max(1, (leadIn - _elapsed).ceil());
    if (isDone) return 0;
    return math.min(phaseElapsed.floor() + 1, phaseDuration.ceil());
  }

  /// 0..1 through the current breath (the ring's progress arc).
  double get cycleProgress {
    if (_index < 0) return 0;
    if (isDone) return 1;
    final start = _boundaries[_index - _index % BreathPattern.steps.length];
    return ((_elapsed - start) / pattern.cycleLength).clamp(0.0, 1.0);
  }

  /// How full of air Pip is: 0 (empty) .. 1 (full), eased.
  double get fullness {
    final p = _ease(phaseProgress);
    return switch (phase) {
      BreathPhase.inhale => p,
      BreathPhase.holdIn => 1,
      BreathPhase.exhale => 1 - p,
      BreathPhase.holdOut || BreathPhase.ready || BreathPhase.done => 0,
    };
  }

  static double _ease(double t) => 0.5 - 0.5 * math.cos(math.pi * t);

  /// Whether a finger down right now matches the breath.
  bool get holdExpected =>
      phase == BreathPhase.inhale || phase == BreathPhase.holdIn;

  void press() => _holding = true;

  void release() => _holding = false;

  /// Advances by [dt] seconds, emitting an event for every phase started.
  void advance(double dt) {
    if (dt <= 0 || isDone) return;
    if (_index >= 0 && _holding == holdExpected) _synced += dt;
    _elapsed = math.min(_elapsed + dt, totalDuration);
    while (_index + 1 < _boundaries.length &&
        _elapsed >= _boundaries[_index + 1]) {
      _index++;
      if (isDone) {
        _events.add(
          BreatheEvent(BreatheEventType.finish, BreathPhase.done, cycles),
        );
      } else {
        _events.add(BreatheEvent(BreatheEventType.phase, phase, cycle));
      }
    }
  }

  /// Returns and clears the events since the last call.
  List<BreatheEvent> takeEvents() {
    if (_events.isEmpty) return const [];
    final out = List<BreatheEvent>.of(_events);
    _events.clear();
    return out;
  }
}
