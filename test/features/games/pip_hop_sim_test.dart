import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_sim.dart';

/// Seconds in the air of a hop held for [hold] seconds (same physics).
double airTime(HopConfig c, double hold) {
  var y = 0.0;
  var vy = c.hopSpeed;
  var t = 0.0;
  var held = 0.0;
  var lifting = true;
  while (true) {
    var a = -c.gravity;
    if (lifting && held < hold && held < c.maxHold && vy > 0) {
      a += c.holdLift;
      held += c.step;
    } else {
      lifting = false;
    }
    vy += a * c.step;
    y += vy * c.step;
    t += c.step;
    if (vy <= 0 && y <= 0) return t;
  }
}

/// Starts the run with a tap and returns the highest point of that hop.
double peakOfFirstHop(PipHopSim sim, {required double holdSeconds}) {
  sim.press();
  var peak = 0.0;
  var held = 0.0;
  var left = false;
  while (!left || !sim.grounded) {
    sim.step();
    held += sim.config.step;
    if (held >= holdSeconds) sim.release();
    if (!sim.grounded) left = true;
    if (sim.pipY > peak) peak = sim.pipY;
    if (sim.isOver) break;
  }
  return peak;
}

/// A careful player: hops so it lands near the start of the next pad,
/// holding as long as needed. Returns the finished sim.
PipHopSim playCarefully(int seed) {
  final sim = PipHopSim(seed: seed);
  final c = sim.config;
  final holds = [for (var i = 0; i <= 42; i++) i / 120.0];
  final times = [for (final h in holds) airTime(c, h)];
  sim
    ..press()
    ..step()
    ..release();
  var holdSteps = 0;
  while (!sim.isOver) {
    if (holdSteps > 0) {
      holdSteps--;
      if (holdSteps == 0) sim.release();
    } else if (sim.grounded &&
        sim.standingOn != null &&
        sim.phase == HopPhase.running) {
      final pad = sim.standingOn!;
      final next = sim.pads.firstWhere((p) => p.left > pad.right);
      final v = sim.speed;
      final target = next.left + (next.width / 2).clamp(6, 14);
      if (sim.pipX + v * times.first >= target || sim.pipX >= pad.right + 3) {
        var best = 0;
        for (var i = 0; i < holds.length; i++) {
          if ((sim.pipX + v * times[i] - target).abs() <
              (sim.pipX + v * times[best] - target).abs()) {
            best = i;
          }
        }
        sim.press();
        holdSteps = best + 1;
      }
    }
    sim.step();
  }
  return sim;
}

void main() {
  group('Pip Hop rules', () {
    test('waits for the first tap, then starts with a hop', () {
      final sim = PipHopSim(seed: 3);
      for (var i = 0; i < 240; i++) {
        sim.step();
      }
      expect(sim.phase, HopPhase.ready);
      expect(sim.elapsed, 0);
      expect(sim.pipX, 0);
      expect(sim.timeLeft, 60);

      sim.press();
      sim.step();
      expect(sim.phase, HopPhase.running);
      expect(sim.grounded, isFalse);
      expect(sim.pipVy, greaterThan(0));
      final events = sim.takeEvents().map((e) => e.type).toList();
      expect(
        events,
        containsAllInOrder([HopEventType.start, HopEventType.hop]),
      );
    });

    test('a tap is a small hop under gravity', () {
      final sim = PipHopSim(seed: 1);
      final c = sim.config;
      final peak = peakOfFirstHop(sim, holdSeconds: 0);
      final expected = c.hopSpeed * c.hopSpeed / (2 * c.gravity);
      expect(peak, closeTo(expected, 1.5));
      // It came back down onto the first pad.
      expect(sim.grounded, isTrue);
      expect(sim.pipY, 0);
      expect(sim.takeEvents().map((e) => e.type), contains(HopEventType.land));
    });

    test('holding gives a clearly higher and longer hop', () {
      final tap = peakOfFirstHop(PipHopSim(seed: 1), holdSeconds: 0);
      final held = peakOfFirstHop(PipHopSim(seed: 1), holdSeconds: 0.5);
      final half = peakOfFirstHop(PipHopSim(seed: 1), holdSeconds: 0.15);
      expect(held, greaterThan(tap * 2));
      expect(half, greaterThan(tap));
      expect(half, lessThan(held));
      const c = HopConfig();
      expect(airTime(c, c.maxHold), greaterThan(airTime(c, 0) * 1.6));
      // Holding past the limit adds nothing.
      expect(airTime(c, 1), airTime(c, c.maxHold));
    });

    test('lands on pads and counts each new pad once', () {
      final sim = playCarefully(5);
      expect(sim.padsLanded, greaterThan(20));
      expect(sim.score, sim.motesCollected + sim.padsLanded);
    });

    test('falling in splashes, costs a heart and respawns on the last pad', () {
      final sim = PipHopSim(seed: 2)
        ..press()
        ..step()
        ..release();
      // Never hop again: Pip walks off a pad into the water.
      var checkpoint = sim.checkpoint;
      while (sim.hearts == 3) {
        checkpoint = sim.checkpoint;
        sim.step();
      }
      final events = sim.takeEvents().map((e) => e.type).toList();
      expect(
        events,
        containsAllInOrder([HopEventType.splash, HopEventType.respawn]),
      );
      expect(sim.hearts, 2);
      expect(sim.phase, HopPhase.respawning);
      expect(sim.grounded, isTrue);
      expect(sim.pipY, 0);
      expect(sim.checkpoint.id, checkpoint.id);
      expect(sim.pipX, greaterThanOrEqualTo(checkpoint.left));
      expect(sim.pipX, lessThanOrEqualTo(checkpoint.right));

      // The run resumes by itself after a short pause.
      final x = sim.pipX;
      for (var i = 0; i < 60; i++) {
        sim.step();
      }
      expect(sim.pipX, x, reason: 'still waiting');
      for (var i = 0; i < 60; i++) {
        sim.step();
      }
      expect(sim.phase, HopPhase.running);
      expect(sim.pipX, greaterThan(x));
    });

    test('three splashes end the run', () {
      final sim = PipHopSim(seed: 4)
        ..press()
        ..step()
        ..release();
      while (!sim.isOver) {
        sim.step();
      }
      expect(sim.endReason, HopEndReason.hearts);
      expect(sim.hearts, 0);
      expect(sim.elapsed, lessThan(60));
      expect(
        sim.takeEvents().where((e) => e.type == HopEventType.splash),
        hasLength(3),
      );
      // Nothing moves after the end.
      final x = sim.pipX;
      sim
        ..press()
        ..advance(1);
      expect(sim.pipX, x);
    });

    test('a run ends after 60 seconds', () {
      final sim = PipHopSim(seed: 6, config: const HopConfig(hearts: 1000))
        ..press()
        ..step()
        ..release();
      sim.advance(30);
      expect(sim.isOver, isFalse);
      for (var i = 0; i < 400; i++) {
        sim.advance(0.25);
      }
      expect(sim.isOver, isTrue);
      expect(sim.endReason, HopEndReason.time);
      expect(sim.elapsed, 60);
      expect(sim.timeLeft, 0);
      expect(sim.durationSeconds, 60);
    });

    test('a careful player can finish every run without splashing', () {
      for (var seed = 1; seed <= 6; seed++) {
        final sim = playCarefully(seed);
        expect(sim.endReason, HopEndReason.time, reason: 'seed $seed');
        expect(sim.hearts, 3, reason: 'seed $seed');
        expect(sim.motesCollected, greaterThan(0), reason: 'seed $seed');
      }
    });

    test('speed rises over the run', () {
      final sim = PipHopSim(seed: 1, config: const HopConfig(hearts: 1000));
      expect(sim.speed, sim.config.startSpeed);
      sim
        ..press()
        ..step()
        ..release()
        ..advance(20);
      final mid = sim.speed;
      expect(mid, greaterThan(sim.config.startSpeed));
      expect(mid, lessThan(sim.config.endSpeed));
    });

    test('collecting a mote counts it once', () {
      final sim = playCarefully(9);
      final collected = sim.motes.where((m) => m.collected).length;
      expect(sim.motesCollected, greaterThanOrEqualTo(collected));
    });
  });

  group('determinism', () {
    PipHopSim scripted(int seed) {
      final sim = PipHopSim(seed: seed, config: const HopConfig(hearts: 50));
      for (var i = 0; i < 120 * 40; i++) {
        if (i % 67 == 0) sim.press();
        if (i % 67 == 20 || i % 67 == 3) sim.release();
        sim.step();
      }
      return sim;
    }

    test('the same seed and inputs give the same run', () {
      final a = scripted(42);
      final b = scripted(42);
      expect(a.pipX, b.pipX);
      expect(a.pipY, b.pipY);
      expect(a.hearts, b.hearts);
      expect(a.score, b.score);
      expect(a.motesCollected, b.motesCollected);
      expect(
        [for (final p in a.pads) (p.left, p.width)],
        [for (final p in b.pads) (p.left, p.width)],
      );
    });

    test('frame timing does not change the run', () {
      final a = PipHopSim(seed: 7, config: const HopConfig(hearts: 50))
        ..press();
      final b = PipHopSim(seed: 7, config: const HopConfig(hearts: 50))
        ..press();
      for (var i = 0; i < 600; i++) {
        a.advance(1 / 60);
      }
      for (var i = 0; i < 1200; i++) {
        b.advance(1 / 120);
      }
      expect(a.steps, b.steps);
      expect(a.pipX, b.pipX);
      expect(a.pipY, b.pipY);
    });

    test('different seeds give different ponds', () {
      final a = PipHopSim(seed: 1);
      final b = PipHopSim(seed: 2);
      expect([
        for (final p in a.pads) p.left,
      ], isNot([for (final p in b.pads) p.left]));
    });

    test('reset replays the same pond', () {
      final sim = PipHopSim(seed: 11);
      final first = [for (final p in sim.pads) p.left];
      sim
        ..press()
        ..advance(5)
        ..reset();
      expect([for (final p in sim.pads) p.left], first);
      expect(sim.phase, HopPhase.ready);
      expect(sim.hearts, 3);
      expect(sim.score, 0);
    });
  });
}
