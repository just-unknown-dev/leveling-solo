import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/games/breathe/breathe_sim.dart';

void main() {
  group('box breathing', () {
    test('counts down the lead-in, then breathes in first', () {
      final sim = BreatheSim();
      expect(sim.phase, BreathPhase.ready);
      expect(sim.cycle, 0);
      expect(sim.count, 3);
      sim.advance(1.25);
      expect(sim.count, 2);
      sim.advance(1.5);
      expect(sim.count, 1);
      sim.advance(0.25);
      expect(sim.phase, BreathPhase.inhale);
      expect(sim.cycle, 1);
      expect(sim.count, 1);
      expect(
        sim.takeEvents().single.toString(),
        'BreatheEvent(phase, inhale, 1)',
      );
    });

    test('each step lasts four seconds, in order', () {
      final sim = BreatheSim(leadIn: 0);
      final seen = <BreathPhase>[];
      for (var i = 0; i < 16 * 10 + 1; i++) {
        sim.advance(0.1);
        if (seen.isEmpty || seen.last != sim.phase) seen.add(sim.phase);
        if (i == 14) expect(sim.count, 2);
      }
      expect(seen, [
        BreathPhase.inhale,
        BreathPhase.holdIn,
        BreathPhase.exhale,
        BreathPhase.holdOut,
        BreathPhase.inhale,
      ]);
    });

    test('phase timings and counts', () {
      final sim = BreatheSim(leadIn: 0)..advance(0.01);
      expect(sim.phase, BreathPhase.inhale);
      expect(sim.phaseDuration, 4);
      sim.advance(2.5);
      expect(sim.count, 3);
      expect(sim.phaseProgress, closeTo(2.51 / 4, 1e-9));
      expect(sim.fullness, greaterThan(0.5));
      sim.advance(1.5);
      expect(sim.phase, BreathPhase.holdIn);
      expect(sim.fullness, 1);
      sim.advance(4);
      expect(sim.phase, BreathPhase.exhale);
      sim.advance(2);
      expect(sim.fullness, closeTo(0.5, 0.01));
      sim.advance(2);
      expect(sim.phase, BreathPhase.holdOut);
      expect(sim.fullness, 0);
      expect(sim.cycleProgress, closeTo(12.01 / 16, 1e-9));
    });

    test('six breaths, then done', () {
      final sim = BreatheSim();
      final events = <BreatheEvent>[];
      while (!sim.isDone) {
        sim.advance(1 / 60);
        events.addAll(sim.takeEvents());
      }
      expect(sim.totalDuration, 3 + 6 * 16);
      expect(sim.cycle, 6);
      expect(sim.completedCycles, 6);
      expect(sim.phase, BreathPhase.done);
      expect(sim.durationSeconds, 96);
      final phases = events.where((e) => e.type == BreatheEventType.phase);
      expect(phases, hasLength(24));
      expect(
        phases.where((e) => e.phase == BreathPhase.inhale).map((e) => e.cycle),
        [1, 2, 3, 4, 5, 6],
      );
      expect(events.last.type, BreatheEventType.finish);
      // Nothing more happens.
      sim.advance(10);
      expect(sim.takeEvents(), isEmpty);
      expect(sim.durationSeconds, 96);
    });

    test('holding is guidance only: nothing fails and the pattern goes on', () {
      final idle = BreatheSim();
      final wrong = BreatheSim();
      final right = BreatheSim();
      for (var i = 0; i < 100 * 20; i++) {
        // Wrong: holding while breathing out, letting go while breathing in.
        if (wrong.holdExpected) {
          wrong.release();
        } else {
          wrong.press();
        }
        if (right.holdExpected) {
          right.press();
        } else {
          right.release();
        }
        for (final sim in [idle, wrong, right]) {
          sim.advance(0.05);
        }
        expect(wrong.phase, idle.phase);
        expect(right.phase, idle.phase);
      }
      for (final sim in [idle, wrong, right]) {
        expect(sim.isDone, isTrue);
        expect(sim.completedCycles, 6);
      }
      expect(right.syncedSeconds, greaterThan(90));
      expect(wrong.syncedSeconds, lessThan(1));
    });

    test('a long frame emits every phase it skipped', () {
      final sim = BreatheSim(leadIn: 0)..advance(19);
      final phases = sim.takeEvents().map((e) => e.phase).toList();
      expect(phases, [
        BreathPhase.inhale,
        BreathPhase.holdIn,
        BreathPhase.exhale,
        BreathPhase.holdOut,
        BreathPhase.inhale,
      ]);
      expect(sim.cycle, 2);
    });
  });
}
