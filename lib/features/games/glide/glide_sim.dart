import 'dart:math' as math;

/// Tuning of a Leaf Glide run. Distances are world units (the mockup's
/// pixel grid: the leaf is 40 units wide and Pip 24 units tall), times are
/// seconds.
///
/// x runs along the course: the leaf is at x = [LeafGlideSim.distance],
/// which is 0 when the run starts. y runs down from the canopy's edge
/// (y = 0, a soft ceiling) to the grass (y = [playHeight]). The rider's y is
/// the leaf's centre line; Pip stands on the leaf, above it.
class GlideConfig {
  const GlideConfig({
    this.duration = 60,
    this.hearts = 3,
    this.step = 1 / 120,
    this.playHeight = 240,
    this.gravity = 240,
    this.lift = 95,
    this.maxFall = 70,
    this.startSpeed = 60,
    this.speedRamp = 0.25,
    this.startInterval = 2.4,
    this.endInterval = 1.8,
    this.startGap = 0.46,
    this.endGap = 0.34,
    this.maxCentreStep = 0.3,
    this.edgeMargin = 24,
    this.firstPair = 190,
    this.dewChance = 0.5,
    this.dewOffset = 0.18,
    this.dewRadius = 4,
    this.graceTime = 1.5,
    this.recoverTime = 0.6,
    this.finaleTime = 1.2,
    this.leafHalfWidth = 16,
    this.leafHalfHeight = 3,
    this.pipHalfWidth = 8,
    this.pipHeight = 18,
    this.pipLift = 3,
    this.trunkHalfWidth = 5,
    this.clusterHalfWidth = 10,
    this.clusterDepth = 12,
    this.safeLookAhead = 150,
    this.lookAhead = 480,
    this.keepBehind = 240,
    this.bobHeight = 3,
    this.pileHeight = 9,
  });

  /// Length of a run.
  final double duration;
  final int hearts;

  /// Fixed simulation step.
  final double step;

  /// From the canopy's edge (the soft ceiling) down to the grass.
  final double playHeight;

  /// Gentle gravity, and the low terminal fall speed that makes the leaf
  /// feel floaty.
  final double gravity;
  final double maxFall;

  /// A tap (a gust) sets the upward speed to this; it is also the fastest
  /// the leaf ever rises, so taps never stack.
  final double lift;

  /// Scroll speed at the start; it rises by [speedRamp] (a fraction) over
  /// the run.
  final double startSpeed;
  final double speedRamp;

  /// Seconds between branch pairs at the start and at the end of the run.
  final double startInterval;
  final double endInterval;

  /// Gap between the branches as a share of [playHeight], at the start and
  /// at the end of the run.
  final double startGap;
  final double endGap;

  /// Consecutive gap centres differ by at most this share of [playHeight].
  final double maxCentreStep;

  /// Every branch reaches at least this far into the play area.
  final double edgeMargin;

  /// Where the first branch pair stands (about three seconds in).
  final double firstPair;

  /// Share of gaps holding a dew drop, and how far off the gap's centre it
  /// sits (as a share of the gap).
  final double dewChance;
  final double dewOffset;
  final double dewRadius;

  /// After a hit, collisions are off for [graceTime]; for the first
  /// [recoverTime] of it the leaf flutters back to a safe height.
  final double graceTime;
  final double recoverTime;

  /// At time up the leaf drifts down onto a pile of leaves for this long.
  final double finaleTime;

  /// The leaf's hitbox around its centre (a little inside the art).
  final double leafHalfWidth;
  final double leafHalfHeight;

  /// Pip's hitbox: [pipHeight] tall with its feet [pipLift] above the
  /// leaf's centre line.
  final double pipHalfWidth;
  final double pipHeight;
  final double pipLift;

  /// A branch's hitbox: the trunk, and the leaf cluster at its tip
  /// ([clusterDepth] deep) that edges the gap.
  final double trunkHalfWidth;
  final double clusterHalfWidth;
  final double clusterDepth;

  /// After a hit, the safe height lines up with a gap this close ahead.
  final double safeLookAhead;

  /// Branches are generated this far ahead of the leaf and kept this far
  /// behind.
  final double lookAhead;
  final double keepBehind;

  /// The leaf bobs this much while waiting for the first tap.
  final double bobHeight;

  /// Height of the pile of leaves the finale ends on.
  final double pileHeight;

  /// Scroll speed at the end of the run.
  double get endSpeed => startSpeed * (1 + speedRamp);

  /// Highest the leaf goes: Pip's head touches the canopy's edge.
  double get minY => pipLift + pipHeight;

  /// Lowest the leaf goes before it touches the grass.
  double get floorY => playHeight - leafHalfHeight;

  /// Where the leaf rests on the pile after the finale.
  double get restY => playHeight - pileHeight - leafHalfHeight + 1;

  /// The leaf's height when a run starts.
  double get startY => playHeight / 2;

  /// Largest difference between consecutive gap centres.
  double get maxStep => maxCentreStep * playHeight;
}

/// A branch reaching down from the canopy and one reaching up from the
/// undergrowth, with a gap between their tips at [x].
class BranchPair {
  BranchPair({
    required this.id,
    required this.x,
    required this.gapTop,
    required this.gapBottom,
    this.dewY,
    this.variant = 0,
  });

  final int id;

  /// Centre of both branches along the course.
  final double x;

  /// Bottom of the upper branch's tip and top of the lower one's.
  final double gapTop;
  final double gapBottom;

  /// A dew drop in the gap (at [x]), or null.
  final double? dewY;

  /// Picks the look of the side twigs (0..3).
  final int variant;

  /// The leaf is past the pair.
  bool passed = false;

  /// The leaf touched a branch of the pair (it no longer scores).
  bool touched = false;

  /// The dew drop was collected.
  bool dewTaken = false;

  double get gap => gapBottom - gapTop;
  double get centre => (gapTop + gapBottom) / 2;
  bool get hasDew => dewY != null;
}

enum GlideEventType {
  /// The first tap started the run.
  start,

  /// A tap: a soft gust lifts the leaf.
  gust,

  /// The leaf floated through a gap (+1), at the leaf's position.
  gap,

  /// A dew drop was collected (+1).
  dew,

  /// The leaf touched a branch or the grass ([GlideEvent.ground]).
  hit,

  /// Time is up; the leaf drifts down to the pile of leaves.
  timeUp,

  /// The run is over.
  finish,
}

/// Something that happened during a step (for sounds, haptics, particles).
class GlideEvent {
  const GlideEvent(this.type, this.x, this.y, {this.ground = false});

  final GlideEventType type;
  final double x;
  final double y;

  /// A hit on the grass rather than a branch.
  final bool ground;

  @override
  String toString() =>
      'GlideEvent(${type.name}, ${x.toStringAsFixed(1)}, '
      '${y.toStringAsFixed(1)}${ground ? ', ground' : ''})';
}

enum GlidePhase {
  /// Waiting for the first tap; the leaf bobs.
  ready,
  running,

  /// Time is up; the leaf drifts down onto a pile of leaves.
  finale,
  over,
}

enum GlideEndReason { time, hearts }

/// Leaf Glide: pure, deterministic game rules.
///
/// Pip rides a falling leaf while the world scrolls right to left, a little
/// faster over the run. Gravity is gentle and the fall speed low; a tap sets
/// the upward speed to [GlideConfig.lift] (taps never stack). The canopy's
/// edge is a soft ceiling. Branch pairs reach down from the canopy and up
/// from the undergrowth; their gaps shrink, come closer together and wander
/// smoothly (never more than [GlideConfig.maxStep] from one to the next).
/// About half hold a dew drop.
///
/// Score: +1 per gap passed without touching it, +1 per dew drop. Touching
/// a branch or the grass costs a heart; the leaf then flutters back to a
/// safe height and collisions are off for [GlideConfig.graceTime]. The run
/// ends when the hearts run out, or after [GlideConfig.duration] seconds
/// with the leaf settling on a pile of leaves for
/// [GlideConfig.finaleTime].
///
/// The course depends only on [seed]; the same seed, [speedScale] and taps
/// at the same steps give the same run.
class LeafGlideSim {
  LeafGlideSim({this.seed = 1, this.config = const GlideConfig()})
    : _rng = math.Random(seed) {
    reset();
  }

  final int seed;
  final GlideConfig config;
  math.Random _rng;

  /// Multiplies the scroll speed (0.85 when the user asked for less
  /// motion). The course stays the same.
  double speedScale = 1;

  // --- Run state ---
  GlidePhase _phase = GlidePhase.ready;
  GlideEndReason? _endReason;
  double _elapsed = 0;
  double _clock = 0;
  double _accumulator = 0;
  int _steps = 0;
  int _hearts = 0;
  int _gaps = 0;
  int _dew = 0;
  int _streak = 0;
  int _bestStreak = 0;
  int _hits = 0;
  int _taps = 0;

  // --- The leaf ---
  double _distance = 0;
  double _y = 0;
  double _vy = 0;
  double _grace = 0;
  double _recoverLeft = 0;
  double _recoverFrom = 0;
  double _safeY = 0;

  // --- Finale ---
  double _finaleElapsed = 0;
  double _finaleFromY = 0;
  double _finaleFromDistance = 0;
  double _finaleSpeed = 0;
  double _pileX = 0;

  // --- World ---
  final List<BranchPair> _pairs = [];
  BranchPair? _lastGenerated;
  int _nextId = 0;
  final List<GlideEvent> _events = [];

  GlidePhase get phase => _phase;
  GlideEndReason? get endReason => _endReason;
  bool get started => _phase != GlidePhase.ready;
  bool get running => _phase == GlidePhase.running;
  bool get isOver => _phase == GlidePhase.over;

  /// Run time so far (0 until the first tap; stops at the duration).
  double get elapsed => _elapsed;

  /// Total simulated time, including waiting and the finale.
  double get clock => _clock;
  int get steps => _steps;
  double get timeLeft => math.max(0, config.duration - _elapsed);

  /// Whole seconds played, for the play record.
  int get durationSeconds => _elapsed.round();

  int get hearts => _hearts;

  /// Gaps floated through without touching a branch.
  int get gapsPassed => _gaps;
  int get dewCollected => _dew;
  int get score => _gaps + _dew;

  /// Gaps in a row since the last hit.
  int get streak => _streak;
  int get bestStreak => _bestStreak;
  int get hits => _hits;

  /// Gusts so far.
  int get taps => _taps;

  /// How far the leaf has come (its x on the course).
  double get distance => _distance;

  /// The leaf's centre line.
  double get y => _y;

  /// Vertical speed (negative is up).
  double get vy => _vy;

  /// Seconds left with collisions off after a hit.
  double get graceLeft => _grace;
  bool get inGrace => _grace > 0;

  /// The leaf flutters back to a safe height after a hit.
  bool get recovering => _recoverLeft > 0;

  /// Where the leaf flutters to after the last hit.
  double get safeY => _safeY;

  /// Seconds into the finale.
  double get finaleElapsed => _finaleElapsed;

  /// 0..1 through the finale (1 once over).
  double get finaleProgress {
    if (_phase == GlidePhase.over) return 1;
    if (_phase != GlidePhase.finale) return 0;
    return (_finaleElapsed / config.finaleTime).clamp(0.0, 1.0);
  }

  /// Where the pile of leaves lies on the course (set at time up).
  double get pileX => _pileX;

  /// The branch pairs near the leaf, in course order.
  List<BranchPair> get pairs => List.unmodifiable(_pairs);

  /// Share of the run done (0..1).
  double get progress => (_elapsed / config.duration).clamp(0.0, 1.0);

  /// Scroll speed right now (units per second).
  double get speed => switch (_phase) {
    GlidePhase.ready || GlidePhase.over => 0.0,
    GlidePhase.running => baseSpeedAt(progress) * speedScale,
    GlidePhase.finale => _finaleSpeed * (1 - finaleProgress),
  };

  /// Scroll speed at [p] (0..1) through the run, before [speedScale].
  double baseSpeedAt(double p) {
    final c = config;
    return c.startSpeed + (c.endSpeed - c.startSpeed) * p.clamp(0.0, 1.0);
  }

  /// Seconds between branch pairs at [p] through the run.
  double intervalAt(double p) {
    final c = config;
    return c.startInterval +
        (c.endInterval - c.startInterval) * p.clamp(0.0, 1.0);
  }

  /// Gap between the branches (units) at [p] through the run.
  double gapAt(double p) {
    final c = config;
    return (c.startGap + (c.endGap - c.startGap) * p.clamp(0.0, 1.0)) *
        c.playHeight;
  }

  /// Share of the run (0..1) at which the leaf reaches course position [x]
  /// at the base speed. The course is laid out by it, so it does not depend
  /// on when branches are generated.
  double progressAt(double x) {
    final c = config;
    if (x <= 0) return 0;
    final k = (c.endSpeed - c.startSpeed) / c.duration;
    final v0 = c.startSpeed;
    final t = k.abs() < 1e-12
        ? x / v0
        : (-v0 + math.sqrt(v0 * v0 + 2 * k * x)) / k;
    return (t / c.duration).clamp(0.0, 1.0);
  }

  /// Distance from a branch pair at [x] to the next one.
  double spacingAfter(double x) {
    final p = progressAt(x);
    return intervalAt(p) * baseSpeedAt(p);
  }

  /// The leaf's tilt in radians (visual only): nose up while rising, down
  /// while falling, a gentle sway while waiting and a flutter after a hit.
  double get tilt {
    final c = config;
    switch (_phase) {
      case GlidePhase.ready:
        return 0.05 * math.cos(_clock * 2.2);
      case GlidePhase.finale:
      case GlidePhase.over:
        final u = finaleProgress;
        return 0.14 * math.sin(u * math.pi * 3) * (1 - u);
      case GlidePhase.running:
        if (_recoverLeft > 0) {
          final u = 1 - _recoverLeft / c.recoverTime;
          return 0.3 * math.sin(u * math.pi * 4) * (1 - u);
        }
        return (_vy / c.maxFall).clamp(-1.0, 1.0) * 0.16;
    }
  }

  /// Starts over with the same seed.
  void reset() {
    _rng = math.Random(seed);
    _phase = GlidePhase.ready;
    _endReason = null;
    _elapsed = 0;
    _clock = 0;
    _accumulator = 0;
    _steps = 0;
    _hearts = config.hearts;
    _gaps = 0;
    _dew = 0;
    _streak = 0;
    _bestStreak = 0;
    _hits = 0;
    _taps = 0;
    _distance = 0;
    _y = config.startY;
    _vy = 0;
    _grace = 0;
    _recoverLeft = 0;
    _recoverFrom = _y;
    _safeY = _y;
    _finaleElapsed = 0;
    _finaleFromY = 0;
    _finaleFromDistance = 0;
    _finaleSpeed = 0;
    _pileX = 0;
    _pairs.clear();
    _lastGenerated = null;
    _nextId = 0;
    _events.clear();
    _generate();
  }

  /// A tap: starts the run if it waits, and lifts the leaf (sets the upward
  /// speed to [GlideConfig.lift]). Ignored while the leaf flutters back
  /// after a hit, and after time is up.
  void tap() {
    switch (_phase) {
      case GlidePhase.ready:
        _phase = GlidePhase.running;
        _events.add(GlideEvent(GlideEventType.start, _distance, _y));
      case GlidePhase.running:
        break;
      case GlidePhase.finale:
      case GlidePhase.over:
        return;
    }
    if (_recoverLeft > 0) return;
    _vy = -config.lift;
    _taps++;
    _events.add(GlideEvent(GlideEventType.gust, _distance, _y));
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
  List<GlideEvent> takeEvents() {
    if (_events.isEmpty) return const [];
    final out = List<GlideEvent>.of(_events);
    _events.clear();
    return out;
  }

  /// One fixed step.
  void step() {
    if (_phase == GlidePhase.over) return;
    final c = config;
    final h = c.step;
    _steps++;
    _clock += h;

    switch (_phase) {
      case GlidePhase.ready:
        _y = c.startY + c.bobHeight * math.sin(_clock * 2.2);
        return;
      case GlidePhase.finale:
        _finaleStep(h);
        return;
      case GlidePhase.over:
        return;
      case GlidePhase.running:
        break;
    }

    _elapsed += h;
    if (_elapsed >= c.duration - 1e-9) {
      _elapsed = c.duration;
      _timeUp();
      return;
    }

    _distance += speed * h;

    if (_recoverLeft > 0) {
      _recoverLeft -= h;
      if (_recoverLeft < 1e-9) _recoverLeft = 0;
      final u = 1 - _recoverLeft / c.recoverTime;
      _y = _recoverFrom + (_safeY - _recoverFrom) * _easeInOut(u);
      _vy = 0;
    } else {
      _vy = math.min(_vy + c.gravity * h, c.maxFall);
      _y += _vy * h;
      if (_y < c.minY) {
        // The canopy is soft: the leaf just stops there.
        _y = c.minY;
        if (_vy < 0) _vy = 0;
      }
    }

    if (_grace > 0) {
      _grace -= h;
      if (_grace < 1e-9) {
        // Collisions come back only once the leaf is clear of the branches.
        _grace = _overlapping() == null ? 0 : h / 2;
      }
    }

    if (_y >= c.floorY) {
      if (_grace > 0) {
        _y = c.floorY;
        if (_vy > 0) _vy = 0;
      } else {
        _hit(null);
        if (_phase == GlidePhase.over) return;
      }
    }

    for (final pair in _pairs) {
      if (!_overlaps(pair)) continue;
      if (_grace > 0) {
        pair.touched = true;
        continue;
      }
      _hit(pair);
      if (_phase == GlidePhase.over) return;
      break;
    }

    _collect();
    _generate();
    _prune();
  }

  static double _easeInOut(double u) => 0.5 - 0.5 * math.cos(math.pi * u);

  void _finaleStep(double h) {
    final c = config;
    _finaleElapsed += h;
    final u = (_finaleElapsed / c.finaleTime).clamp(0.0, 1.0);
    // Slows to a stop right over the pile.
    _distance =
        _finaleFromDistance + _finaleSpeed * c.finaleTime * (u - u * u / 2);
    _y = _finaleFromY + (c.restY - _finaleFromY) * _easeInOut(u);
    if (_finaleElapsed >= c.finaleTime - 1e-9) {
      _distance = _pileX;
      _y = c.restY;
      _phase = GlidePhase.over;
      _events.add(GlideEvent(GlideEventType.finish, _distance, _y));
    }
  }

  // --- Collisions ---

  /// Whether the leaf or Pip touches a branch of [pair].
  bool _overlaps(BranchPair pair) {
    final c = config;
    final reach = c.leafHalfWidth + c.clusterHalfWidth;
    if ((pair.x - _distance).abs() >= reach) return false;
    final leafTop = _y - c.leafHalfHeight;
    final leafBottom = _y + c.leafHalfHeight;
    final pipBottom = _y - c.pipLift;
    final pipTop = pipBottom - c.pipHeight;
    bool hits(double halfWidth, double top, double bottom) {
      final left = pair.x - halfWidth;
      final right = pair.x + halfWidth;
      bool box(double w, double t, double b) =>
          _distance - w < right &&
          _distance + w > left &&
          t < bottom &&
          b > top;
      return box(c.leafHalfWidth, leafTop, leafBottom) ||
          box(c.pipHalfWidth, pipTop, pipBottom);
    }

    final inf = c.playHeight * 10;
    final top = pair.gapTop;
    final bottom = pair.gapBottom;
    final depth = c.clusterDepth;
    // The upper branch (its trunk, then the cluster at its tip), then the
    // lower one.
    return hits(c.trunkHalfWidth, -inf, top - depth) ||
        hits(c.clusterHalfWidth, top - depth, top) ||
        hits(c.clusterHalfWidth, bottom, bottom + depth) ||
        hits(c.trunkHalfWidth, bottom + depth, inf);
  }

  BranchPair? _overlapping() {
    for (final pair in _pairs) {
      if (_overlaps(pair)) return pair;
    }
    return null;
  }

  void _hit(BranchPair? pair) {
    final c = config;
    _hearts--;
    _hits++;
    _streak = 0;
    pair?.touched = true;
    _events.add(
      GlideEvent(
        GlideEventType.hit,
        _distance,
        pair == null ? c.playHeight : _y,
        ground: pair == null,
      ),
    );
    if (_hearts <= 0) {
      _hearts = 0;
      _finish(GlideEndReason.hearts);
      return;
    }
    _grace = c.graceTime;
    _recoverLeft = c.recoverTime;
    _recoverFrom = _y;
    _safeY = _safeHeight();
    _vy = 0;
  }

  /// The middle of the play area, or of the next gap if it is close (the
  /// branch just hit is harmless during the grace period), so the next
  /// gusts have room both ways.
  double _safeHeight() {
    final c = config;
    var y = c.playHeight / 2;
    for (final pair in _pairs) {
      if (pair.touched || pair.passed) continue;
      if (pair.x - _distance <= c.safeLookAhead) y = riderLineFor(pair);
      break;
    }
    return y.clamp(c.minY, c.floorY - 4);
  }

  /// The leaf's line that centres the rider (Pip on the leaf) in [pair]'s
  /// gap.
  double riderLineFor(BranchPair pair) {
    final c = config;
    return pair.centre + (c.pipLift + c.pipHeight - c.leafHalfHeight) / 2;
  }

  void _collect() {
    final c = config;
    final leafTop = _y - c.leafHalfHeight;
    final leafBottom = _y + c.leafHalfHeight;
    final pipBottom = _y - c.pipLift;
    final pipTop = pipBottom - c.pipHeight;
    bool touches(double x, double y, double halfWidth, double top, double b) {
      final dx = x - x.clamp(_distance - halfWidth, _distance + halfWidth);
      final dy = y - y.clamp(top, b);
      return dx * dx + dy * dy <= c.dewRadius * c.dewRadius;
    }

    for (final pair in _pairs) {
      final dewY = pair.dewY;
      if (dewY != null && !pair.dewTaken) {
        if (touches(pair.x, dewY, c.leafHalfWidth, leafTop, leafBottom) ||
            touches(pair.x, dewY, c.pipHalfWidth, pipTop, pipBottom)) {
          pair.dewTaken = true;
          _dew++;
          _events.add(GlideEvent(GlideEventType.dew, pair.x, dewY));
        }
      }
      if (!pair.passed &&
          _distance - c.leafHalfWidth > pair.x + c.clusterHalfWidth) {
        pair.passed = true;
        if (!pair.touched) {
          _gaps++;
          _streak++;
          _bestStreak = math.max(_bestStreak, _streak);
          _events.add(GlideEvent(GlideEventType.gap, _distance, _y));
        }
      }
    }
  }

  void _timeUp() {
    final c = config;
    _endReason = GlideEndReason.time;
    _finaleSpeed = baseSpeedAt(1) * speedScale;
    _phase = GlidePhase.finale;
    _finaleElapsed = 0;
    _finaleFromY = _y;
    _finaleFromDistance = _distance;
    _pileX = _distance + _finaleSpeed * c.finaleTime / 2;
    _grace = 0;
    _recoverLeft = 0;
    _vy = 0;
    _events.add(GlideEvent(GlideEventType.timeUp, _distance, _y));
  }

  void _finish(GlideEndReason reason) {
    _phase = GlidePhase.over;
    _endReason = reason;
    _vy = 0;
    _grace = 0;
    _recoverLeft = 0;
    _events.add(GlideEvent(GlideEventType.finish, _distance, _y));
  }

  // --- The course ---

  /// Places a branch pair with its gap centred on [centre] (for tests and
  /// tools; it does not touch the random sequence or the generated course).
  BranchPair placePair({
    required double x,
    required double centre,
    double? gap,
    double? dewY,
  }) {
    final g = gap ?? gapAt(progressAt(x));
    final pair = BranchPair(
      id: _nextId++,
      x: x,
      gapTop: centre - g / 2,
      gapBottom: centre + g / 2,
      dewY: dewY,
    );
    _pairs
      ..add(pair)
      ..sort((a, b) => a.x.compareTo(b.x));
    return pair;
  }

  /// Adds branch pairs up to [GlideConfig.lookAhead] ahead of the leaf.
  void _generate() {
    final c = config;
    final h = c.playHeight;
    while (true) {
      final prev = _lastGenerated;
      final x = prev == null ? c.firstPair : prev.x + spacingAfter(prev.x);
      if (x > _distance + c.lookAhead) return;
      // Every pair draws the same numbers in the same order.
      final centreRoll = _rng.nextDouble();
      final dewRoll = _rng.nextDouble();
      final sideRoll = _rng.nextDouble();
      final variantRoll = _rng.nextDouble();

      final gap = gapAt(progressAt(x));
      final lo = c.edgeMargin + gap / 2;
      final hi = h - c.edgeMargin - gap / 2;
      double centre;
      if (prev == null) {
        centre = (h / 2).clamp(lo, hi);
      } else {
        final maxStep = c.maxStep;
        // A random step, drifting back toward the middle so gaps do not
        // hug the canopy or the grass.
        var step = (centreRoll * 2 - 1) * maxStep + (h / 2 - prev.centre) * 0.3;
        step = step.clamp(-maxStep, maxStep);
        centre = (prev.centre + step).clamp(lo, hi);
      }
      final dewY = dewRoll < c.dewChance
          ? centre + (sideRoll < 0.5 ? -1 : 1) * c.dewOffset * gap
          : null;
      final pair = BranchPair(
        id: _nextId++,
        x: x,
        gapTop: centre - gap / 2,
        gapBottom: centre + gap / 2,
        dewY: dewY,
        variant: (variantRoll * 4).floor().clamp(0, 3),
      );
      _pairs.add(pair);
      _lastGenerated = pair;
      // Pairs placed by hand may lie further along.
      if (_pairs.length > 1 && _pairs[_pairs.length - 2].x > x) {
        _pairs.sort((a, b) => a.x.compareTo(b.x));
      }
    }
  }

  void _prune() {
    final limit = _distance - config.keepBehind;
    _pairs.removeWhere((p) => p.x < limit);
  }
}
