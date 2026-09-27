import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/games/lantern/lantern_sim.dart';

/// Steps until [done] (or [seconds] pass), collecting the events.
List<LanternEvent> runUntil(
  LanternEchoSim sim,
  bool Function(LanternEchoSim sim) done, {
  double seconds = 60,
}) {
  final events = <LanternEvent>[...sim.takeEvents()];
  final steps = (seconds / sim.config.step).round();
  for (var i = 0; i < steps && !done(sim) && !sim.isOver; i++) {
    sim.step();
    events.addAll(sim.takeEvents());
  }
  return events;
}

/// Plays the sequence until it is the player's turn.
List<LanternEvent> watch(LanternEchoSim sim) =>
    runUntil(sim, (s) => s.phase == LanternPhase.input);

/// Taps the whole sequence back.
List<LanternEvent> echo(LanternEchoSim sim) {
  final events = <LanternEvent>[];
  for (final lantern in sim.sequence) {
    sim.tap(lantern);
    events.addAll(sim.takeEvents());
  }
  return events;
}

/// A lantern that is not [lantern].
Lantern other(Lantern lantern) =>
    Lantern.values[(lantern.index + 1) % Lantern.values.length];

/// Taps the wrong lantern first.
List<LanternEvent> miss(LanternEchoSim sim) {
  sim.tap(other(sim.sequence[sim.entered]));
  return sim.takeEvents();
}

/// Plays rounds perfectly until [rounds] are echoed back.
void playRounds(LanternEchoSim sim, int rounds) {
  while (sim.score < rounds && !sim.isOver) {
    watch(sim);
    echo(sim);
    runUntil(
      sim,
      (s) => s.phase == LanternPhase.watch || s.phase == LanternPhase.finale,
    );
  }
}

Iterable<LanternEventType> types(List<LanternEvent> events) =>
    events.map((e) => e.type);

void main() {
  group('Lantern Echo rules', () {
    test('the same seed gives the same run', () {
      List<String> play(int seed) {
        final sim = LanternEchoSim(seed: seed);
        final log = <String>[];
        for (var r = 0; r < 6; r++) {
          log.addAll(watch(sim).map((e) => '$e'));
          log.addAll(echo(sim).map((e) => '$e'));
          log.addAll(
            runUntil(
              sim,
              (s) => s.phase == LanternPhase.watch,
            ).map((e) => '$e'),
          );
        }
        log.add('${sim.clock.toStringAsFixed(4)} ${sim.score}');
        return log;
      }

      expect(play(42), play(42));
      expect(LanternEchoSim(seed: 42).course, LanternEchoSim(seed: 42).course);
      expect(
        LanternEchoSim(seed: 42).course,
        isNot(LanternEchoSim(seed: 43).course),
      );
      // Starting over replays the same run.
      final sim = LanternEchoSim(seed: 7);
      final course = sim.course;
      playRounds(sim, 3);
      sim.reset();
      expect(sim.course, course);
      expect(sim.round, 1);
      expect(sim.score, 0);
      expect(sim.hearts, 3);
    });

    test('round 1 plays one lantern; each round adds exactly one', () {
      final sim = LanternEchoSim(seed: 3);
      expect(sim.phase, LanternPhase.watch);
      expect(sim.round, 1);
      expect(sim.sequence, hasLength(1));
      final course = sim.course;
      expect(course, hasLength(sim.config.maxRounds));

      for (var round = 1; round <= 8; round++) {
        final events = watch(sim);
        final shows = events.where((e) => e.type == LanternEventType.show);
        expect(shows, hasLength(round), reason: 'round $round');
        expect(shows.map((e) => e.lantern), course.take(round));
        expect(types(events).last, LanternEventType.yourTurn);
        expect(sim.sequence, course.take(round));
        // The earlier steps never change.
        echo(sim);
        expect(sim.score, round);
        runUntil(sim, (s) => s.phase == LanternPhase.watch);
        expect(sim.round, round + 1);
        expect(sim.sequence, hasLength(round + 1));
      }
    });

    test('never the same lantern three times in a row', () {
      for (var seed = 0; seed < 400; seed++) {
        final course = LanternEchoSim(seed: seed).course;
        for (var i = 2; i < course.length; i++) {
          expect(
            course[i] == course[i - 1] && course[i] == course[i - 2],
            isFalse,
            reason: 'seed $seed at $i: $course',
          );
        }
      }
      // Still random: every lantern shows up, and pairs do happen.
      final all = [
        for (var seed = 0; seed < 50; seed++)
          ...LanternEchoSim(seed: seed).course,
      ];
      for (final lantern in Lantern.values) {
        expect(all.where((l) => l == lantern).length, greaterThan(150));
      }
      var pairs = 0;
      for (var i = 1; i < all.length; i++) {
        if (all[i] == all[i - 1]) pairs++;
      }
      expect(pairs, greaterThan(50));
    });

    test('playback eases from 650/250 ms to 420/180 ms by round 10', () {
      final sim = LanternEchoSim();
      final c = sim.config;
      expect(sim.litTimeFor(1), closeTo(0.65, 1e-9));
      expect(sim.gapTimeFor(1), closeTo(0.25, 1e-9));
      expect(sim.litTimeFor(10), closeTo(0.42, 1e-9));
      expect(sim.gapTimeFor(10), closeTo(0.18, 1e-9));
      for (final round in [11, 15, 20, 40]) {
        expect(sim.litTimeFor(round), closeTo(c.minLit, 1e-9));
        expect(sim.gapTimeFor(round), closeTo(c.minGap, 1e-9));
      }
      for (var round = 2; round <= 10; round++) {
        expect(sim.litTimeFor(round), lessThan(sim.litTimeFor(round - 1)));
        expect(sim.gapTimeFor(round), lessThan(sim.gapTimeFor(round - 1)));
      }

      // Each lantern really stays lit that long, and dims for the gap.
      final timed = LanternEchoSim(seed: 5);
      playRounds(timed, 3);
      expect(timed.round, 4);
      final lit = timed.litTimeFor(4);
      final gap = timed.gapTimeFor(4);
      final starts = <double>[];
      final litSteps = <int>[];
      var wasLit = false;
      runUntil(timed, (s) {
        final now = s.litMask != 0;
        if (now && !wasLit) {
          starts.add(s.clock);
          litSteps.add(0);
        }
        if (now) litSteps[litSteps.length - 1]++;
        wasLit = now;
        return s.phase == LanternPhase.input;
      });
      expect(starts, hasLength(4));
      for (var i = 1; i < starts.length; i++) {
        expect(starts[i] - starts[i - 1], closeTo(lit + gap, c.step * 1.5));
      }
      for (final steps in litSteps) {
        expect(steps * c.step, closeTo(lit, c.step * 1.5));
      }

      // Reduced motion plays a little slower.
      final slow = LanternEchoSim(seed: 5)..playbackScale = 1.2;
      expect(slow.litTime, closeTo(0.65 * 1.2, 1e-9));
      expect(slow.gapTime, closeTo(0.25 * 1.2, 1e-9));
      final normalWatch = LanternEchoSim(seed: 5);
      watch(normalWatch);
      watch(slow);
      expect(slow.clock, greaterThan(normalWatch.clock));
      expect(slow.sequence, normalWatch.sequence);
    });

    test('taps while the lanterns play are ignored', () {
      final sim = LanternEchoSim(seed: 11);
      sim.takeEvents();
      // Before and during the playback.
      final first = sim.sequence.first;
      sim.tap(first);
      expect(types(sim.takeEvents()), [LanternEventType.wait]);
      runUntil(sim, (s) => s.litMask != 0);
      sim.tap(first);
      sim.tap(other(first));
      final events = sim.takeEvents();
      expect(types(events), [LanternEventType.wait, LanternEventType.wait]);
      expect(events.last.lantern, other(first));
      expect(sim.entered, 0);
      expect(sim.hearts, 3);
      expect(sim.echoed, 0);
      expect(sim.phase, LanternPhase.watch);

      // It is the player's turn once the last lantern dims.
      watch(sim);
      expect(sim.litMask, 0);
      expect(sim.acceptsInput, isTrue);
    });

    test('a correct sequence completes the round and scores +1', () {
      final sim = LanternEchoSim(seed: 21);
      playRounds(sim, 2);
      expect(sim.round, 3);
      watch(sim);
      final seq = sim.sequence;
      expect(seq, hasLength(3));

      sim.tap(seq[0]);
      var events = sim.takeEvents();
      expect(types(events), [LanternEventType.echo]);
      expect(events.single.lantern, seq[0]);
      expect(sim.isLit(seq[0]), isTrue, reason: 'a tap lights it briefly');
      expect(sim.entered, 1);
      expect(sim.progress, 1);
      expect(sim.score, 2);

      // No time limit on the player's turn.
      runUntil(sim, (_) => false, seconds: 30);
      expect(sim.phase, LanternPhase.input);
      expect(sim.isLit(seq[0]), isFalse);

      sim.tap(seq[1]);
      sim.tap(seq[2]);
      events = sim.takeEvents();
      expect(types(events), [
        LanternEventType.echo,
        LanternEventType.echo,
        LanternEventType.roundComplete,
      ]);
      expect(sim.score, 3);
      expect(sim.echoed, 1 + 2 + 3);
      expect(sim.phase, LanternPhase.roundComplete);
      expect(sim.progress, 3);
      final doneAt = sim.clock;

      // Taps during the short pause are ignored; then the next round plays.
      sim.tap(seq[0]);
      expect(types(sim.takeEvents()), [LanternEventType.wait]);
      final next = runUntil(sim, (s) => s.phase == LanternPhase.watch);
      expect(next.single.type, LanternEventType.watch);
      expect(next.single.replay, isFalse);
      expect(sim.clock - doneAt, closeTo(sim.config.roundPause, 0.01));
      expect(sim.round, 4);
      expect(sim.score, 3);
    });

    test('a mistake costs a heart and replays the same sequence', () {
      final sim = LanternEchoSim(seed: 8);
      playRounds(sim, 3);
      watch(sim);
      final seq = sim.sequence;
      expect(seq, hasLength(4));
      sim.tap(seq[0]);
      sim.takeEvents();

      final events = miss(sim);
      expect(types(events), [LanternEventType.mistake]);
      expect(events.single.expected, seq[1]);
      expect(events.single.lantern, other(seq[1]));
      expect(sim.hearts, 2);
      expect(sim.mistakes, 1);
      expect(sim.phase, LanternPhase.mistake);
      expect(sim.wrong, other(seq[1]));
      expect(sim.litMask, 0, reason: 'the lanterns go dark');
      expect(sim.score, 3);

      final replay = runUntil(sim, (s) => s.phase == LanternPhase.input);
      expect(replay.first.type, LanternEventType.watch);
      expect(replay.first.replay, isTrue);
      final shows = replay.where((e) => e.type == LanternEventType.show);
      expect(shows.map((e) => e.lantern), seq, reason: 'the same sequence');
      expect(sim.round, 4, reason: 'no longer');
      expect(sim.sequence, seq);
      expect(sim.entered, 0);

      // Retrying the round works as before.
      echo(sim);
      expect(sim.score, 4);
      runUntil(sim, (s) => s.phase == LanternPhase.watch);
      expect(sim.round, 5);
      expect(sim.hearts, 2);
    });

    test('losing every heart ends the run with the finale', () {
      final sim = LanternEchoSim(seed: 13);
      playRounds(sim, 4);
      for (var heart = 3; heart > 0; heart--) {
        watch(sim);
        expect(sim.hearts, heart);
        miss(sim);
        expect(sim.hearts, heart - 1);
        if (heart > 1) {
          runUntil(sim, (s) => s.phase == LanternPhase.watch);
          expect(sim.replaying, isTrue);
        }
      }
      expect(sim.hearts, 0);
      expect(sim.phase, LanternPhase.mistake);
      final events = runUntil(sim, (s) => s.isOver);
      expect(sim.isOver, isTrue);
      expect(sim.endReason, LanternEndReason.hearts);
      expect(sim.score, 4);
      expect(types(events).first, LanternEventType.finale);
      expect(types(events).last, LanternEventType.finish);
      expect(
        events
            .where((e) => e.type == LanternEventType.finaleLight)
            .map((e) => e.lantern),
        Lantern.values,
      );
      expect(sim.durationSeconds, greaterThan(0));
    });

    test('a perfect run ends after round 20', () {
      final sim = LanternEchoSim(seed: 99);
      final c = sim.config;
      playRounds(sim, c.maxRounds - 1);
      expect(sim.round, c.maxRounds);
      watch(sim);
      expect(sim.sequence, hasLength(c.maxRounds));
      echo(sim);
      expect(sim.score, c.maxRounds);
      final events = runUntil(sim, (s) => s.isOver);
      expect(sim.endReason, LanternEndReason.perfect);
      expect(sim.round, c.maxRounds, reason: 'no round 21');
      expect(types(events), isNot(contains(LanternEventType.watch)));
      expect(types(events), contains(LanternEventType.finale));
      expect(sim.hearts, 3);
      expect(sim.echoed, c.maxRounds * (c.maxRounds + 1) ~/ 2);
    });

    test('the finale lights the lanterns one by one, then together', () {
      const config = LanternConfig(hearts: 1);
      final sim = LanternEchoSim(seed: 4, config: config);
      watch(sim);
      miss(sim);
      runUntil(sim, (s) => s.phase == LanternPhase.finale);
      expect(sim.phase, LanternPhase.finale);
      final finaleStart = sim.clock;
      final litAt = <Lantern, double>{};
      var together = -1.0;
      final events = runUntil(sim, (s) {
        for (final l in Lantern.values) {
          if (s.isLit(l)) litAt.putIfAbsent(l, () => s.clock - finaleStart);
        }
        if (together < 0 && s.glowingTogether) {
          together = s.clock - finaleStart;
          expect(s.litMask, 15, reason: 'all four lit');
        }
        return s.isOver;
      });
      expect(litAt.keys, Lantern.values, reason: 'in order');
      for (var i = 1; i < Lantern.values.length; i++) {
        expect(
          litAt[Lantern.values[i]]! - litAt[Lantern.values[i - 1]]!,
          closeTo(config.finaleStep, 0.01),
        );
      }
      expect(together, closeTo(4 * config.finaleStep, 0.01));
      expect(sim.clock - finaleStart, closeTo(config.finaleTime, 0.01));
      expect(types(events).last, LanternEventType.finish);

      // Then over: nothing moves or counts any more.
      expect(sim.isOver, isTrue);
      expect(sim.glowingTogether, isTrue);
      final clock = sim.clock;
      sim
        ..tap(Lantern.leaf)
        ..step()
        ..advance(1);
      expect(sim.takeEvents(), isEmpty);
      expect(sim.clock, clock);
    });

    test('advance runs whole steps and caps long frames', () {
      final sim = LanternEchoSim(seed: 2);
      sim.advance(sim.config.step * 10.5);
      expect(sim.steps, 10);
      sim.advance(5);
      expect(sim.steps, 10 + (0.25 / sim.config.step).floor());
    });
  });
}
