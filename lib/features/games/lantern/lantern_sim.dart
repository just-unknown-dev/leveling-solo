import 'dart:math' as math;

/// The four lanterns, in their fixed order: keys 1–4 (and the Left, Up,
/// Right and Down arrows) pick them in this order.
enum Lantern { leaf, moon, star, drop }

/// Tuning of a Lantern Echo run. Times are seconds.
class LanternConfig {
  const LanternConfig({
    this.hearts = 3,
    this.maxRounds = 20,
    this.step = 1 / 120,
    this.startLit = 0.65,
    this.startGap = 0.25,
    this.minLit = 0.42,
    this.minGap = 0.18,
    this.easeRounds = 10,
    this.firstLeadIn = 0.8,
    this.leadIn = 0.35,
    this.tapLit = 0.3,
    this.roundPause = 0.7,
    this.mistakePause = 1.1,
    this.flickerTime = 0.5,
    this.finaleStep = 0.25,
    this.finaleGlow = 1.2,
  });

  final int hearts;

  /// A perfect run ends after this many rounds.
  final int maxRounds;

  /// Fixed simulation step.
  final double step;

  /// How long each lantern of the sequence stays lit, and the dark gap
  /// before the next one, in round 1. Both ease down to [minLit] and
  /// [minGap] by round [easeRounds] and stay there.
  final double startLit;
  final double startGap;
  final double minLit;
  final double minGap;
  final int easeRounds;

  /// Before the first lantern lights: longer at the very start of a run,
  /// short before each later playback.
  final double firstLeadIn;
  final double leadIn;

  /// A tapped lantern stays lit this long.
  final double tapLit;

  /// After a round is echoed back, before the next playback.
  final double roundPause;

  /// After a mistake, before the same sequence plays again (or the run
  /// ends); the wrong lantern flickers for the first [flickerTime].
  final double mistakePause;
  final double flickerTime;

  /// The finale lights the lanterns one by one, [finaleStep] apart, then
  /// they glow together for [finaleGlow].
  final double finaleStep;
  final double finaleGlow;

  /// The whole finale.
  double get finaleTime => Lantern.values.length * finaleStep + finaleGlow;
}

enum LanternEventType {
  /// A playback starts: a new round, or the same sequence again after a
  /// mistake ([LanternEvent.replay]).
  watch,

  /// A lantern of the sequence lights during the playback.
  show,

  /// The playback is over: the player repeats it.
  yourTurn,

  /// The player tapped the right lantern.
  echo,

  /// A tap while the lanterns play (or are about to): ignored.
  wait,

  /// The whole sequence was echoed back (+1).
  roundComplete,

  /// The player tapped the wrong lantern ([LanternEvent.expected] was
  /// next); a heart is lost.
  mistake,

  /// The run ends: the lanterns light one by one, then glow together.
  finale,

  /// A lantern lights during the finale.
  finaleLight,

  /// The run is over.
  finish,
}

/// Something that happened during a step or a tap (for sounds, haptics,
/// announcements and particles).
class LanternEvent {
  const LanternEvent(
    this.type, {
    this.lantern,
    this.expected,
    this.index = 0,
    this.round = 0,
    this.replay = false,
  });

  final LanternEventType type;

  /// The lantern that lit, was tapped, or was tapped by mistake.
  final Lantern? lantern;

  /// The lantern that was due (a mistake).
  final Lantern? expected;

  /// Step of the sequence (0-based) for [LanternEventType.show] and
  /// [LanternEventType.echo].
  final int index;
  final int round;

  /// The playback repeats the sequence after a mistake.
  final bool replay;

  @override
  String toString() =>
      'LanternEvent(${type.name}'
      '${lantern == null ? '' : ', ${lantern!.name}'}'
      '${expected == null ? '' : ', expected ${expected!.name}'}'
      ', #$index, round $round${replay ? ', replay' : ''})';
}

enum LanternPhase {
  /// The lanterns play the sequence; taps are ignored.
  watch,

  /// The player repeats the sequence (no time limit).
  input,

  /// The sequence was echoed back; the next round starts soon.
  roundComplete,

  /// A wrong lantern; the same sequence plays again soon.
  mistake,

  /// The run ended: the lanterns light up one last time.
  finale,
  over,
}

enum LanternEndReason {
  /// All hearts lost.
  hearts,

  /// Every round up to [LanternConfig.maxRounds] echoed back.
  perfect,
}

/// Lantern Echo: pure, deterministic game rules.
///
/// Four lanterns light up in a sequence, then the player taps them back in
/// the same order. Round 1 plays one lantern; each round echoed back adds
/// one random lantern (never the same one three times in a row). Playback
/// speeds up gently over the first [LanternConfig.easeRounds] rounds.
///
/// A wrong lantern costs a heart and plays the same sequence again; it
/// never lengthens the sequence or restarts the run. The run ends when the
/// hearts run out, or after [LanternConfig.maxRounds] rounds, with a short
/// finale. The score is the number of rounds echoed back.
///
/// The sequence depends only on [seed]; the same seed, [playbackScale] and
/// taps at the same steps give the same run.
class LanternEchoSim {
  LanternEchoSim({this.seed = 1, this.config = const LanternConfig()})
    : _rng = math.Random(seed) {
    reset();
  }

  final int seed;
  final LanternConfig config;
  math.Random _rng;

  /// Stretches the playback (1.2 when the user asked for less motion).
  /// The sequence stays the same.
  double playbackScale = 1;

  // --- Run state ---
  LanternPhase _phase = LanternPhase.watch;
  LanternEndReason? _endReason;
  double _clock = 0;
  double _playTime = 0;
  double _accumulator = 0;
  double _phaseTime = 0;
  double _leadIn = 0;
  int _steps = 0;
  int _round = 1;
  int _score = 0;
  int _hearts = 0;
  int _mistakes = 0;
  int _echoed = 0;
  int _shown = 0;
  int _entered = 0;
  int _finaleLit = 0;
  bool _replay = false;
  final List<Lantern> _course = [];
  final List<double> _litFrom = List.filled(Lantern.values.length, -1);
  final List<double> _litUntil = List.filled(Lantern.values.length, -1);
  Lantern? _wrong;
  double _mistakeAt = -10;
  double _roundDoneAt = -10;
  final List<LanternEvent> _events = [];

  LanternPhase get phase => _phase;
  LanternEndReason? get endReason => _endReason;
  bool get isOver => _phase == LanternPhase.over;

  /// Total simulated time, including the pauses between rounds and the
  /// finale.
  double get clock => _clock;
  int get steps => _steps;

  /// Time played before the finale.
  double get playTime => _playTime;

  /// Whole seconds played, for the play record.
  int get durationSeconds => _playTime.round();

  /// The round being played: the sequence's length.
  int get round => _round;

  /// Rounds echoed back: the longest sequence repeated.
  int get score => _score;
  int get hearts => _hearts;
  int get mistakes => _mistakes;

  /// Right lanterns tapped over the whole run.
  int get echoed => _echoed;

  /// The sequence of this round.
  List<Lantern> get sequence => List.unmodifiable(_course.take(_round));

  /// Every step a perfect run would play, in order (the first [round] are
  /// the current sequence).
  List<Lantern> get course => List.unmodifiable(_course);

  /// Lanterns of the sequence lit so far in this playback.
  int get shown => _shown;

  /// Lanterns of the sequence echoed back so far this round.
  int get entered => _entered;

  /// Steps shown (while the lanterns play) or entered (the player's turn)
  /// so far, for the progress dots.
  int get progress => switch (_phase) {
    LanternPhase.watch => _shown,
    LanternPhase.input || LanternPhase.mistake => _entered,
    LanternPhase.roundComplete => _round,
    LanternPhase.finale || LanternPhase.over => 0,
  };

  /// The playback after the last mistake is running (or next).
  bool get replaying => _replay;

  /// Seconds into the current phase.
  double get phaseTime => _phaseTime;

  /// The wrong lantern of the last mistake.
  Lantern? get wrong => _wrong;

  /// Clock of the last mistake and of the last round echoed back.
  double get mistakeAt => _mistakeAt;
  double get roundDoneAt => _roundDoneAt;

  /// Whether taps count right now.
  bool get acceptsInput => _phase == LanternPhase.input;

  /// Whether [lantern] is lit.
  bool isLit(Lantern lantern) =>
      _clock >= _litFrom[lantern.index] && _clock < _litUntil[lantern.index];

  /// Clock at which [lantern] last lit, and until when it stays lit
  /// (infinite in the finale).
  double litFrom(Lantern lantern) => _litFrom[lantern.index];
  double litUntil(Lantern lantern) => _litUntil[lantern.index];

  /// Bitmask of the lit lanterns.
  int get litMask {
    var mask = 0;
    for (final l in Lantern.values) {
      if (isLit(l)) mask |= 1 << l.index;
    }
    return mask;
  }

  /// Seconds into the finale (its whole length once over).
  double get finaleElapsed => switch (_phase) {
    LanternPhase.finale => _phaseTime,
    LanternPhase.over => _endReason == null ? 0 : config.finaleTime,
    _ => 0,
  };

  /// All four lanterns glow together at the end of the finale.
  bool get glowingTogether =>
      _endReason != null &&
      finaleElapsed >= Lantern.values.length * config.finaleStep - 1e-9;

  /// How long each lantern stays lit in [round]'s playback, before
  /// [playbackScale].
  double litTimeFor(int round) => _ease(config.startLit, config.minLit, round);

  /// The dark gap after each lantern in [round]'s playback, before
  /// [playbackScale].
  double gapTimeFor(int round) => _ease(config.startGap, config.minGap, round);

  double _ease(double from, double to, int round) {
    final span = math.max(1, config.easeRounds - 1);
    final u = ((round - 1) / span).clamp(0.0, 1.0);
    return from + (to - from) * u;
  }

  /// This round's lit time and gap, with [playbackScale].
  double get litTime => litTimeFor(_round) * playbackScale;
  double get gapTime => gapTimeFor(_round) * playbackScale;

  /// Starts over with the same seed.
  void reset() {
    _rng = math.Random(seed);
    _course
      ..clear()
      ..addAll(_generate(config.maxRounds));
    _phase = LanternPhase.watch;
    _endReason = null;
    _clock = 0;
    _playTime = 0;
    _accumulator = 0;
    _phaseTime = 0;
    _leadIn = config.firstLeadIn;
    _steps = 0;
    _round = 1;
    _score = 0;
    _hearts = config.hearts;
    _mistakes = 0;
    _echoed = 0;
    _shown = 0;
    _entered = 0;
    _finaleLit = 0;
    _replay = false;
    _litFrom.fillRange(0, _litFrom.length, -1);
    _litUntil.fillRange(0, _litUntil.length, -1);
    _wrong = null;
    _mistakeAt = -10;
    _roundDoneAt = -10;
    _events
      ..clear()
      ..add(const LanternEvent(LanternEventType.watch, round: 1));
  }

  /// Every step draws the same two numbers, so the course depends only on
  /// the seed. A third lantern in a row is swapped for one of the others.
  List<Lantern> _generate(int count) {
    final out = <Lantern>[];
    const n = 4;
    for (var i = 0; i < count; i++) {
      final a = _rng.nextInt(n);
      final b = _rng.nextInt(n - 1);
      var pick = a;
      if (out.length >= 2 &&
          out[out.length - 1].index == pick &&
          out[out.length - 2].index == pick) {
        pick = (a + 1 + b) % n;
      }
      out.add(Lantern.values[pick]);
    }
    return out;
  }

  /// The player taps [lantern]. Counts only on the player's turn; while the
  /// lanterns play (or are about to) it is ignored with a
  /// [LanternEventType.wait].
  void tap(Lantern lantern) {
    switch (_phase) {
      case LanternPhase.watch:
      case LanternPhase.roundComplete:
      case LanternPhase.mistake:
        _events.add(
          LanternEvent(LanternEventType.wait, lantern: lantern, round: _round),
        );
        return;
      case LanternPhase.finale:
      case LanternPhase.over:
        return;
      case LanternPhase.input:
        break;
    }
    final expected = _course[_entered];
    if (lantern != expected) {
      _mistake(lantern, expected);
      return;
    }
    final index = _entered;
    _entered++;
    _echoed++;
    _light(lantern, _clock + config.tapLit);
    _events.add(
      LanternEvent(
        LanternEventType.echo,
        lantern: lantern,
        index: index,
        round: _round,
      ),
    );
    if (_entered >= _round) {
      _score = _round;
      _roundDoneAt = _clock;
      _setPhase(LanternPhase.roundComplete);
      _events.add(LanternEvent(LanternEventType.roundComplete, round: _round));
    }
  }

  void _mistake(Lantern lantern, Lantern expected) {
    _hearts = math.max(0, _hearts - 1);
    _mistakes++;
    _wrong = lantern;
    _mistakeAt = _clock;
    // Whatever was still lit goes dark.
    for (final l in Lantern.values) {
      if (_litUntil[l.index] > _clock) _litUntil[l.index] = _clock;
    }
    _setPhase(LanternPhase.mistake);
    _events.add(
      LanternEvent(
        LanternEventType.mistake,
        lantern: lantern,
        expected: expected,
        index: _entered,
        round: _round,
      ),
    );
  }

  void _light(Lantern lantern, double until) {
    _litFrom[lantern.index] = _clock;
    _litUntil[lantern.index] = until;
  }

  void _setPhase(LanternPhase phase) {
    _phase = phase;
    _phaseTime = 0;
  }

  /// Advances by [dt] seconds in fixed steps (at most a quarter second at a
  /// time, so a long frame does not fast-forward the playback).
  void advance(double dt) {
    if (dt <= 0) return;
    _accumulator += math.min(dt, 0.25);
    while (_accumulator >= config.step) {
      _accumulator -= config.step;
      step();
    }
  }

  /// Returns and clears the events since the last call.
  List<LanternEvent> takeEvents() {
    if (_events.isEmpty) return const [];
    final out = List<LanternEvent>.of(_events);
    _events.clear();
    return out;
  }

  /// One fixed step.
  void step() {
    if (_phase == LanternPhase.over) return;
    final h = config.step;
    _steps++;
    _clock += h;
    _phaseTime += h;
    if (_phase != LanternPhase.finale) _playTime += h;

    switch (_phase) {
      case LanternPhase.watch:
        _watchStep();
      case LanternPhase.input:
        break;
      case LanternPhase.roundComplete:
        if (_phaseTime >= config.roundPause - 1e-9) {
          if (_score >= config.maxRounds) {
            _startFinale(LanternEndReason.perfect);
          } else {
            _round++;
            _startWatch(replay: false);
          }
        }
      case LanternPhase.mistake:
        if (_phaseTime >= config.mistakePause - 1e-9) {
          if (_hearts <= 0) {
            _startFinale(LanternEndReason.hearts);
          } else {
            _startWatch(replay: true);
          }
        }
      case LanternPhase.finale:
        _finaleStep();
      case LanternPhase.over:
        break;
    }
  }

  void _startWatch({required bool replay}) {
    _setPhase(LanternPhase.watch);
    _leadIn = config.leadIn;
    _shown = 0;
    _entered = 0;
    _replay = replay;
    _events.add(
      LanternEvent(LanternEventType.watch, round: _round, replay: replay),
    );
  }

  /// Lights each lantern of the sequence in turn; the player's turn starts
  /// when the last one dims.
  void _watchStep() {
    final lit = litTime;
    final period = lit + gapTime;
    final t = _phaseTime - _leadIn;
    if (t < -1e-9) return;
    while (_shown < _round && t >= _shown * period - 1e-9) {
      final lantern = _course[_shown];
      // Dims exactly [lit] after its start, whatever the step grid.
      final late = math.max(0.0, t - _shown * period);
      _light(lantern, _clock - late + lit);
      _events.add(
        LanternEvent(
          LanternEventType.show,
          lantern: lantern,
          index: _shown,
          round: _round,
          replay: _replay,
        ),
      );
      _shown++;
    }
    if (_shown >= _round && t >= (_round - 1) * period + lit - 1e-9) {
      // The last lantern has dimmed (whatever the rounding).
      for (final l in Lantern.values) {
        _litUntil[l.index] = math.min(_litUntil[l.index], _clock);
      }
      _setPhase(LanternPhase.input);
      _entered = 0;
      _events.add(LanternEvent(LanternEventType.yourTurn, round: _round));
    }
  }

  void _startFinale(LanternEndReason reason) {
    _endReason = reason;
    _setPhase(LanternPhase.finale);
    _finaleLit = 0;
    for (final l in Lantern.values) {
      _litUntil[l.index] = math.min(_litUntil[l.index], _clock);
    }
    _events.add(LanternEvent(LanternEventType.finale, round: _round));
  }

  void _finaleStep() {
    final c = config;
    while (_finaleLit < Lantern.values.length &&
        _phaseTime >= _finaleLit * c.finaleStep - 1e-9) {
      final lantern = Lantern.values[_finaleLit];
      _light(lantern, double.infinity);
      _events.add(
        LanternEvent(
          LanternEventType.finaleLight,
          lantern: lantern,
          index: _finaleLit,
          round: _round,
        ),
      );
      _finaleLit++;
    }
    if (_phaseTime >= c.finaleTime - 1e-9) {
      _phase = LanternPhase.over;
      _events.add(LanternEvent(LanternEventType.finish, round: _round));
    }
  }
}
