import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/games/glide/glide_sim.dart';

/// No branches of its own (tests place them).
const GlideConfig quietConfig = GlideConfig(firstPair: 1e9);

/// A running sim with no branches.
LeafGlideSim quiet({GlideConfig config = quietConfig}) =>
    LeafGlideSim(config: config)..tap();

/// Steps [seconds] of simulated time, collecting the events. [each] runs
/// before every step (to tap).
List<GlideEvent> run(
  LeafGlideSim sim,
  double seconds, {
  void Function(LeafGlideSim sim)? each,
}) {
  final events = <GlideEvent>[];
  final steps = (seconds / sim.config.step).round();
  for (var i = 0; i < steps && !sim.isOver; i++) {
    each?.call(sim);
    sim.step();
    events.addAll(sim.takeEvents());
  }
  return events;
}

/// Taps whenever the leaf sinks below [target].
void Function(LeafGlideSim) hoverAt(double target) => (sim) {
  if (sim.y > target && sim.vy >= 0) sim.tap();
};

/// A steady player: keeps the rider in the middle of the next gap.
void steer(LeafGlideSim sim) {
  final c = sim.config;
  BranchPair? next;
  for (final p in sim.pairs) {
    if (p.x + c.clusterHalfWidth > sim.distance - c.leafHalfWidth) {
      next = p;
      break;
    }
  }
  // The rider (Pip on the leaf) is centred 9 units above the leaf's line.
  final target = next == null ? c.playHeight / 2 : next.centre + 9;
  if (sim.y > target && sim.vy > -20) sim.tap();
}

Iterable<GlideEventType> types(List<GlideEvent> events) =>
    events.map((e) => e.type);

/// Every branch pair the leaf reaches in a whole run with no taps (it keeps
/// landing in the grass, with hearts to spare), in course order.
List<BranchPair> course(int seed, {double speedScale = 1}) {
  final sim = LeafGlideSim(seed: seed, config: const GlideConfig(hearts: 99))
    ..speedScale = speedScale
    ..tap();
  final pairs = <int, BranchPair>{};
  while (!sim.isOver) {
    for (final p in sim.pairs) {
      pairs[p.id] = p;
    }
    sim.step();
    sim.takeEvents();
  }
  return pairs.values.where((p) => p.x <= sim.distance).toList()
    ..sort((a, b) => a.x.compareTo(b.x));
}

void main() {
  group('Leaf Glide rules', () {
    test('waits for the first tap, bobbing, then runs', () {
      final sim = LeafGlideSim(seed: 3);
      final c = sim.config;
      final ys = <double>[];
      run(sim, 3, each: (s) => ys.add(s.y));
      expect(sim.phase, GlidePhase.ready);
      expect(sim.elapsed, 0);
      expect(sim.distance, 0);
      expect(sim.timeLeft, 60);
      expect(ys.reduce(math.max), closeTo(c.startY + c.bobHeight, 0.1));
      expect(ys.reduce(math.min), closeTo(c.startY - c.bobHeight, 0.1));
      expect(sim.pairs, isNotEmpty, reason: 'the course is laid out');

      sim.tap();
      final events = run(sim, 1);
      expect(sim.phase, GlidePhase.running);
      expect(sim.taps, 1);
      expect(types(events), containsAll([GlideEventType.start]));
      expect(sim.elapsed, closeTo(1, 1e-6));
      expect(sim.distance, closeTo(c.startSpeed, 1));
    });

    test('the same seed and taps give the same run', () {
      String replay(int seed) {
        final sim = LeafGlideSim(seed: seed)..tap();
        final log = StringBuffer();
        final events = run(sim, 70, each: steer);
        for (final p in sim.pairs) {
          log.write('${p.id}:${p.x}:${p.gapTop}:${p.dewY};');
        }
        log
          ..write(events.join(','))
          ..write('|${sim.score}|${sim.hearts}|${sim.y}|${sim.distance}');
        return log.toString();
      }

      expect(replay(7), replay(7));
      expect(replay(7), isNot(replay(8)));
      // Resetting replays the same course.
      final sim = LeafGlideSim(seed: 5);
      final before = [for (final p in sim.pairs) (p.x, p.centre, p.dewY)];
      run(sim..tap(), 20, each: steer);
      sim.reset();
      expect([for (final p in sim.pairs) (p.x, p.centre, p.dewY)], before);
      expect(sim.phase, GlidePhase.ready);
      expect(sim.score, 0);
    });

    test('a tap sets the lift; taps never stack past it', () {
      final sim = quiet();
      final c = sim.config;
      expect(sim.vy, -c.lift, reason: 'the starting tap');
      sim
        ..tap()
        ..tap()
        ..tap();
      expect(sim.vy, -c.lift);
      sim.step();
      expect(sim.vy, closeTo(-c.lift + c.gravity * c.step, 1e-9));

      // Tapping as fast as possible never rises faster than the lift.
      var fastest = 0.0;
      run(
        sim,
        2,
        each: (s) {
          s.tap();
          fastest = math.min(fastest, s.vy);
        },
      );
      expect(fastest, -c.lift);
      final events = run(sim, 0.5, each: (s) => s.tap());
      expect(
        types(events).where((t) => t == GlideEventType.gust),
        hasLength((0.5 / c.step).round()),
      );
    });

    test('gravity is gentle and the fall speed low', () {
      final sim = LeafGlideSim(config: quietConfig);
      final c = sim.config;
      sim.tap();
      run(sim, c.lift / c.gravity);
      expect(sim.vy, closeTo(0, c.gravity * c.step), reason: 'the top');
      final top = sim.y;
      sim.step();
      expect(sim.vy, closeTo(c.gravity * c.step, c.gravity * c.step));
      run(sim, 0.5);
      expect(sim.vy, c.maxFall, reason: 'terminal speed');
      final y = sim.y;
      sim.step();
      expect(sim.y - y, closeTo(c.maxFall * c.step, 1e-9));
      expect(sim.y, greaterThan(top));
      expect(c.maxFall, lessThan(c.lift));
    });

    test('the canopy is a soft ceiling', () {
      final sim = quiet();
      final c = sim.config;
      final events = run(sim, 4, each: (s) => s.tap());
      expect(sim.y, c.minY);
      expect(sim.hearts, c.hearts);
      expect(types(events), isNot(contains(GlideEventType.hit)));
      // It stays up there only while tapping.
      run(sim, 0.5);
      expect(sim.y, greaterThan(c.minY));
    });

    test('the leaf tilts with its vertical speed', () {
      final sim = quiet();
      expect(sim.tilt, lessThan(0), reason: 'nose up while rising');
      run(sim, 1.5);
      expect(sim.tilt, greaterThan(0), reason: 'nose down while falling');
    });

    test('floating through a gap scores 1, a dew drop 1 more', () {
      final sim = quiet();
      final c = sim.config;
      final pair = sim.placePair(
        x: sim.distance + 40,
        centre: sim.y - 9,
        gap: 110,
        dewY: sim.y - 9,
      );
      final events = run(sim, 2.5, each: hoverAt(c.startY));
      expect(pair.passed, isTrue);
      expect(pair.touched, isFalse);
      expect(pair.dewTaken, isTrue);
      expect(
        types(events),
        containsAllInOrder([GlideEventType.dew, GlideEventType.gap]),
      );
      expect(sim.gapsPassed, 1);
      expect(sim.dewCollected, 1);
      expect(sim.score, 2);
      expect(sim.streak, 1);
      expect(sim.hearts, c.hearts);

      // A gap without dew, and a dew drop the leaf floats past.
      sim.placePair(
        x: sim.distance + 60,
        centre: c.startY - 9,
        gap: 110,
        dewY: c.startY - 9 - 40,
      );
      run(sim, 2.5, each: hoverAt(c.startY));
      expect(sim.gapsPassed, 2);
      expect(sim.dewCollected, 1);
      expect(sim.score, 3);
    });

    test('a branch costs a heart; the leaf flutters back, blinking', () {
      final sim = quiet();
      final c = sim.config;
      // A pair right ahead with its gap far below the leaf.
      final pair = sim.placePair(x: sim.distance + 30, centre: 200, gap: 60);
      var events = run(
        sim,
        2,
        each: (s) {
          if (s.hits == 0) hoverAt(c.startY - 20)(s);
        },
      );
      final hits = events.where((e) => e.type == GlideEventType.hit).toList();
      expect(hits, hasLength(1), reason: 'collisions are off after a hit');
      expect(hits.single.ground, isFalse);
      expect(sim.hearts, c.hearts - 1);
      expect(pair.touched, isTrue);
      expect(pair.passed, isTrue);
      expect(sim.gapsPassed, 0, reason: 'a touched gap does not score');
      expect(sim.streak, 0);

      // Replay up to the hit to watch the grace period.
      final again = quiet();
      again.placePair(x: again.distance + 30, centre: 200, gap: 60);
      events = [];
      while (again.hits == 0) {
        hoverAt(c.startY - 20)(again);
        again.step();
        events.addAll(again.takeEvents());
      }
      expect(again.inGrace, isTrue);
      expect(again.graceLeft, closeTo(c.graceTime, c.step));
      expect(again.recovering, isTrue);
      final safe = again.safeY;
      expect((safe - c.playHeight / 2).abs(), lessThan(c.playHeight * 0.25));
      again.tap();
      expect(again.vy, 0, reason: 'taps wait while it flutters back');
      run(again, c.recoverTime);
      expect(again.recovering, isFalse);
      expect(again.y, closeTo(safe, 0.5));
      expect(again.inGrace, isTrue);
      run(again, c.graceTime - c.recoverTime + 0.1, each: hoverAt(safe));
      expect(again.inGrace, isFalse);
      expect(again.hits, 1);
    });

    test('the grass costs a heart; the leaf flutters back up', () {
      final sim = quiet();
      final c = sim.config;
      final events = run(sim, 6);
      final hits = events.where((e) => e.type == GlideEventType.hit).toList();
      expect(hits, isNotEmpty);
      expect(hits.first.ground, isTrue);
      // The first hit, then one more each time the leaf sinks back down
      // after the grace period.
      expect(sim.hearts, c.hearts - hits.length);
      final after = quiet();
      while (after.hits == 0) {
        after.step();
      }
      expect(after.y, lessThanOrEqualTo(c.floorY + 1));
      run(after, c.recoverTime);
      expect(after.y, closeTo(c.playHeight / 2, 1));
      // The grass is soft while collisions are off.
      final grace = LeafGlideSim(
        config: const GlideConfig(firstPair: 1e9, graceTime: 20),
      )..tap();
      run(grace, 8);
      expect(grace.hits, 1);
      expect(grace.y, grace.config.floorY);
    });

    test('the safe height lines up with the next gap close ahead', () {
      final sim = quiet();
      final c = sim.config;
      final hit = sim.placePair(x: sim.distance + 30, centre: 60, gap: 50);
      final next = sim.placePair(x: sim.distance + 120, centre: 175, gap: 80);
      while (sim.hits == 0) {
        sim.step();
      }
      expect(hit.touched, isTrue);
      expect(sim.safeY, sim.riderLineFor(next));
      expect(sim.safeY - c.pipLift - c.pipHeight, greaterThan(next.gapTop));
      expect(sim.safeY + c.leafHalfHeight, lessThan(next.gapBottom));
      run(sim, c.graceTime + 1.5, each: hoverAt(sim.safeY));
      expect(sim.hits, 1);
      expect(next.passed, isTrue);
      expect(sim.gapsPassed, 1);
    });

    test('running out of hearts ends the run', () {
      final sim = LeafGlideSim(
        config: const GlideConfig(firstPair: 1e9, hearts: 1),
      )..tap();
      final events = run(sim, 10);
      expect(sim.isOver, isTrue);
      expect(sim.endReason, GlideEndReason.hearts);
      expect(sim.hearts, 0);
      expect(types(events).last, GlideEventType.finish);
      expect(sim.durationSeconds, lessThan(10));
      sim.tap();
      expect(sim.taps, 1, reason: 'no taps once over');
    });

    test('60 seconds end the run on a pile of leaves', () {
      final sim = LeafGlideSim(seed: 4)..tap();
      final c = sim.config;
      var events = run(sim, c.duration - 0.01, each: steer);
      expect(sim.phase, GlidePhase.running);
      events = run(sim, 0.1, each: steer);
      expect(types(events), contains(GlideEventType.timeUp));
      expect(sim.phase, GlidePhase.finale);
      expect(sim.endReason, GlideEndReason.time);
      expect(sim.timeLeft, 0);
      final pile = sim.pileX;
      expect(pile, greaterThan(sim.distance));
      sim.tap();
      expect(sim.vy, 0, reason: 'no gusts after time is up');
      events = run(sim, c.finaleTime + 0.1);
      expect(sim.isOver, isTrue);
      expect(types(events), contains(GlideEventType.finish));
      expect(sim.distance, closeTo(pile, 1e-6));
      expect(sim.y, c.restY);
      expect(sim.durationSeconds, 60);
      expect(sim.speed, 0);
    });

    test('a steady player scores in a typical range', () {
      for (final seed in [1, 2, 3]) {
        final sim = LeafGlideSim(seed: seed)..tap();
        run(sim, 70, each: steer);
        expect(sim.isOver, isTrue);
        expect(sim.endReason, GlideEndReason.time);
        expect(sim.gapsPassed, inInclusiveRange(24, 32), reason: 'seed $seed');
        expect(sim.dewCollected, greaterThan(0));
        expect(sim.score, inInclusiveRange(25, 45), reason: 'seed $seed');
      }
    });
  });

  group('Leaf Glide course', () {
    test('speed rises by a quarter over the run', () {
      final sim = LeafGlideSim(seed: 2)..tap();
      final c = sim.config;
      sim.step();
      final early = sim.speed;
      expect(early, closeTo(c.startSpeed, 0.1));
      run(sim, c.duration - 0.2, each: steer);
      expect(sim.speed / early, closeTo(1.25, 0.01));
      // Slower with less motion; the same course.
      final slow = LeafGlideSim(seed: 2)
        ..speedScale = 0.85
        ..tap();
      slow.step();
      expect(slow.speed, closeTo(early * 0.85, 1e-9));
      expect(
        [for (final p in slow.pairs) p.centre],
        [for (final p in LeafGlideSim(seed: 2).pairs) p.centre],
      );
    });

    test('gaps shrink and pairs come closer together', () {
      final sim = LeafGlideSim();
      final c = sim.config;
      expect(sim.gapAt(0), closeTo(0.46 * c.playHeight, 1e-9));
      expect(sim.gapAt(1), closeTo(0.34 * c.playHeight, 1e-9));
      expect(sim.intervalAt(0), 2.4);
      expect(sim.intervalAt(1), closeTo(1.8, 1e-9));
      expect(sim.progressAt(0), 0);
      expect(sim.progressAt(1e6), 1);

      for (final seed in [1, 9]) {
        final pairs = course(seed);
        expect(pairs.length, inInclusiveRange(26, 32), reason: 'seed $seed');
        // Seconds between arrivals, at the speed there.
        double interval(int i) =>
            (pairs[i + 1].x - pairs[i].x) /
            sim.baseSpeedAt(sim.progressAt(pairs[i].x));
        expect(interval(0), closeTo(2.4, 0.1));
        expect(interval(pairs.length - 2), closeTo(1.8, 0.1));
        expect(pairs.first.gap, closeTo(0.46 * c.playHeight, 3));
        expect(pairs.last.gap, closeTo(0.34 * c.playHeight, 3));
        for (var i = 1; i < pairs.length; i++) {
          expect(pairs[i].gap, lessThanOrEqualTo(pairs[i - 1].gap));
          if (i < pairs.length - 1) {
            expect(interval(i), lessThanOrEqualTo(interval(i - 1) + 1e-9));
          }
        }
      }
    });

    test('gap centres wander by at most the max step', () {
      for (var seed = 1; seed <= 12; seed++) {
        final pairs = course(seed);
        const c = GlideConfig();
        final centres = [for (final p in pairs) p.centre];
        expect(centres.first, c.playHeight / 2, reason: 'starts level');
        var biggest = 0.0;
        for (var i = 1; i < pairs.length; i++) {
          final step = (centres[i] - centres[i - 1]).abs();
          biggest = math.max(biggest, step);
          expect(step, lessThanOrEqualTo(c.maxStep + 1e-9));
        }
        expect(biggest, greaterThan(c.maxStep * 0.3), reason: 'they wander');
        for (final p in pairs) {
          expect(p.gapTop, greaterThanOrEqualTo(c.edgeMargin - 1e-9));
          expect(p.gapBottom, lessThanOrEqualTo(c.playHeight - c.edgeMargin));
        }
      }
    });

    test('about half the gaps hold a dew drop, a little off-centre', () {
      var pairs = 0;
      var dew = 0;
      for (var seed = 1; seed <= 10; seed++) {
        for (final p in course(seed)) {
          pairs++;
          final y = p.dewY;
          if (y == null) continue;
          dew++;
          final off = (y - p.centre).abs();
          expect(off, closeTo(0.18 * p.gap, 1e-9));
          expect(y, greaterThan(p.gapTop + 10));
          expect(y, lessThan(p.gapBottom - 10));
        }
      }
      expect(dew / pairs, closeTo(0.5, 0.12));
    });
  });
}
