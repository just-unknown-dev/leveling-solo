import 'dart:math' as math;

/// Tuning of a Firefly Catch run. Distances are world units (the mockup's
/// pixel grid: the meadow is 195 units wide and Pip 24 units tall), times
/// are seconds.
///
/// x runs left to right across the field. y runs down from the canopy's
/// edge (y = 0), where things appear, to the jar's mouth
/// (y = [fallDistance]) and on to the grass ([groundY]), where Pip stands.
class FireflyConfig {
  const FireflyConfig({
    this.duration = 60,
    this.step = 1 / 120,
    this.width = 195,
    this.fallDistance = 200,
    this.groundDepth = 22,
    this.edgeMargin = 10,
    this.pipMaxSpeed = 110,
    this.pipGain = 9,
    this.pipResponse = 14,
    this.nudgeDistance = 28,
    this.bodyHalfWidth = 10,
    this.jarOffset = 20,
    this.jarHalfWidth = 7,
    this.catchAbove = 4,
    this.catchBelow = 10,
    this.startInterval = 1.2,
    this.endInterval = 0.5,
    this.firstSpawn = 0.3,
    this.fireflySpeed = 34,
    this.speedRamp = 0.4,
    this.goldenSpeedFactor = 1.7,
    this.puffSpeedFactor = 0.55,
    this.goldenChance = 1 / 12,
    this.puffFrom = 15,
    this.puffChance = 0.12,
    this.glowStreak = 5,
    this.glowCatches = 5,
    this.yawnTime = 2,
    this.yawnSpeedFactor = 0.5,
    this.finaleTime = 1.5,
    this.settleTime = 1.2,
  });

  /// Length of a run.
  final double duration;

  /// Fixed simulation step.
  final double step;

  /// Width of the field.
  final double width;

  /// From the canopy's edge (y = 0) down to the jar's mouth.
  final double fallDistance;

  /// From the jar's mouth down to the grass Pip stands on.
  final double groundDepth;

  /// Things appear at least this far from the field's sides.
  final double edgeMargin;

  /// Pip's top speed, and how it eases toward the finger: the wanted speed
  /// is the distance times [pipGain] (capped), approached at [pipResponse]
  /// per second.
  final double pipMaxSpeed;
  final double pipGain;
  final double pipResponse;

  /// How far a tap on one half of the screen moves Pip.
  final double nudgeDistance;

  /// Half the width of Pip's body; the jar's centre is [jarOffset] to the
  /// right of Pip's centre and [jarHalfWidth] wide on each side. A catch is
  /// anywhere from Pip's left side to the jar's right side.
  final double bodyHalfWidth;
  final double jarOffset;
  final double jarHalfWidth;

  /// Things are caught while they are this far above or below the jar's
  /// mouth; below that they are missed.
  final double catchAbove;
  final double catchBelow;

  /// Time between spawns at the start and at the end of the run.
  final double startInterval;
  final double endInterval;

  /// When the first thing appears after the run starts.
  final double firstSpawn;

  /// Fall speed of a firefly at the start; it rises by [speedRamp] (a
  /// fraction) over the run. Golden motes and puffs fall at their factor of
  /// it.
  final double fireflySpeed;
  final double speedRamp;
  final double goldenSpeedFactor;
  final double puffSpeedFactor;

  /// Share of spawns that are golden motes.
  final double goldenChance;

  /// Sleepy puffs appear from this second on, as this share of spawns.
  final double puffFrom;
  final double puffChance;

  /// Catches in a row that light the jar, and how many catches after that
  /// count double.
  final int glowStreak;
  final int glowCatches;

  /// A caught puff slows Pip to [yawnSpeedFactor] for [yawnTime] seconds.
  final double yawnTime;
  final double yawnSpeedFactor;

  /// The fireflies fly home for this long after time is up.
  final double finaleTime;

  /// A missed firefly glows in the grass this long before it is gone.
  final double settleTime;

  /// Where Pip's feet are.
  double get groundY => fallDistance + groundDepth;

  /// Pip's centre stays in here, so Pip and the jar stay on the field.
  double get minPipX => bodyHalfWidth;
  double get maxPipX => width - jarOffset - jarHalfWidth;
}

/// What falls from the canopy.
enum FireflyKind {
  /// +1, drifts down on a gentle zig-zag.
  firefly,

  /// +3, falls straight and faster.
  golden,

  /// Dandelion fluff: catching one makes Pip yawn.
  puff,
}

enum FallingState {
  falling,

  /// Past the jar, sinking to the grass.
  missed,

  /// Resting in the grass, fading.
  settled,
}

/// A firefly, golden mote or puff on its way down.
class FallingThing {
  FallingThing({
    required this.id,
    required this.kind,
    required this.x0,
    required this.amplitude,
    required this.frequency,
    required this.phase,
    required this.speed,
    required this.y,
  });

  final int id;
  final FireflyKind kind;

  /// Centre of the sway.
  final double x0;
  final double amplitude;

  /// Radians per second of the sway.
  final double frequency;
  final double phase;

  /// Fall speed in units per second (before [FireflySim.fallScale]).
  final double speed;

  double y;

  /// Seconds since it appeared (stops once it rests in the grass).
  double age = 0;
  FallingState state = FallingState.falling;

  /// Sim clock when it came to rest in the grass.
  double settledAt = 0;

  double get x => x0 + amplitude * math.sin(phase + age * frequency);

  /// Half its size, for catching.
  double get radius => switch (kind) {
    FireflyKind.firefly => 3,
    FireflyKind.golden => 4,
    FireflyKind.puff => 5,
  };
}

enum FireflyEventType {
  /// The first input started the run.
  start,

  /// A firefly or golden mote went into the jar ([FireflyEvent.points]).
  caught,

  /// Pip caught a sleepy puff and yawns.
  puff,

  /// A firefly or golden mote went past the jar.
  miss,

  /// The jar lights up: the next catches count double.
  glow,

  /// The double catches are used up.
  glowEnd,

  /// Time is up; the fireflies fly home.
  timeUp,

  /// The run is over.
  finish,
}

/// Something that happened during a step (for sounds, haptics, particles).
class FireflyEvent {
  const FireflyEvent(this.type, this.x, this.y, {this.kind, this.points = 0});

  final FireflyEventType type;
  final double x;
  final double y;
  final FireflyKind? kind;

  /// Points a catch scored (doubled while the jar glows).
  final int points;

  @override
  String toString() =>
      'FireflyEvent(${type.name}, ${x.toStringAsFixed(1)}, '
      '${y.toStringAsFixed(1)}${kind == null ? '' : ', ${kind!.name}'}'
      '${points == 0 ? '' : ', +$points'})';
}

enum FireflyPhase {
  /// Waiting for the first touch or key.
  ready,
  running,

  /// Time is up; the caught fireflies fly home.
  finale,
  over,
}

/// Firefly Catch: pure, deterministic game rules.
///
/// Fireflies (+1), golden motes (+3) and, from [FireflyConfig.puffFrom] on,
/// sleepy puffs drift down from the canopy; Pip glides along the grass and
/// catches them with its body and the jar beside it. Spawns come faster and
/// things fall faster over the run.
///
/// Nothing ends a run early: a missed firefly settles in the grass and
/// fades. [FireflyConfig.glowStreak] catches in a row light the jar, and
/// the next [FireflyConfig.glowCatches] catches count double. A missed
/// firefly or a caught puff ends the streak (an earned glow stays); a
/// caught puff also makes Pip yawn at half speed for a while. After
/// [FireflyConfig.duration] seconds the caught fireflies fly home for
/// [FireflyConfig.finaleTime] seconds and the run is over.
///
/// The same [seed], [fallScale] and inputs at the same steps give the same
/// run.
class FireflySim {
  FireflySim({this.seed = 1, this.config = const FireflyConfig()})
    : _rng = math.Random(seed) {
    reset();
  }

  final int seed;
  final FireflyConfig config;
  math.Random _rng;

  /// Multiplies every fall speed (0.8 when the user asked for less motion).
  double fallScale = 1;

  // --- Run state ---
  FireflyPhase _phase = FireflyPhase.ready;
  double _elapsed = 0;
  double _clock = 0;
  double _accumulator = 0;
  double _finaleElapsed = 0;
  int _steps = 0;
  int _score = 0;
  int _fireflies = 0;
  int _golden = 0;
  int _puffs = 0;
  int _misses = 0;
  int _streak = 0;
  int _bestStreak = 0;
  int _glowLeft = 0;
  double _yawnLeft = 0;

  // --- Pip ---
  double _x = 0;
  double _vx = 0;
  double? _target;
  int _direction = 0;

  // --- World ---
  final List<FallingThing> _things = [];
  int _nextId = 0;
  double _spawnIn = 0;
  final List<FireflyEvent> _events = [];

  FireflyPhase get phase => _phase;
  bool get started => _phase != FireflyPhase.ready;
  bool get running => _phase == FireflyPhase.running;
  bool get isOver => _phase == FireflyPhase.over;

  /// Run time so far (0 until the first input; stops at the duration).
  double get elapsed => _elapsed;

  /// Total simulated time, including waiting and the finale.
  double get clock => _clock;
  int get steps => _steps;
  double get timeLeft => math.max(0, config.duration - _elapsed);

  /// Whole seconds played, for the play record.
  int get durationSeconds => _elapsed.round();

  /// Points: fireflies, golden motes and glow doubles.
  int get score => _score;
  int get firefliesCaught => _fireflies;
  int get goldenCaught => _golden;

  /// Everything in the jar (fireflies and golden motes).
  int get caught => _fireflies + _golden;
  int get puffsCaught => _puffs;
  int get misses => _misses;

  /// Catches in a row toward the glow (0 while the jar glows).
  int get streak => _streak;
  int get bestStreak => _bestStreak;

  /// Catches left that count double.
  int get glowLeft => _glowLeft;
  bool get glowing => _glowLeft > 0;

  /// Seconds of yawning left.
  double get yawnLeft => _yawnLeft;
  bool get yawning => _yawnLeft > 0;

  double get pipX => _x;
  double get pipVx => _vx;

  /// Where Pip is heading (null: slowing to a stop).
  double? get target => _target;

  /// Held arrow key direction (-1, 0 or 1).
  int get direction => _direction;

  /// Seconds into the finale.
  double get finaleElapsed => _finaleElapsed;

  /// 0..1 through the finale (1 once over).
  double get finaleProgress => isOver
      ? 1
      : (_finaleElapsed / config.finaleTime).clamp(0.0, 1.0).toDouble();

  List<FallingThing> get things => List.unmodifiable(_things);

  /// Pip's top speed right now (halved while yawning).
  double get maxSpeed =>
      config.pipMaxSpeed * (yawning ? config.yawnSpeedFactor : 1);

  /// Share of the run done (0..1).
  double get progress => (_elapsed / config.duration).clamp(0.0, 1.0);

  /// Seconds between spawns right now.
  double get spawnInterval =>
      config.startInterval +
      (config.endInterval - config.startInterval) * progress;

  /// Multiplier on fall speeds for things spawning now (1 at the start,
  /// 1 + [FireflyConfig.speedRamp] at the end).
  double get fallSpeedFactor => 1 + config.speedRamp * progress;

  /// Left and right edges of the catch area (Pip's body and the jar).
  double get catchLeft => _x - config.bodyHalfWidth;
  double get catchRight => _x + config.jarOffset + config.jarHalfWidth;

  /// Starts over with the same seed.
  void reset() {
    _rng = math.Random(seed);
    _phase = FireflyPhase.ready;
    _elapsed = 0;
    _clock = 0;
    _accumulator = 0;
    _finaleElapsed = 0;
    _steps = 0;
    _score = 0;
    _fireflies = 0;
    _golden = 0;
    _puffs = 0;
    _misses = 0;
    _streak = 0;
    _bestStreak = 0;
    _glowLeft = 0;
    _yawnLeft = 0;
    // The catch area (Pip and the jar) starts centred on the field.
    _x =
        (config.width -
            config.jarOffset -
            config.jarHalfWidth +
            config.bodyHalfWidth) /
        2;
    _x = _x.clamp(config.minPipX, config.maxPipX);
    _vx = 0;
    _target = null;
    _direction = 0;
    _things.clear();
    _nextId = 0;
    _spawnIn = config.firstSpawn;
    _events.clear();
  }

  /// Starts the run (the first input does this too).
  void start() {
    if (_phase != FireflyPhase.ready) return;
    _phase = FireflyPhase.running;
    _events.add(FireflyEvent(FireflyEventType.start, _x, config.groundY));
  }

  bool get _acceptsInput =>
      _phase == FireflyPhase.ready || _phase == FireflyPhase.running;

  /// Pip glides toward [x] (Pip's centre; clamped to the field); null lets
  /// Pip slow to a stop.
  void setTarget(double? x) {
    if (!_acceptsInput) return;
    start();
    _target = x?.clamp(config.minPipX, config.maxPipX).toDouble();
  }

  /// Moves Pip one step left (-1) or right (1).
  void nudge(int dir) {
    if (!_acceptsInput || dir == 0) return;
    start();
    _direction = 0;
    final from = _target ?? _x;
    _target = (from + dir.sign * config.nudgeDistance)
        .clamp(config.minPipX, config.maxPipX)
        .toDouble();
  }

  /// Glides at top speed while an arrow key is held (-1 or 1); 0 stops.
  void setDirection(int dir) {
    if (!_acceptsInput) return;
    if (dir != 0) {
      start();
      _target = null;
    } else if (_direction != 0) {
      _target = null;
    }
    _direction = dir.sign;
  }

  /// Advances by [dt] seconds in fixed steps (at most a quarter second at a
  /// time, so a long frame does not fast-forward the run).
  void advance(double dt) {
    if (dt <= 0) return;
    _accumulator += math.min(dt, 0.25);
    while (_accumulator >= config.step) {
      _accumulator -= config.step;
      step();
    }
  }

  /// Returns and clears the events since the last call.
  List<FireflyEvent> takeEvents() {
    if (_events.isEmpty) return const [];
    final out = List<FireflyEvent>.of(_events);
    _events.clear();
    return out;
  }

  /// One fixed step.
  void step() {
    if (_phase == FireflyPhase.over) return;
    final h = config.step;
    _steps++;
    _clock += h;

    switch (_phase) {
      case FireflyPhase.ready:
      case FireflyPhase.over:
        return;
      case FireflyPhase.finale:
        _finaleElapsed += h;
        _moveThings(h, catching: false);
        if (_finaleElapsed >= config.finaleTime) {
          _phase = FireflyPhase.over;
          _events.add(
            FireflyEvent(FireflyEventType.finish, _x, config.groundY),
          );
        }
        return;
      case FireflyPhase.running:
        break;
    }

    _elapsed += h;
    if (_elapsed >= config.duration - 1e-9) {
      _elapsed = config.duration;
      _timeUp();
      return;
    }

    if (_yawnLeft > 0) _yawnLeft = math.max(0, _yawnLeft - h);
    _movePip(h);
    _moveThings(h, catching: true);
    _spawnIn -= h;
    if (_spawnIn <= 0) {
      _spawn();
      _spawnIn += spawnInterval;
    }
  }

  void _movePip(double h) {
    final c = config;
    final top = maxSpeed;
    double wanted;
    if (_direction != 0) {
      wanted = _direction * top;
    } else if (_target != null) {
      wanted = ((_target! - _x) * c.pipGain).clamp(-top, top).toDouble();
    } else {
      wanted = 0;
    }
    _vx += (wanted - _vx) * math.min(1, c.pipResponse * h);
    _vx = _vx.clamp(-top, top).toDouble();
    _x += _vx * h;
    if (_x <= c.minPipX || _x >= c.maxPipX) {
      _x = _x.clamp(c.minPipX, c.maxPipX).toDouble();
      _vx = 0;
    }
    final target = _target;
    if (target != null && (target - _x).abs() < 0.05 && _vx.abs() < 1) {
      _x = target;
      _vx = 0;
    }
  }

  void _moveThings(double h, {required bool catching}) {
    final c = config;
    final mouth = c.fallDistance;
    final rest = c.groundY + 3;
    final left = catchLeft;
    final right = catchRight;
    final caught = <FallingThing>[];
    for (final t in _things) {
      switch (t.state) {
        case FallingState.falling:
          if (!catching) continue; // Frozen while they fade in the finale.
          t.age += h;
          t.y += t.speed * fallScale * h;
          if (t.y >= mouth - c.catchAbove && t.y <= mouth + c.catchBelow) {
            final r = t.radius;
            final x = t.x;
            if (x + r >= left && x - r <= right) {
              caught.add(t);
              continue;
            }
          }
          if (t.y > mouth + c.catchBelow) {
            t.state = FallingState.missed;
            _missed(t);
          }
        case FallingState.missed:
          t.age += h;
          // Sinks gently into the grass.
          t.y += math.max(16, t.speed * 0.5) * h;
          if (t.y >= rest) {
            t.y = rest;
            t.state = FallingState.settled;
            t.settledAt = _clock;
          }
        case FallingState.settled:
          break;
      }
    }
    for (final t in caught) {
      _things.remove(t);
      _catch(t);
    }
    _things.removeWhere(
      (t) =>
          t.state == FallingState.settled &&
          _clock - t.settledAt >= c.settleTime,
    );
  }

  void _catch(FallingThing t) {
    final c = config;
    if (t.kind == FireflyKind.puff) {
      _puffs++;
      _yawnLeft = c.yawnTime;
      _streak = 0;
      _events.add(
        FireflyEvent(FireflyEventType.puff, t.x, t.y, kind: FireflyKind.puff),
      );
      return;
    }
    final base = t.kind == FireflyKind.golden ? 3 : 1;
    final doubled = _glowLeft > 0;
    final points = doubled ? base * 2 : base;
    _score += points;
    if (t.kind == FireflyKind.golden) {
      _golden++;
    } else {
      _fireflies++;
    }
    _events.add(
      FireflyEvent(
        FireflyEventType.caught,
        t.x,
        t.y,
        kind: t.kind,
        points: points,
      ),
    );
    if (doubled) {
      _glowLeft--;
      if (_glowLeft == 0) {
        _events.add(FireflyEvent(FireflyEventType.glowEnd, t.x, t.y));
      }
    } else {
      _streak++;
      _bestStreak = math.max(_bestStreak, _streak);
      if (_streak >= c.glowStreak) {
        _streak = 0;
        _glowLeft = c.glowCatches;
        _events.add(FireflyEvent(FireflyEventType.glow, t.x, t.y));
      }
    }
  }

  void _missed(FallingThing t) {
    // A puff drifting past is fine, and a missed golden mote was a bonus
    // anyway; only a missed firefly ends the streak.
    if (t.kind == FireflyKind.puff) return;
    _misses++;
    if (t.kind == FireflyKind.firefly) _streak = 0;
    _events.add(FireflyEvent(FireflyEventType.miss, t.x, t.y, kind: t.kind));
  }

  void _timeUp() {
    _phase = FireflyPhase.finale;
    _finaleElapsed = 0;
    _target = null;
    _direction = 0;
    _vx = 0;
    _yawnLeft = 0;
    _events.add(FireflyEvent(FireflyEventType.timeUp, _x, config.groundY));
  }

  /// Places a [kind] falling straight down at [x] (for tests and tools; it
  /// does not touch the random sequence).
  FallingThing drop(FireflyKind kind, {required double x, double y = 0}) {
    final factor = switch (kind) {
      FireflyKind.firefly => 1.0,
      FireflyKind.golden => config.goldenSpeedFactor,
      FireflyKind.puff => config.puffSpeedFactor,
    };
    final thing = FallingThing(
      id: _nextId++,
      kind: kind,
      x0: x,
      amplitude: 0,
      frequency: 0,
      phase: 0,
      speed: config.fireflySpeed * factor * fallSpeedFactor,
      y: y,
    );
    _things.add(thing);
    return thing;
  }

  /// Adds the next firefly, golden mote or puff at the canopy's edge.
  void _spawn() {
    final c = config;
    // Every spawn draws the same numbers in the same order.
    final kindRoll = _rng.nextDouble();
    final xRoll = _rng.nextDouble();
    final ampRoll = _rng.nextDouble();
    final freqRoll = _rng.nextDouble();
    final phaseRoll = _rng.nextDouble();
    final speedRoll = _rng.nextDouble();

    final FireflyKind kind;
    if (kindRoll < c.goldenChance) {
      kind = FireflyKind.golden;
    } else if (_elapsed >= c.puffFrom &&
        kindRoll < c.goldenChance + c.puffChance) {
      kind = FireflyKind.puff;
    } else {
      kind = FireflyKind.firefly;
    }
    final (amplitude, frequency, factor) = switch (kind) {
      FireflyKind.firefly => (5 + ampRoll * 7, 1.4 + freqRoll * 1.0, 1.0),
      FireflyKind.golden => (0.0, 0.0, c.goldenSpeedFactor),
      FireflyKind.puff => (
        10 + ampRoll * 6,
        0.8 + freqRoll * 0.4,
        c.puffSpeedFactor,
      ),
    };
    final inset = c.edgeMargin + amplitude;
    final x0 = inset + xRoll * math.max(0, c.width - 2 * inset);
    final speed =
        c.fireflySpeed * factor * fallSpeedFactor * (0.9 + 0.2 * speedRoll);
    _things.add(
      FallingThing(
        id: _nextId++,
        kind: kind,
        x0: x0,
        amplitude: amplitude,
        frequency: frequency,
        phase: phaseRoll * 2 * math.pi,
        speed: speed,
        y: 0,
      ),
    );
  }
}
