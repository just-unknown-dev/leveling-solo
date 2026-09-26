import 'dart:math' as math;

/// Tuning of a Pip Hop run. Distances are world units (the mockup's pixel
/// grid: Pip is drawn 32 units wide, its body about 28×24), times are
/// seconds, y points up and the water surface is at y = 0.
class HopConfig {
  const HopConfig({
    this.duration = 60,
    this.hearts = 3,
    this.step = 1 / 120,
    this.gravity = 520,
    this.hopSpeed = 150,
    this.holdLift = 380,
    this.maxHold = 0.35,
    this.startSpeed = 58,
    this.endSpeed = 108,
    this.coyoteTime = 0.08,
    this.bufferTime = 0.12,
    this.respawnDelay = 0.9,
    this.sinkDepth = 10,
    this.footHalfWidth = 5,
    this.bodyHalfWidth = 11,
    this.bodyHeight = 24,
    this.moteRadius = 5,
    this.lookAhead = 640,
    this.keepBehind = 320,
  });

  /// Length of a run.
  final double duration;
  final int hearts;

  /// Fixed simulation step.
  final double step;
  final double gravity;

  /// Upward speed of every hop.
  final double hopSpeed;

  /// Extra upward acceleration while the hop is held (up to [maxHold]).
  final double holdLift;
  final double maxHold;

  /// Forward speed at the start and at the end of the run.
  final double startSpeed;
  final double endSpeed;

  /// A hop still works this long after walking off a pad.
  final double coyoteTime;

  /// A press this long before landing hops on landing.
  final double bufferTime;

  /// Pause after falling in before the run continues.
  final double respawnDelay;

  /// How deep Pip sinks before it counts as a splash.
  final double sinkDepth;
  final double footHalfWidth;
  final double bodyHalfWidth;
  final double bodyHeight;
  final double moteRadius;

  /// Pads are generated this far ahead of Pip and kept this far behind.
  final double lookAhead;
  final double keepBehind;

  /// Seconds in the air of a tapped hop.
  double get tapAirTime => 2 * hopSpeed / gravity;
}

/// A lily pad: solid ground between [left] and [right] at y = 0.
class LilyPad {
  const LilyPad({required this.id, required this.left, required this.width});

  final int id;
  final double left;
  final double width;

  double get right => left + width;
  double get centre => left + width / 2;

  bool supports(double x, double halfWidth) =>
      x + halfWidth >= left && x - halfWidth <= right;
}

/// A mote floating over the pond.
class HopMote {
  HopMote({required this.id, required this.x, required this.y});

  final int id;
  final double x;
  final double y;
  bool collected = false;
}

enum HopEventType { start, hop, land, mote, splash, respawn, finish }

/// Something that happened during a step (for sounds, haptics, particles).
class HopEvent {
  const HopEvent(this.type, this.x, this.y);

  final HopEventType type;
  final double x;
  final double y;

  @override
  String toString() =>
      'HopEvent(${type.name}, ${x.toStringAsFixed(1)}, ${y.toStringAsFixed(1)})';
}

enum HopPhase {
  /// Waiting for the first tap.
  ready,
  running,

  /// Back on the last pad after a splash; the run resumes shortly.
  respawning,
  over,
}

enum HopEndReason { time, hearts }

/// Pip Hop: pure, deterministic game rules.
///
/// Pip moves forward at a speed that rises over the run; lily pads are
/// solid, water is not. A tap is a small hop; holding keeps lifting for up
/// to [HopConfig.maxHold] for a higher, longer hop. Falling in costs a
/// heart and puts Pip back on the last pad it landed on. The run ends after
/// [HopConfig.duration] seconds or when the hearts run out.
///
/// The same [seed] and the same inputs at the same steps give the same run.
/// Score = motes collected + pads landed.
class PipHopSim {
  PipHopSim({this.seed = 1, this.config = const HopConfig()})
    : _rng = math.Random(seed) {
    reset();
  }

  final int seed;
  final HopConfig config;
  math.Random _rng;

  static const double _landTolerance = 3;

  // --- Run state ---
  HopPhase _phase = HopPhase.ready;
  HopEndReason? _endReason;
  double _elapsed = 0;
  double _clock = 0;
  double _accumulator = 0;
  int _steps = 0;
  int _hearts = 0;
  int _motes = 0;
  int _padsLanded = 0;

  // --- Pip ---
  double _x = 0;
  double _y = 0;
  double _vy = 0;
  bool _grounded = true;
  bool _holding = false;
  bool _lifting = false;
  double _holdTime = 0;
  double _coyote = 0;
  double _buffer = 0;
  double _respawnTimer = 0;
  double _sinceLand = 1;
  double _takeoffX = 0;
  LilyPad? _standingOn;
  late LilyPad _checkpoint;
  int _lastLandedId = -1;

  // --- World ---
  final List<LilyPad> _pads = [];
  final List<HopMote> _moteList = [];
  int _nextPadId = 0;
  int _nextMoteId = 0;
  final List<HopEvent> _events = [];

  HopPhase get phase => _phase;
  HopEndReason? get endReason => _endReason;
  bool get isOver => _phase == HopPhase.over;
  bool get started => _phase != HopPhase.ready;

  /// Run time so far (0 until the first tap).
  double get elapsed => _elapsed;

  /// Total simulated time, including waiting for the first tap.
  double get clock => _clock;
  int get steps => _steps;
  double get timeLeft => math.max(0, config.duration - _elapsed);

  /// Whole seconds played, for the play record.
  int get durationSeconds => _elapsed.round();

  int get hearts => _hearts;
  int get motesCollected => _motes;
  int get padsLanded => _padsLanded;
  int get score => _motes + _padsLanded;

  double get pipX => _x;
  double get pipY => _y;
  double get pipVy => _vy;
  bool get grounded => _grounded;
  bool get holding => _holding;

  /// Seconds since the last landing (for the squash).
  double get sinceLand => _sinceLand;

  /// Where the current hop started (x), while airborne.
  double get takeoffX => _takeoffX;

  /// The pad Pip respawns on.
  LilyPad get checkpoint => _checkpoint;
  LilyPad? get standingOn => _standingOn;

  List<LilyPad> get pads => List.unmodifiable(_pads);
  List<HopMote> get motes => List.unmodifiable(_moteList);

  /// Forward speed right now.
  double get speed {
    final t = (_elapsed / config.duration).clamp(0.0, 1.0);
    return config.startSpeed + (config.endSpeed - config.startSpeed) * t;
  }

  /// Squash and stretch for drawing Pip: (scaleX, scaleY).
  (double, double) get pipScale {
    if (!_grounded) {
      final s = (_vy / config.hopSpeed).clamp(-1.0, 1.0);
      final sy = 1 + 0.14 * s.abs();
      return (1 / math.sqrt(sy), sy);
    }
    if (_sinceLand < 0.14) {
      final k = 1 - _sinceLand / 0.14;
      return (1 + 0.2 * k, 1 - 0.18 * k);
    }
    return (1, 1);
  }

  /// Starts over with the same seed.
  void reset() {
    _rng = math.Random(seed);
    _phase = HopPhase.ready;
    _endReason = null;
    _elapsed = 0;
    _clock = 0;
    _accumulator = 0;
    _steps = 0;
    _hearts = config.hearts;
    _motes = 0;
    _padsLanded = 0;
    _pads.clear();
    _moteList.clear();
    _events.clear();
    _nextPadId = 0;
    _nextMoteId = 0;
    final first = LilyPad(id: _nextPadId++, left: -40, width: 72);
    _pads.add(first);
    _checkpoint = first;
    _standingOn = first;
    _lastLandedId = first.id;
    _x = 0;
    _y = 0;
    _vy = 0;
    _grounded = true;
    _holding = false;
    _lifting = false;
    _holdTime = 0;
    _coyote = 0;
    _buffer = 0;
    _respawnTimer = 0;
    _sinceLand = 1;
    _takeoffX = 0;
    _generate();
  }

  /// Finger down: hop (or queue a hop until landing).
  void press() {
    if (_phase == HopPhase.over) return;
    _holding = true;
    _buffer = config.bufferTime;
  }

  /// Finger up: stops lifting.
  void release() {
    _holding = false;
    _lifting = false;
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
  List<HopEvent> takeEvents() {
    if (_events.isEmpty) return const [];
    final out = List<HopEvent>.of(_events);
    _events.clear();
    return out;
  }

  /// One fixed step.
  void step() {
    if (_phase == HopPhase.over) return;
    final h = config.step;
    _steps++;
    _clock += h;
    _sinceLand += h;

    if (_phase == HopPhase.ready) {
      if (_buffer > 0) {
        _phase = HopPhase.running;
        _events.add(HopEvent(HopEventType.start, _x, _y));
        _hop();
      }
      return;
    }

    _elapsed += h;
    if (_elapsed >= config.duration) {
      _elapsed = config.duration;
      _finish(HopEndReason.time);
      return;
    }

    if (_phase == HopPhase.respawning) {
      _respawnTimer -= h;
      if (_buffer > 0 || _respawnTimer <= 0) {
        _phase = HopPhase.running;
        if (_buffer > 0) _hop();
      }
      return;
    }

    _x += speed * h;
    if (_buffer > 0) _buffer -= h;
    if (_coyote > 0) _coyote -= h;

    if (_buffer > 0 && (_grounded || _coyote > 0)) _hop();

    if (_grounded) {
      final pad = _padUnder(_x);
      if (pad == null) {
        // Walked off the edge.
        _grounded = false;
        _standingOn = null;
        _coyote = config.coyoteTime;
        _vy = 0;
        _takeoffX = _x;
      } else {
        _standingOn = pad;
      }
    } else {
      var accel = -config.gravity;
      if (_lifting && _holding && _holdTime < config.maxHold && _vy > 0) {
        accel += config.holdLift;
        _holdTime += h;
      } else {
        _lifting = false;
      }
      final before = _y;
      _vy += accel * h;
      _y += _vy * h;
      // A little below the surface still counts, so stepping across a
      // narrow gap onto the next pad does not end in the water.
      if (_vy <= 0 && before >= -_landTolerance && _y <= 0) {
        final pad = _padUnder(_x);
        if (pad != null) _land(pad);
      }
      if (!_grounded && _y < -config.sinkDepth) _splash();
    }

    _collectMotes();
    _generate();
    _prune();
  }

  void _hop() {
    _vy = config.hopSpeed;
    _grounded = false;
    _standingOn = null;
    _coyote = 0;
    _buffer = 0;
    _holdTime = 0;
    _lifting = _holding;
    _takeoffX = _x;
    _events.add(HopEvent(HopEventType.hop, _x, _y));
  }

  void _land(LilyPad pad) {
    _y = 0;
    _vy = 0;
    _grounded = true;
    _lifting = false;
    _standingOn = pad;
    _sinceLand = 0;
    _checkpoint = pad;
    if (pad.id != _lastLandedId) {
      _padsLanded++;
      _lastLandedId = pad.id;
    }
    _events.add(HopEvent(HopEventType.land, _x, 0));
  }

  void _splash() {
    _hearts--;
    _events.add(HopEvent(HopEventType.splash, _x, 0));
    if (_hearts <= 0) {
      _hearts = 0;
      _finish(HopEndReason.hearts);
      return;
    }
    final pad = _checkpoint;
    _x = pad.left + math.min(10, pad.width / 2);
    _y = 0;
    _vy = 0;
    _grounded = true;
    _lifting = false;
    _standingOn = pad;
    _buffer = 0;
    _coyote = 0;
    _sinceLand = 1;
    _phase = HopPhase.respawning;
    _respawnTimer = config.respawnDelay;
    _events.add(HopEvent(HopEventType.respawn, _x, 0));
  }

  void _finish(HopEndReason reason) {
    _phase = HopPhase.over;
    _endReason = reason;
    _holding = false;
    _lifting = false;
    _events.add(HopEvent(HopEventType.finish, _x, _y));
  }

  LilyPad? _padUnder(double x) {
    for (final pad in _pads) {
      if (pad.supports(x, config.footHalfWidth)) return pad;
    }
    return null;
  }

  void _collectMotes() {
    final r = config.moteRadius;
    final halfW = config.bodyHalfWidth;
    final bodyTop = _y + config.bodyHeight;
    for (final m in _moteList) {
      if (m.collected) continue;
      if ((m.x - _x).abs() > halfW + r) continue;
      if (m.y + r < _y || m.y - r > bodyTop) continue;
      m.collected = true;
      _motes++;
      _events.add(HopEvent(HopEventType.mote, m.x, m.y));
    }
  }

  /// Adds pads and motes up to [HopConfig.lookAhead] ahead of Pip. Each gap
  /// can be cleared by a held hop, and each pad pair is long enough that a
  /// tapped hop at top speed can still land on the second pad.
  void _generate() {
    final c = config;
    final minTapReach = c.endSpeed * c.tapAirTime * 1.1;
    while (_pads.last.right < _x + c.lookAhead) {
      final prev = _pads.last;
      final aheadTime =
          _elapsed + math.max(0, prev.right - _x) / math.max(1, speed);
      final t = (aheadTime / c.duration).clamp(0.0, 1.0);
      final v = c.startSpeed + (c.endSpeed - c.startSpeed) * t;
      // A held hop flies about one second; keep gaps well inside that.
      final maxGap = math.max(16, v * 0.72);
      final minGap = 12 + 10 * t;
      final gap = minGap + _rng.nextDouble() * (maxGap - minGap);
      var width = 24 + _rng.nextDouble() * (22 - 8 * t);
      if (prev.width + gap + width < minTapReach) {
        width = minTapReach - prev.width - gap;
      }
      final pad = LilyPad(
        id: _nextPadId++,
        left: prev.right + gap,
        width: width.roundToDouble(),
      );
      _pads.add(pad);

      // A mote over most gaps: low over short gaps, high over long ones.
      if (_rng.nextDouble() < 0.75) {
        final long = gap > v * c.tapAirTime * 0.7;
        final height = long
            ? 30 + _rng.nextDouble() * 16
            : 14 + _rng.nextDouble() * 8;
        _moteList.add(
          HopMote(
            id: _nextMoteId++,
            x: (prev.right + gap / 2).roundToDouble(),
            y: height.roundToDouble(),
          ),
        );
      }
      // Now and then one resting just over a pad.
      if (_rng.nextDouble() < 0.2) {
        _moteList.add(
          HopMote(id: _nextMoteId++, x: pad.centre.roundToDouble(), y: 12),
        );
      }
    }
  }

  void _prune() {
    final limit = _x - config.keepBehind;
    _pads.removeWhere((p) => p.right < limit && p.id != _checkpoint.id);
    _moteList.removeWhere((m) => m.x < limit);
  }
}
