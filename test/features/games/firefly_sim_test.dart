import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/games/firefly/firefly_sim.dart';

/// A running sim where nothing spawns by itself (things are dropped).
FireflySim quiet({int seed = 1}) =>
    FireflySim(seed: seed, config: const FireflyConfig(firstSpawn: 1000))
      ..start();

/// Steps [seconds] of simulated time, collecting the events.
List<FireflyEvent> run(FireflySim sim, double seconds) {
  final events = <FireflyEvent>[];
  final steps = (seconds / sim.config.step).round();
  for (var i = 0; i < steps; i++) {
    sim.step();
    events.addAll(sim.takeEvents());
  }
  return events;
}

/// Drops [kind] over the middle of the catch area and steps until it is
/// caught.
List<FireflyEvent> catchOne(FireflySim sim, FireflyKind kind) {
  final thing = sim.drop(
    kind,
    x: (sim.catchLeft + sim.catchRight) / 2,
    y: sim.config.fallDistance - 20,
  );
  final events = <FireflyEvent>[];
  for (var i = 0; i < 1000 && sim.things.contains(thing); i++) {
    sim.step();
    events.addAll(sim.takeEvents());
  }
  expect(sim.things, isNot(contains(thing)), reason: 'caught');
  return events;
}

/// Drops [kind] far from Pip and steps until it has gone past the jar.
List<FireflyEvent> missOne(FireflySim sim, FireflyKind kind) {
  final c = sim.config;
  final x = sim.pipX > c.width / 2 ? 4.0 : c.width - 4;
  final thing = sim.drop(kind, x: x, y: c.fallDistance - 20);
  final events = <FireflyEvent>[];
  for (var i = 0; i < 1000 && thing.state == FallingState.falling; i++) {
    sim.step();
    events.addAll(sim.takeEvents());
  }
  expect(thing.state, isNot(FallingState.falling));
  return events;
}

Iterable<FireflyEventType> types(List<FireflyEvent> events) =>
    events.map((e) => e.type);

void main() {
  group('Firefly Catch rules', () {
    test('waits for the first input, then runs', () {
      final sim = FireflySim(seed: 3);
      run(sim, 3);
      expect(sim.phase, FireflyPhase.ready);
      expect(sim.elapsed, 0);
      expect(sim.things, isEmpty);
      expect(sim.timeLeft, 60);

      sim.setTarget(40);
      final events = run(sim, 1);
      expect(sim.phase, FireflyPhase.running);
      expect(types(events), contains(FireflyEventType.start));
      expect(sim.elapsed, closeTo(1, 1e-6));
      expect(sim.things, isNotEmpty, reason: 'the first firefly appeared');
    });

    test('a drag glides Pip to the finger, eased and under the cap', () {
      final sim = quiet();
      final c = sim.config;
      sim.setTarget(20);
      var top = 0.0;
      var firstStep = 0.0;
      for (var i = 0; i < 360; i++) {
        sim.step();
        if (i == 0) firstStep = sim.pipVx.abs();
        top = math.max(top, sim.pipVx.abs());
      }
      expect(firstStep, lessThan(c.pipMaxSpeed * 0.2), reason: 'eases in');
      expect(top, lessThanOrEqualTo(c.pipMaxSpeed + 1e-9));
      expect(top, greaterThan(c.pipMaxSpeed * 0.9), reason: 'long glide');
      expect(sim.pipX, closeTo(20, 0.1));
      expect(sim.pipVx, 0, reason: 'settled on the target');

      // Targets outside the field stop at its edge.
      sim.setTarget(1000);
      run(sim, 3);
      expect(sim.pipX, c.maxPipX);
      expect(sim.catchRight, lessThanOrEqualTo(c.width));
      sim.setTarget(-1000);
      run(sim, 3);
      expect(sim.pipX, c.minPipX);
    });

    test('taps step Pip and arrow keys glide at top speed', () {
      final sim = quiet();
      final c = sim.config;
      final start = sim.pipX;
      sim.nudge(1);
      run(sim, 1);
      expect(sim.pipX, closeTo(start + c.nudgeDistance, 0.1));
      sim
        ..nudge(-1)
        ..nudge(-1);
      run(sim, 1);
      expect(sim.pipX, closeTo(start - c.nudgeDistance, 0.1));

      sim.setDirection(1);
      run(sim, 0.5);
      expect(sim.pipVx, closeTo(c.pipMaxSpeed, 1));
      sim.setDirection(0);
      run(sim, 0.5);
      expect(sim.pipVx.abs(), lessThan(1), reason: 'slows to a stop');
    });

    test('a firefly scores 1 and a golden mote 3', () {
      final sim = quiet();
      var events = catchOne(sim, FireflyKind.firefly);
      final caught = events.singleWhere(
        (e) => e.type == FireflyEventType.caught,
      );
      expect(caught.kind, FireflyKind.firefly);
      expect(caught.points, 1);
      expect(sim.score, 1);
      expect(sim.firefliesCaught, 1);

      events = catchOne(sim, FireflyKind.golden);
      expect(
        events.singleWhere((e) => e.type == FireflyEventType.caught).points,
        3,
      );
      expect(sim.score, 4);
      expect(sim.goldenCaught, 1);
      expect(sim.caught, 2);
      expect(sim.streak, 2);
    });

    test('things reaching the jar side are caught too', () {
      final sim = quiet();
      final c = sim.config;
      // Just inside the jar's right edge and Pip's left side.
      for (final x in [sim.catchRight + 2, sim.catchLeft - 2]) {
        final thing = sim.drop(
          FireflyKind.firefly,
          x: x,
          y: c.fallDistance - 10,
        );
        run(sim, 1);
        expect(sim.things, isNot(contains(thing)), reason: 'x $x');
      }
      expect(sim.score, 2);
    });

    test('five in a row light the jar: the next five count double', () {
      final sim = quiet();
      for (var i = 0; i < 4; i++) {
        catchOne(sim, FireflyKind.firefly);
      }
      expect(sim.streak, 4);
      expect(sim.glowing, isFalse);
      final fifth = catchOne(sim, FireflyKind.firefly);
      expect(types(fifth), contains(FireflyEventType.glow));
      expect(sim.glowing, isTrue);
      expect(sim.glowLeft, 5);
      expect(sim.score, 5, reason: 'the fifth still counts once');

      final doubled = catchOne(sim, FireflyKind.firefly);
      expect(
        doubled.singleWhere((e) => e.type == FireflyEventType.caught).points,
        2,
      );
      final golden = catchOne(sim, FireflyKind.golden);
      expect(
        golden.singleWhere((e) => e.type == FireflyEventType.caught).points,
        6,
      );
      expect(sim.score, 5 + 2 + 6);
      expect(sim.glowLeft, 3);

      // A miss ends the streak but not an earned glow.
      missOne(sim, FireflyKind.firefly);
      expect(sim.glowLeft, 3);
      catchOne(sim, FireflyKind.firefly);
      catchOne(sim, FireflyKind.firefly);
      final last = catchOne(sim, FireflyKind.firefly);
      expect(types(last), contains(FireflyEventType.glowEnd));
      expect(sim.glowing, isFalse);
      expect(sim.score, 5 + 2 + 6 + 2 + 2 + 2);
      expect(sim.streak, 0);
      catchOne(sim, FireflyKind.firefly);
      expect(sim.score, 20, reason: 'single again');
      expect(sim.streak, 1);
    });

    test('a missed firefly or a caught puff ends the streak', () {
      final sim = quiet();
      for (var i = 0; i < 3; i++) {
        catchOne(sim, FireflyKind.firefly);
      }
      expect(sim.streak, 3);
      final miss = missOne(sim, FireflyKind.firefly);
      expect(types(miss), contains(FireflyEventType.miss));
      expect(sim.streak, 0);
      expect(sim.misses, 1);
      expect(sim.score, 3, reason: 'nothing is taken away');

      catchOne(sim, FireflyKind.firefly);
      catchOne(sim, FireflyKind.firefly);
      expect(sim.streak, 2);
      final puff = catchOne(sim, FireflyKind.puff);
      expect(types(puff), contains(FireflyEventType.puff));
      expect(types(puff), isNot(contains(FireflyEventType.caught)));
      expect(sim.streak, 0);
      expect(sim.score, 5, reason: 'a puff scores nothing');
      expect(sim.puffsCaught, 1);
      expect(sim.caught, 5);
    });

    test('a missed golden mote or a passing puff keep the streak', () {
      final sim = quiet();
      catchOne(sim, FireflyKind.firefly);
      catchOne(sim, FireflyKind.firefly);
      missOne(sim, FireflyKind.golden);
      expect(sim.streak, 2);
      final puff = missOne(sim, FireflyKind.puff);
      expect(types(puff), isNot(contains(FireflyEventType.miss)));
      expect(sim.streak, 2);
      expect(sim.yawning, isFalse);
    });

    test('a missed firefly settles in the grass and fades', () {
      final sim = quiet();
      final c = sim.config;
      final thing = sim.drop(FireflyKind.firefly, x: 4, y: c.fallDistance);
      for (var i = 0; i < 1000 && thing.state != FallingState.settled; i++) {
        sim.step();
      }
      expect(thing.state, FallingState.settled);
      expect(thing.y, greaterThan(c.groundY));
      expect(sim.things, contains(thing));
      run(sim, c.settleTime + 0.1);
      expect(sim.things, isNot(contains(thing)));
    });

    test('a caught puff makes Pip yawn: half speed for two seconds', () {
      final sim = quiet();
      final c = sim.config;
      sim.setTarget(c.minPipX);
      run(sim, 3);
      catchOne(sim, FireflyKind.puff);
      expect(sim.yawning, isTrue);
      expect(sim.yawnLeft, closeTo(c.yawnTime, 0.02));
      expect(sim.maxSpeed, c.pipMaxSpeed * c.yawnSpeedFactor);

      sim.setTarget(c.maxPipX);
      var top = 0.0;
      while (sim.yawning) {
        sim.step();
        if (sim.yawning) top = math.max(top, sim.pipVx.abs());
      }
      expect(top, lessThanOrEqualTo(c.pipMaxSpeed * 0.5 + 1e-9));
      expect(top, greaterThan(c.pipMaxSpeed * 0.45));
      expect(sim.pipX, lessThan(c.maxPipX - 20), reason: 'still on its way');
      var after = 0.0;
      for (var i = 0; i < 60; i++) {
        sim.step();
        after = math.max(after, sim.pipVx.abs());
      }
      expect(after, greaterThan(c.pipMaxSpeed * 0.6), reason: 'awake again');
    });

    test('spawns come faster and fall faster over the run', () {
      final sim = FireflySim(seed: 4);
      final c = sim.config;
      expect(sim.spawnInterval, c.startInterval);
      expect(sim.fallSpeedFactor, 1);
      sim.start();
      final born = <int, (double, FallingThing)>{};
      final intervals = <double, double>{};
      while (sim.running) {
        sim.step();
        for (final t in sim.things) {
          born.putIfAbsent(t.id, () => (sim.elapsed, t));
        }
        for (final at in [30.0, 59.0]) {
          if (!intervals.containsKey(at) && sim.elapsed >= at) {
            intervals[at] = sim.spawnInterval;
            expect(
              sim.fallSpeedFactor,
              closeTo(1 + c.speedRamp * at / c.duration, 0.01),
            );
          }
        }
      }
      expect(intervals[30], closeTo(0.85, 0.01));
      expect(intervals[59], closeTo(0.51, 0.01));

      int spawnedBetween(double from, double to) =>
          born.values.where((b) => b.$1 >= from && b.$1 < to).length;
      expect(spawnedBetween(0, 10), inInclusiveRange(7, 10));
      expect(spawnedBetween(50, 60), inInclusiveRange(16, 21));

      double meanFireflySpeed(double from, double to) {
        final speeds = [
          for (final (at, t) in born.values)
            if (at >= from && at < to && t.kind == FireflyKind.firefly) t.speed,
        ];
        return speeds.reduce((a, b) => a + b) / speeds.length;
      }

      expect(
        meanFireflySpeed(45, 60) / meanFireflySpeed(0, 15),
        closeTo(1 + c.speedRamp * 0.75, 0.08),
      );
    });

    test('puffs come from 15 s on; about one spawn in 12 is golden', () {
      var total = 0;
      var golden = 0;
      var puffs = 0;
      for (var seed = 1; seed <= 20; seed++) {
        final sim = FireflySim(seed: seed)..start();
        final seen = <int>{};
        while (sim.running) {
          sim.step();
          for (final t in sim.things) {
            if (!seen.add(t.id)) continue;
            total++;
            if (t.kind == FireflyKind.golden) golden++;
            if (t.kind == FireflyKind.puff) {
              puffs++;
              expect(sim.elapsed, greaterThanOrEqualTo(15));
            }
          }
        }
      }
      expect(golden / total, closeTo(1 / 12, 0.03));
      expect(puffs, greaterThan(20));
    });

    test('a run ends at 60 s, after the fireflies fly home', () {
      final sim = FireflySim(seed: 6)..start();
      run(sim, 59.9);
      expect(sim.phase, FireflyPhase.running);
      final events = run(sim, 0.2);
      expect(types(events), contains(FireflyEventType.timeUp));
      expect(sim.phase, FireflyPhase.finale);
      expect(sim.elapsed, 60);
      expect(sim.timeLeft, 0);
      expect(sim.durationSeconds, 60);

      // No more input or catching during the finale.
      final x = sim.pipX;
      final score = sim.score;
      sim
        ..setTarget(0)
        ..nudge(1)
        ..setDirection(-1);
      run(sim, 0.5);
      expect(sim.pipX, x);
      expect(sim.score, score);
      expect(sim.finaleProgress, closeTo(0.4, 0.02));

      final end = run(sim, 1.1);
      expect(types(end), contains(FireflyEventType.finish));
      expect(sim.isOver, isTrue);
      expect(sim.finaleProgress, 1);
      final steps = sim.steps;
      run(sim, 1);
      expect(sim.steps, steps, reason: 'nothing moves after the end');
    });

    test('nothing ends a run early', () {
      for (var seed = 1; seed <= 4; seed++) {
        // Never moving: every firefly away from Pip is missed.
        final idle = FireflySim(seed: seed)..start();
        while (idle.elapsed < 59.99) {
          idle.step();
          expect(idle.phase, FireflyPhase.running, reason: 'seed $seed');
        }
        expect(idle.misses, greaterThan(10));

        // Restless: random drags, taps and keys all run long.
        final rng = math.Random(seed);
        final busy = FireflySim(seed: seed)..start();
        while (busy.elapsed < 59.99) {
          switch (rng.nextInt(40)) {
            case 0:
              busy.setTarget(rng.nextDouble() * 260 - 30);
            case 1:
              busy.nudge(rng.nextBool() ? 1 : -1);
            case 2:
              busy.setDirection(rng.nextInt(3) - 1);
            case 3:
              busy.setTarget(null);
          }
          busy.step();
          expect(busy.phase, FireflyPhase.running, reason: 'seed $seed');
        }
        run(busy, 0.1);
        expect(busy.phase, FireflyPhase.finale);
      }
    });
  });

  group('determinism', () {
    FireflySim scripted(int seed) {
      final sim = FireflySim(seed: seed);
      for (var i = 0; i < 120 * 45; i++) {
        if (i % 97 == 0) sim.setTarget((i * 37 % 195).toDouble());
        if (i % 211 == 5) sim.nudge(i.isEven ? 1 : -1);
        if (i % 301 == 7) sim.setDirection(1);
        if (i % 301 == 60) sim.setDirection(0);
        sim.step();
      }
      return sim;
    }

    List<(int, FireflyKind, double, double)> snapshot(FireflySim sim) => [
      for (final t in sim.things) (t.id, t.kind, t.x, t.y),
    ];

    test('the same seed and inputs give the same run', () {
      final a = scripted(42);
      final b = scripted(42);
      expect(a.pipX, b.pipX);
      expect(a.score, b.score);
      expect(a.caught, b.caught);
      expect(a.misses, b.misses);
      expect(a.streak, b.streak);
      expect(a.glowLeft, b.glowLeft);
      expect(snapshot(a), snapshot(b));
      expect(a.score, greaterThan(0));
    });

    test('frame timing does not change the run', () {
      final a = FireflySim(seed: 7)..setTarget(30);
      final b = FireflySim(seed: 7)..setTarget(30);
      for (var i = 0; i < 600; i++) {
        a.advance(1 / 60);
      }
      for (var i = 0; i < 1200; i++) {
        b.advance(1 / 120);
      }
      expect(a.steps, b.steps);
      expect(a.pipX, b.pipX);
      expect(snapshot(a), snapshot(b));
    });

    test('different seeds give different skies', () {
      final a = FireflySim(seed: 1)..start();
      final b = FireflySim(seed: 2)..start();
      run(a, 5);
      run(b, 5);
      expect(snapshot(a), isNot(snapshot(b)));
    });

    test('reset replays the same sky', () {
      final sim = FireflySim(seed: 11)..start();
      run(sim, 5);
      final first = snapshot(sim);
      sim
        ..advance(0.2)
        ..reset();
      expect(sim.phase, FireflyPhase.ready);
      expect(sim.score, 0);
      expect(sim.things, isEmpty);
      sim.start();
      run(sim, 5);
      expect(snapshot(sim), first);
    });

    test('slower falls (reduced motion) change only the speed', () {
      final normal = FireflySim(seed: 5)..start();
      final slow = FireflySim(seed: 5)
        ..fallScale = 0.8
        ..start();
      run(normal, 1);
      run(slow, 1);
      final a = normal.things.first;
      final b = slow.things.first;
      expect(b.kind, a.kind);
      expect(b.x, a.x);
      expect(b.y, closeTo(a.y * 0.8, 1e-6));
    });
  });
}
