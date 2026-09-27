import 'dart:math' as math;

import 'package:leveling_core/leveling_core.dart' show PipExpression;

import 'grove_talk.dart';

export 'grove_talk.dart';

/// A point on the grove's 175×235 art grid (y down).
typedef GridPoint = math.Point<double>;

/// A rectangle on the grove's art grid.
typedef GridRect = math.Rectangle<double>;

/// What Pip is doing in the grove.
enum PipMode {
  /// Standing, waiting to stroll somewhere.
  idle,

  /// Strolling to a target.
  walk,

  /// Stopped at a place it likes (the pond, the board, the tree).
  pause,

  /// Asleep after a while without company.
  doze,

  /// Reacting to a tap: a hop, a face and a line.
  react,

  /// Being petted.
  pet,
}

/// What a tap on Pip did.
enum PipTapResult { talk, wake }

/// Places Pip likes to stop at.
enum PipSpot { pond, board, tree, home }

/// Where Pip may stand in the grove, in grid units. Pip's position is the
/// centre of its feet; its 48-unit sprite stands on them.
abstract final class PipGround {
  /// The walkable band: the meadow from the horizon to the bottom edge,
  /// keeping the sprite inside the grove.
  static const double minX = 22;
  static const double maxX = 153;
  static const double minY = 154;
  static const double maxY = 229;

  /// Pip's sprite is this many grid units square.
  static const double spriteSize = 48;

  /// The pond's water with a strip of shore: feet never stand in here.
  static const GridRect pond = GridRect(8, 167, 76, 38);

  /// The foot of the tree trunk.
  static const GridRect trunk = GridRect(142, 150, 18, 10);

  /// Where Pip starts, as in the approved mockup.
  static const GridPoint home = GridPoint(74, 154);

  /// Where Pip stops for a look: the pond's near shore, beside the notice
  /// board, under the tree and back home.
  static const Map<PipSpot, GridPoint> spots = {
    PipSpot.pond: GridPoint(50, 229),
    PipSpot.board: GridPoint(90, 155),
    PipSpot.tree: GridPoint(138, 156),
    PipSpot.home: home,
  };

  /// Around the pond's east shore, for walks from one side of the pond to
  /// the other.
  static const List<GridPoint> detour = [
    GridPoint(90, 164),
    GridPoint(90, 208),
  ];

  /// The visible body (without the leaves on its head) of Pip standing at
  /// [feet]: what must not end up under a hotspot button.
  static GridRect body(GridPoint feet) =>
      GridRect(feet.x - 21, feet.y - 40, 42, 40);

  /// The whole sprite of Pip standing at [feet].
  static GridRect sprite(GridPoint feet) => GridRect(
    feet.x - spriteSize / 2,
    feet.y - spriteSize,
    spriteSize,
    spriteSize,
  );
}

/// Kinds of little things floating up from Pip.
enum PipParticleKind { heart, z }

/// A heart (petting) or a Z (dozing) floating up from Pip.
class PipParticle {
  PipParticle._(this.kind, this.origin, this.drift, this.life);

  final PipParticleKind kind;

  /// Where it appeared (grid units).
  final GridPoint origin;

  /// Sideways drift over its life (grid units).
  final double drift;

  /// Seconds it lives.
  final double life;

  double _age = 0;

  /// Seconds since it appeared.
  double get age => _age;

  /// 0 when it appears, 1 when it is gone.
  double get progress => (_age / life).clamp(0.0, 1.0);

  bool get _done => _age >= life;

  /// Its centre now, on whole grid units.
  GridPoint get position {
    final t = progress;
    final rise = switch (kind) {
      PipParticleKind.heart => 14 * (1 - (1 - t) * (1 - t)),
      PipParticleKind.z => 16 * t,
    };
    final sway = kind == PipParticleKind.heart
        ? math.sin(t * math.pi * 2) * 1.2
        : 0.0;
    return GridPoint(
      (origin.x + drift * t + sway).roundToDouble(),
      (origin.y - rise).roundToDouble(),
    );
  }

  /// Opacity now: hearts fade out at the end, Z's fade in and out.
  double get alpha {
    final t = progress;
    return switch (kind) {
      PipParticleKind.heart => t < 0.65 ? 1.0 : 1 - (t - 0.65) / 0.35,
      PipParticleKind.z => t < 0.2 ? t / 0.2 : 1 - (t - 0.2) / 0.8,
    }.clamp(0.0, 1.0);
  }
}

/// A line Pip is saying, shown in a speech bubble for [PipWalker.bubbleLife]
/// seconds.
class PipBubble {
  PipBubble._(this.line, this.serial);

  final GroveLine line;

  /// Counts up with every new line, so the same line said again is a new
  /// bubble.
  final int serial;

  double _age = 0;

  /// Seconds since it appeared.
  double get age => _age;
}

/// Counts pets in a finger stroking across Pip: every [travel] logical
/// pixels of horizontal travel, or a change of direction after at least
/// [turn] pixels each way, is one pet.
class PetStroke {
  static const double travel = 40;
  static const double turn = 6;

  double _run = 0;
  double _since = 0;
  int _direction = 0;
  bool _turning = false;

  /// Starts a new stroke.
  void reset() {
    _run = 0;
    _since = 0;
    _direction = 0;
    _turning = false;
  }

  /// Adds a horizontal move of [dx] logical pixels; true when it completes
  /// a pet.
  bool move(double dx) {
    if (dx == 0) return false;
    final direction = dx > 0 ? 1 : -1;
    if (direction != _direction) {
      if (_direction != 0 && _run >= turn) _turning = true;
      _direction = direction;
      _run = 0;
    }
    _run += dx.abs();
    _since += dx.abs();
    if ((_turning && _run >= turn) || _since >= travel) {
      _turning = false;
      _since = 0;
      return true;
    }
    return false;
  }
}

/// Pip in the grove: where it stands, which way it faces, what it is doing
/// and saying, as a deterministic, seeded, fixed-step model shared by the
/// engine scene and the Flutter fallback (so both always agree).
///
/// Left alone, Pip strolls around the meadow and pauses at places it likes;
/// after [dozeAfter] seconds without company it dozes. Taps make it hop and
/// talk ([tapPip]) or walk somewhere ([tapGround]); stroking it ([pet]) makes
/// hearts float up, and three pets in a row make it blush. With
/// [reduceMotion] it stays where it is: no walking, hops, wiggles or
/// floating things, but faces and lines still change.
///
/// All positions are grid units of the grove art (see [PipGround]).
class PipWalker {
  PipWalker({int seed = 0, bool reduceMotion = false})
    : _rng = math.Random(seed),
      _talk = GroveTalk(seed: seed ^ 0x5eed),
      _reduceMotion = reduceMotion {
    _wanderIn = _between(4, 8);
  }

  /// Seconds per simulation step.
  static const double step = 1 / 60;

  /// Walking speed in grid units per second: a slow stroll.
  static const double walkSpeed = 14;

  /// Steps per second while walking (the bob).
  static const double stepRate = 2.4;

  /// Seconds without company before Pip dozes off.
  static const double dozeAfter = 20;

  /// Seconds a speech bubble stays.
  static const double bubbleLife = 3.5;

  /// The hop on a tap: seconds and grid units high.
  static const double hopTime = 0.4;
  static const double hopHeight = 6;

  /// The blush wiggle, in seconds.
  static const double wiggleTime = 0.6;

  /// Seconds Pip looks puzzled when woken, before it answers.
  static const double wakeBeat = 0.7;

  /// Pets within this many seconds count towards a blush.
  static const double petWindow = 5;
  static const int petsToBlush = 3;

  /// Seconds the petted face stays after the last pet.
  static const double petHold = 1.4;

  final math.Random _rng;
  final GroveTalk _talk;
  bool _reduceMotion;

  double _x = PipGround.home.x;
  double _y = PipGround.home.y;
  int _facing = 1;
  PipMode _mode = PipMode.idle;
  PipExpression _expression = PipExpression.happy;

  final List<GridPoint> _path = [];
  PipSpot? _heading;
  PipSpot? _at = PipSpot.home;

  double _time = 0;
  double _pending = 0;
  double _quiet = 0;
  double _wanderIn = 0;
  double _modeLeft = 0;
  double _hop = -1;
  double _wiggle = -1;
  double _wakeIn = -1;
  double _stepPhase = 0;
  double _zIn = 0;
  final List<double> _pets = [];

  PipBubble? _bubble;
  int _serial = 0;
  final List<PipParticle> _particles = [];
  List<GridRect> _blocked = const [];
  int _revision = 0;

  // --- State ---

  /// Feet position (grid units).
  double get x => _x;
  double get y => _y;
  GridPoint get feet => GridPoint(_x, _y);

  /// 1 facing right (as drawn), -1 facing left.
  int get facing => _facing;

  PipMode get mode => _mode;
  PipExpression get expression => _expression;

  /// Where Pip is walking to, if it is.
  GridPoint? get target => _path.isEmpty ? null : _path.last;

  /// The line Pip is saying, if any.
  PipBubble? get bubble => _bubble;

  /// Hearts and Z's floating up.
  List<PipParticle> get particles => List.unmodifiable(_particles);

  /// Scene time in seconds.
  double get time => _time;

  /// Changes whenever something visible changed.
  int get revision => _revision;

  bool get reduceMotion => _reduceMotion;
  set reduceMotion(bool value) {
    if (value == _reduceMotion) return;
    _reduceMotion = value;
    if (value) {
      if (_mode == PipMode.walk) _idle();
      _particles.clear();
      _hop = -1;
      _wiggle = -1;
    }
    _revision++;
  }

  /// Hotspot buttons over the scene (grid units): Pip never stops under
  /// them.
  List<GridRect> get blocked => _blocked;
  set blocked(List<GridRect> rects) => _blocked = List.unmodifiable(rects);

  /// Feet position to draw, on whole grid units.
  double get drawX => _x.roundToDouble();
  double get drawY => _y.roundToDouble();

  /// How far Pip is lifted off the ground (hop and step bob), whole units.
  double get lift {
    if (_reduceMotion) return 0;
    var h = 0.0;
    if (_hop >= 0) h += math.sin(math.pi * _hop / hopTime) * hopHeight;
    if (_mode == PipMode.walk) {
      h += math.sin(math.pi * _stepPhase).abs() * 1.5;
    }
    return h.roundToDouble();
  }

  /// Breathing squash (scaleX, scaleY), around the feet.
  (double, double) get squash {
    if (_reduceMotion || _mode == PipMode.walk) return (1, 1);
    if (_mode == PipMode.doze) {
      final s = math.sin(_time * 1.3);
      return (1 + 0.03 * s, 1 - 0.025 * s);
    }
    final s = math.sin(_time * 2.2);
    return (1 - 0.025 * s, 1 + 0.035 * s);
  }

  /// The blush wiggle: rotation in radians around the sprite's centre.
  double get tilt {
    if (_reduceMotion || _wiggle < 0) return 0;
    final t = _wiggle / wiggleTime;
    return math.sin(t * math.pi * 6) * 0.12 * (1 - t);
  }

  /// The sprite as drawn now (with the lift), in grid units.
  GridRect get spriteRect => PipGround.sprite(GridPoint(drawX, drawY - lift));

  /// The top of Pip's head as drawn now: where a speech bubble points.
  GridPoint get head => GridPoint(drawX, drawY - lift - PipGround.spriteSize);

  // --- Rules ---

  /// Whether a tap at [point] hits Pip, with [slop] grid units to spare.
  bool hits(GridPoint point, {double slop = 0}) {
    final r = spriteRect;
    return point.x >= r.left - slop &&
        point.x <= r.left + r.width + slop &&
        point.y >= r.top - slop &&
        point.y <= r.top + r.height + slop;
  }

  /// Whether Pip may stop with its feet at [p]: on the meadow, out of the
  /// pond and off the trunk, and not under a hotspot button.
  bool isFree(GridPoint p) {
    if (p.x < PipGround.minX || p.x > PipGround.maxX) return false;
    if (p.y < PipGround.minY || p.y > PipGround.maxY) return false;
    if (PipGround.pond.containsPoint(p)) return false;
    if (PipGround.trunk.containsPoint(p)) return false;
    final body = PipGround.body(p);
    for (final r in _blocked) {
      final grown = GridRect(r.left - 1, r.top - 1, r.width + 2, r.height + 2);
      if (grown.intersects(body)) return false;
    }
    return true;
  }

  /// [p] moved onto the walkable band and out of the pond and the trunk.
  GridPoint clamp(GridPoint p) {
    var x = p.x.clamp(PipGround.minX, PipGround.maxX).toDouble();
    var y = p.y.clamp(PipGround.minY, PipGround.maxY).toDouble();
    const pond = PipGround.pond;
    if (pond.containsPoint(GridPoint(x, y))) {
      // To the nearest shore: north, south or east (the west shore is
      // outside the band).
      final north = y - pond.top;
      final south = pond.top + pond.height - y;
      final east = pond.left + pond.width - x;
      if (east <= north && east <= south) {
        x = pond.left + pond.width + 0.5;
      } else if (north <= south) {
        y = pond.top - 0.5;
      } else {
        y = pond.top + pond.height + 0.5;
      }
    }
    const trunk = PipGround.trunk;
    if (trunk.containsPoint(GridPoint(x, y))) {
      y = trunk.top + trunk.height + 0.5;
    }
    return GridPoint(
      x.clamp(PipGround.minX, PipGround.maxX).toDouble(),
      y.clamp(PipGround.minY, PipGround.maxY).toDouble(),
    );
  }

  /// The free place nearest to [p] (clamped first), or null if none.
  GridPoint? nearestFree(GridPoint p) {
    final start = clamp(p);
    if (isFree(start)) return start;
    for (var r = 2.0; r <= 160; r += 2) {
      GridPoint? best;
      var bestDistance = double.infinity;
      for (var k = 0; k < 24; k++) {
        final angle = k * math.pi * 2 / 24;
        final q = clamp(
          GridPoint(
            start.x + math.cos(angle) * r,
            start.y + math.sin(angle) * r,
          ),
        );
        if (!isFree(q)) continue;
        final d = q.distanceTo(start);
        if (d < bestDistance) {
          best = q;
          bestDistance = d;
        }
      }
      if (best != null) return best;
    }
    return null;
  }

  // --- Events ---

  /// A tap on Pip: it wakes up if dozing, else hops and says the next line.
  PipTapResult tapPip(GroveTalkFacts facts) {
    _interact();
    if (_mode == PipMode.doze) {
      _wake();
      return PipTapResult.wake;
    }
    if (_wakeIn >= 0) return PipTapResult.wake;
    final line = _talk.next(facts);
    _react(_fresh(line.expression));
    _startHop();
    _say(line);
    return PipTapResult.talk;
  }

  /// A tap on the grove away from Pip: it wakes up if dozing, else walks to
  /// the free place nearest to [p]. False when it does not walk (dozing,
  /// reduced motion, nowhere free).
  bool tapGround(GridPoint p) {
    _interact();
    if (_mode == PipMode.doze) {
      _wake();
      return false;
    }
    if (_reduceMotion || _wakeIn >= 0) return false;
    final goal = nearestFree(p);
    if (goal == null) return false;
    _walkTo(goal, null);
    return true;
  }

  /// One pet: a happy face and hearts; the third within [petWindow]
  /// seconds makes Pip blush, wiggle and giggle. True when it blushed.
  bool pet() {
    _interact();
    if (_mode == PipMode.doze) {
      _wake();
      return false;
    }
    if (_wakeIn >= 0) return false;
    _pets
      ..removeWhere((t) => _time - t > petWindow)
      ..add(_time);
    _spawnHearts();
    if (_pets.length >= petsToBlush) {
      _pets.clear();
      _react(PipExpression.cheer);
      _startWiggle();
      _say(const GroveLine(GroveLineKind.tickles));
      return true;
    }
    _stopWalking();
    _mode = PipMode.pet;
    _expression = PipExpression.happy;
    _modeLeft = petHold;
    return false;
  }

  /// Company without a word (Pip's card opened): wakes Pip quietly.
  void touch() {
    _interact();
    if (_mode == PipMode.doze) {
      _particles.removeWhere((p) => p.kind == PipParticleKind.z);
      _idle();
    }
  }

  /// Runs the simulation for [dt] seconds in fixed steps (at most a
  /// quarter second at once).
  void advance(double dt) {
    if (dt <= 0) return;
    _pending += math.min(dt, 0.25);
    while (_pending >= step) {
      _pending -= step;
      _step(step);
    }
  }

  // --- Internals ---

  double _between(double a, double b) => a + _rng.nextDouble() * (b - a);

  void _interact() {
    _quiet = 0;
    _revision++;
  }

  PipExpression _fresh(PipExpression wanted) {
    if (wanted != _expression) return wanted;
    return switch (wanted) {
      PipExpression.cheer => PipExpression.happy,
      PipExpression.happy => PipExpression.cheer,
      PipExpression.neutral => PipExpression.thinking,
      PipExpression.thinking => PipExpression.neutral,
      PipExpression.sleepy => PipExpression.thinking,
    };
  }

  void _say(GroveLine line) => _bubble = PipBubble._(line, ++_serial);

  void _react(PipExpression expression) {
    _stopWalking();
    _mode = PipMode.react;
    _expression = expression;
    _modeLeft = bubbleLife;
  }

  void _wake() {
    _particles.removeWhere((p) => p.kind == PipParticleKind.z);
    _mode = PipMode.react;
    _expression = PipExpression.thinking;
    _wakeIn = wakeBeat;
    _modeLeft = wakeBeat + bubbleLife;
  }

  void _idle() {
    _mode = PipMode.idle;
    _expression = PipExpression.happy;
    _wanderIn = _between(3, 7);
  }

  void _stopWalking() {
    _path.clear();
    _heading = null;
    _stepPhase = 0;
  }

  void _startHop() {
    if (!_reduceMotion) _hop = 0;
  }

  void _startWiggle() {
    if (!_reduceMotion) _wiggle = 0;
  }

  void _spawnHearts() {
    if (_reduceMotion) return;
    for (final side in const [-1, 1]) {
      _particles.add(
        PipParticle._(
          PipParticleKind.heart,
          GridPoint(
            drawX + side * _between(10, 16),
            drawY - PipGround.spriteSize + _between(4, 10),
          ),
          side * _between(2, 5),
          _between(1.0, 1.3),
        ),
      );
    }
  }

  void _spawnZ() {
    _particles.add(
      PipParticle._(
        PipParticleKind.z,
        // From the sprite's own Z, on the side Pip faces.
        GridPoint(drawX + _facing * 16, drawY - PipGround.spriteSize + 6),
        _facing * _between(5, 8),
        2.4,
      ),
    );
  }

  void _walkTo(GridPoint goal, PipSpot? spot) {
    _stopWalking();
    _path.addAll(_route(feet, goal));
    _heading = spot;
    _at = null;
    _mode = PipMode.walk;
    _expression = PipExpression.happy;
  }

  /// The way from [a] to [b]: straight, or around the pond's east shore
  /// when the straight line would cross the water.
  List<GridPoint> _route(GridPoint a, GridPoint b) {
    if (_clear(a, b)) return [b];
    final ne = PipGround.detour[0];
    final se = PipGround.detour[1];
    List<GridPoint>? best;
    var bestLength = double.infinity;
    for (final via in [
      [ne],
      [se],
      [ne, se],
      [se, ne],
    ]) {
      final points = [a, ...via, b];
      var ok = true;
      var length = 0.0;
      for (var i = 0; i + 1 < points.length; i++) {
        if (!_clear(points[i], points[i + 1])) {
          ok = false;
          break;
        }
        length += points[i].distanceTo(points[i + 1]);
      }
      if (ok && length < bestLength) {
        best = [...via, b];
        bestLength = length;
      }
    }
    return best ?? [b];
  }

  /// Whether the straight walk from [a] to [b] stays out of the pond (and
  /// its shore strip, which keeps well clear of the water).
  static bool _clear(GridPoint a, GridPoint b) {
    final n = math.max(1, (a.distanceTo(b) * 2).ceil());
    for (var i = 0; i <= n; i++) {
      final t = i / n;
      final p = GridPoint(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);
      if (PipGround.pond.containsPoint(p)) return false;
    }
    return true;
  }

  /// Picks somewhere to stroll to: mostly a place Pip likes, else a free
  /// spot on the meadow. False when nowhere suits.
  bool _wander() {
    if (_reduceMotion) return false;
    final here = feet;
    GridPoint? goal;
    PipSpot? spot;
    if (_rng.nextDouble() < 0.6) {
      final options = [
        for (final entry in PipGround.spots.entries)
          if (entry.key != _at &&
              entry.value.distanceTo(here) > 12 &&
              isFree(entry.value))
            entry.key,
      ];
      if (options.isNotEmpty) {
        spot = options[_rng.nextInt(options.length)];
        goal = PipGround.spots[spot];
      }
    }
    if (goal == null) {
      for (var i = 0; i < 16; i++) {
        final p = GridPoint(
          _between(PipGround.minX, PipGround.maxX),
          _between(PipGround.minY, PipGround.maxY),
        );
        if (isFree(p) && p.distanceTo(here) >= 24) {
          goal = p;
          break;
        }
      }
    }
    if (goal == null) return false;
    _walkTo(goal, spot);
    return true;
  }

  void _walk(double dt) {
    var left = walkSpeed * dt;
    while (left > 0 && _path.isNotEmpty) {
      final next = _path.first;
      final dx = next.x - _x;
      final dy = next.y - _y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (dx.abs() >= 1) _facing = dx > 0 ? 1 : -1;
      if (d <= left) {
        _x = next.x;
        _y = next.y;
        left -= d;
        _path.removeAt(0);
      } else {
        _x += dx / d * left;
        _y += dy / d * left;
        left = 0;
      }
    }
    _stepPhase += dt * stepRate;
    if (_path.isEmpty) _arrive();
  }

  void _arrive() {
    final spot = _heading;
    _stopWalking();
    if (spot == null) {
      _idle();
      return;
    }
    _at = spot;
    _mode = PipMode.pause;
    _expression = PipExpression.neutral;
    _modeLeft = _between(2.5, 5);
  }

  void _doze() {
    _stopWalking();
    _mode = PipMode.doze;
    _expression = PipExpression.sleepy;
    _zIn = 0.5;
  }

  void _step(double dt) {
    _time += dt;
    _quiet += dt;
    // Breathing moves Pip every step unless motion is reduced.
    var changed = !_reduceMotion;

    if (_hop >= 0) {
      _hop += dt;
      if (_hop >= hopTime) _hop = -1;
      changed = true;
    }
    if (_wiggle >= 0) {
      _wiggle += dt;
      if (_wiggle >= wiggleTime) _wiggle = -1;
      changed = true;
    }
    final bubble = _bubble;
    if (bubble != null) {
      bubble._age += dt;
      if (bubble._age >= bubbleLife) {
        _bubble = null;
        changed = true;
      }
    }
    if (_particles.isNotEmpty) {
      for (final p in _particles) {
        p._age += dt;
      }
      _particles.removeWhere((p) => p._done);
      changed = true;
    }

    switch (_mode) {
      case PipMode.idle:
        if (_quiet >= dozeAfter && _bubble == null) {
          _doze();
          changed = true;
        } else if (!_reduceMotion) {
          _wanderIn -= dt;
          if (_wanderIn <= 0) {
            if (_wander()) {
              changed = true;
            } else {
              _wanderIn = _between(2, 4);
            }
          }
        }
      case PipMode.walk:
        _walk(dt);
        changed = true;
      case PipMode.pause:
      case PipMode.pet:
        _modeLeft -= dt;
        if (_modeLeft <= 0) {
          _idle();
          changed = true;
        }
      case PipMode.react:
        if (_wakeIn >= 0) {
          _wakeIn -= dt;
          if (_wakeIn <= 0) {
            _wakeIn = -1;
            _expression = PipExpression.happy;
            _say(const GroveLine(GroveLineKind.wake));
            changed = true;
          }
        }
        _modeLeft -= dt;
        if (_modeLeft <= 0 && _wakeIn < 0) {
          _idle();
          changed = true;
        }
      case PipMode.doze:
        if (!_reduceMotion) {
          _zIn -= dt;
          if (_zIn <= 0) {
            _spawnZ();
            _zIn = 1.3;
            changed = true;
          }
        }
    }
    if (changed) _revision++;
  }
}
