import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart' show PipExpression;
import 'package:leveling_solo/features/grove/pip/pip_walker.dart';

/// The pond's water in the grove art (feet must never be in it).
const _water = GridRect(10, 170, 70, 32);

/// Hotspot buttons roughly where a 360 px phone puts them (grid units).
const _pills = [
  GridRect(6, 10, 70, 24), // Lantern Echo
  GridRect(84, 40, 60, 24), // Leaf Glide
  GridRect(113, 71, 52, 24), // Breathe
  GridRect(16, 163, 55, 24), // Pip Hop
  GridRect(98, 159, 70, 24), // Weekly Boss
  GridRect(92, 185, 66, 24), // Firefly Catch
];

const _morning = GroveTalkFacts(hour: 9, playsLeft: 2, motes: 13);

/// Runs [walker] for [seconds] in 60 Hz frames, calling [each] every step.
void _run(
  PipWalker walker,
  double seconds, {
  void Function(PipWalker walker)? each,
}) {
  final frames = (seconds * 60).round();
  for (var i = 0; i < frames; i++) {
    walker.advance(1 / 60);
    each?.call(walker);
  }
}

/// A snapshot of what is visible.
String _state(PipWalker w) =>
    '${w.x.toStringAsFixed(3)},${w.y.toStringAsFixed(3)} ${w.mode.name} '
    '${w.expression.name} ${w.facing} ${w.bubble?.line} '
    '${w.particles.length}';

void main() {
  group('PipWalker', () {
    test('starts at home, happy and idle', () {
      final walker = PipWalker(seed: 1);
      expect(walker.feet, PipGround.home);
      expect(walker.mode, PipMode.idle);
      expect(walker.expression, PipExpression.happy);
      expect(walker.bubble, isNull);
      expect(walker.hits(const GridPoint(74, 130)), isTrue);
      expect(walker.hits(const GridPoint(140, 220)), isFalse);
      expect(walker.hits(const GridPoint(74, 158)), isFalse);
      expect(walker.hits(const GridPoint(74, 158), slop: 5), isTrue);
    });

    test('is deterministic for a seed', () {
      List<String> script(int seed) {
        final walker = PipWalker(seed: seed)..blocked = _pills;
        final states = <String>[];
        for (var round = 0; round < 6; round++) {
          _run(walker, 7, each: (w) => states.add(_state(w)));
          switch (round % 3) {
            case 0:
              walker.tapPip(_morning);
            case 1:
              walker.tapGround(const GridPoint(130, 220));
            case 2:
              walker.pet();
          }
        }
        return states;
      }

      expect(script(42), script(42));
      expect(script(42), isNot(script(43)));
    });

    test('wanders only on the meadow, out of the pond', () {
      for (var seed = 0; seed < 12; seed++) {
        final walker = PipWalker(seed: seed)..blocked = _pills;
        var walked = 0.0;
        var last = walker.feet;
        for (var minute = 0; minute < 8; minute++) {
          _run(
            walker,
            15,
            each: (w) {
              final p = w.feet;
              expect(p.x, inInclusiveRange(PipGround.minX, PipGround.maxX));
              expect(p.y, inInclusiveRange(PipGround.minY, PipGround.maxY));
              expect(_water.containsPoint(p), isFalse, reason: '$p');
              walked += p.distanceTo(last);
              last = p;
            },
          );
          // Company now and then keeps Pip from dozing off.
          walker.touch();
        }
        expect(walked, greaterThan(50), reason: 'seed $seed strolls');
      }
    });

    test('never stops under a hotspot button', () {
      for (var seed = 0; seed < 20; seed++) {
        final walker = PipWalker(seed: seed)..blocked = _pills;
        final targets = <GridPoint>{};
        final stops = <GridPoint>{};
        var wasWalking = false;
        for (var i = 0; i < 6; i++) {
          _run(
            walker,
            15,
            each: (w) {
              final target = w.target;
              if (target != null) targets.add(target);
              if (wasWalking && w.mode != PipMode.walk) stops.add(w.feet);
              wasWalking = w.mode == PipMode.walk;
            },
          );
          walker.touch();
        }
        // Taps anywhere, even right on a button, end somewhere clear.
        for (final tap in const [
          GridPoint(40, 175),
          GridPoint(120, 170),
          GridPoint(120, 195),
          GridPoint(30, 20),
          GridPoint(170, 230),
        ]) {
          expect(walker.tapGround(tap), isTrue);
          targets.add(walker.target!);
        }
        expect(targets, isNotEmpty);
        for (final p in {...targets, ...stops}) {
          final body = PipGround.body(p);
          for (final pill in _pills) {
            expect(pill.intersects(body), isFalse, reason: '$p under $pill');
          }
          expect(walker.isFree(p), isTrue, reason: '$p');
        }
      }
    });

    test('walks around the pond, not through it', () {
      final walker = PipWalker(seed: 3);
      expect(walker.tapGround(PipGround.spots[PipSpot.pond]!), isTrue);
      expect(walker.mode, PipMode.walk);
      // About 8 s around the east shore, then a rest there.
      _run(
        walker,
        9,
        each: (w) => expect(_water.containsPoint(w.feet), isFalse),
      );
      expect(walker.feet, PipGround.spots[PipSpot.pond]);
    });

    test('faces the way it walks, with a step bob', () {
      final walker = PipWalker(seed: 5);
      expect(walker.tapGround(const GridPoint(140, 200)), isTrue);
      final lifts = <double>{};
      _run(walker, 1, each: (w) => lifts.add(w.lift));
      expect(walker.facing, 1);
      expect(lifts.length, greaterThan(1), reason: 'bob');
      expect(walker.squash, (1.0, 1.0));
      expect(walker.tapGround(const GridPoint(30, 160)), isTrue);
      _run(walker, 1);
      expect(walker.facing, -1);
    });

    test('dozes after the timeout and wakes on a tap', () {
      final walker = PipWalker(seed: 9)..blocked = _pills;
      _run(walker, PipWalker.dozeAfter - 1);
      expect(walker.mode, isNot(PipMode.doze));
      var seconds = 0;
      while (walker.mode != PipMode.doze && seconds < 60) {
        _run(walker, 1);
        seconds++;
      }
      expect(walker.mode, PipMode.doze);
      expect(walker.expression, PipExpression.sleepy);
      final spot = walker.feet;
      _run(walker, 3);
      expect(walker.feet, spot, reason: 'asleep, it stays put');
      expect(
        walker.particles.where((p) => p.kind == PipParticleKind.z),
        isNotEmpty,
      );

      expect(walker.tapPip(_morning), PipTapResult.wake);
      expect(walker.expression, PipExpression.thinking);
      expect(walker.particles, isEmpty);
      expect(walker.bubble, isNull);
      _run(walker, PipWalker.wakeBeat + 0.1);
      expect(walker.expression, PipExpression.happy);
      expect(walker.bubble?.line.kind, GroveLineKind.wake);
      _run(walker, PipWalker.bubbleLife + 0.2);
      expect(walker.bubble, isNull);
      expect(walker.mode, PipMode.idle);
    });

    test('any tap wakes it, and the card wakes it quietly', () {
      final walker = PipWalker(seed: 2);
      while (walker.mode != PipMode.doze) {
        _run(walker, 1);
      }
      expect(walker.tapGround(const GridPoint(120, 220)), isFalse);
      expect(walker.expression, PipExpression.thinking);

      final other = PipWalker(seed: 2);
      while (other.mode != PipMode.doze) {
        _run(other, 1);
      }
      other.touch();
      expect(other.mode, PipMode.idle);
      expect(other.bubble, isNull);
    });

    test('a tap on Pip hops, changes the face and says a line', () {
      final walker = PipWalker(seed: 4);
      final before = walker.expression;
      expect(walker.tapPip(_morning), PipTapResult.talk);
      expect(walker.mode, PipMode.react);
      expect(walker.expression, isNot(before));
      expect(walker.bubble?.line.kind, GroveLineKind.greetMorning);
      _run(walker, 0.15);
      expect(walker.lift, greaterThan(0), reason: 'hop');
      final face = walker.expression;
      final first = walker.bubble!.serial;
      walker.tapPip(_morning);
      expect(walker.bubble!.serial, first + 1, reason: 'replaced');
      expect(walker.expression, isNot(face));
      _run(walker, PipWalker.bubbleLife + 0.1);
      expect(walker.bubble, isNull);
      expect(walker.mode, PipMode.idle);
      expect(walker.expression, PipExpression.happy);
    });

    test('a tap on an empty spot walks there, clamped to the meadow', () {
      final walker = PipWalker(seed: 6);
      // The sky: the nearest ground under it.
      expect(walker.tapGround(const GridPoint(120, 30)), isTrue);
      expect(walker.target, const GridPoint(120, PipGround.minY));
      // The pond: its nearest shore.
      expect(walker.tapGround(const GridPoint(45, 172)), isTrue);
      final shore = walker.target!;
      expect(PipGround.pond.containsPoint(shore), isFalse);
      expect(shore.distanceTo(const GridPoint(45, 172)), lessThan(8));
      // Off the edge.
      expect(walker.tapGround(const GridPoint(-20, 400)), isTrue);
      expect(walker.target, const GridPoint(PipGround.minX, PipGround.maxY));
      // The foot of the trunk.
      expect(walker.tapGround(const GridPoint(150, 152)), isTrue);
      final base = walker.target!;
      expect(PipGround.trunk.containsPoint(base), isFalse);
      expect(base.distanceTo(const GridPoint(150, 152)), lessThan(10));
      _run(walker, 6.5);
      expect(walker.feet, base);
    });

    test('with reduced motion it stays put but still talks', () {
      final walker = PipWalker(seed: 8, reduceMotion: true);
      _run(walker, 15);
      expect(walker.feet, PipGround.home, reason: 'no wandering');
      expect(walker.tapGround(const GridPoint(130, 220)), isFalse);
      expect(walker.target, isNull);
      walker.tapPip(_morning);
      expect(walker.bubble, isNotNull);
      _run(walker, 0.2);
      expect(walker.lift, 0, reason: 'no hop');
      walker.pet();
      expect(walker.particles, isEmpty, reason: 'no hearts');
      expect(walker.squash, (1.0, 1.0));
      expect(walker.tilt, 0);
      while (walker.mode != PipMode.doze) {
        _run(walker, 1);
      }
      _run(walker, 5);
      expect(walker.particles, isEmpty, reason: 'no Z');
      expect(walker.expression, PipExpression.sleepy);
    });

    test('only visible changes bump the revision with reduced motion', () {
      final walker = PipWalker(seed: 8, reduceMotion: true);
      final start = walker.revision;
      _run(walker, 5);
      expect(walker.revision, start);
      walker.tapPip(_morning);
      expect(walker.revision, greaterThan(start));
    });
  });

  group('petting', () {
    test('a stroke counts pets by travel and by turning back', () {
      final stroke = PetStroke();
      // Jitter is not a pet.
      for (var i = 0; i < 10; i++) {
        expect(stroke.move(i.isEven ? 3 : -3), isFalse);
      }
      stroke.reset();
      expect(stroke.move(15), isFalse);
      expect(stroke.move(15), isFalse);
      expect(stroke.move(15), isTrue, reason: '45 px of travel');
      stroke.reset();
      expect(stroke.move(12), isFalse);
      expect(stroke.move(-4), isFalse, reason: 'not far enough back yet');
      expect(stroke.move(-4), isTrue, reason: 'turned back');
      expect(stroke.move(8), isTrue, reason: 'and forth again');
    });

    test('pets make hearts; three in a row make Pip blush', () {
      final walker = PipWalker(seed: 11);
      expect(walker.pet(), isFalse);
      expect(walker.mode, PipMode.pet);
      expect(walker.expression, PipExpression.happy);
      expect(
        walker.particles.where((p) => p.kind == PipParticleKind.heart),
        hasLength(2),
      );
      _run(walker, 1);
      expect(walker.pet(), isFalse);
      _run(walker, 1);
      expect(walker.pet(), isTrue);
      expect(walker.expression, PipExpression.cheer);
      expect(walker.bubble?.line.kind, GroveLineKind.tickles);
      _run(walker, 0.05);
      expect(walker.tilt.abs(), greaterThan(0.05), reason: 'wiggle');
      _run(walker, 2);
      expect(walker.particles, isEmpty, reason: 'hearts float away');
    });

    test('pets far apart do not add up to a blush', () {
      final walker = PipWalker(seed: 12);
      for (var i = 0; i < 4; i++) {
        expect(walker.pet(), isFalse);
        _run(walker, 3);
      }
    });
  });

  group('GroveTalk', () {
    test('greets first, by the time of day', () {
      expect(
        GroveTalk().next(const GroveTalkFacts(hour: 7)).kind,
        GroveLineKind.greetMorning,
      );
      expect(
        GroveTalk().next(const GroveTalkFacts(hour: 14)).kind,
        GroveLineKind.greetAfternoon,
      );
      expect(
        GroveTalk().next(const GroveTalkFacts(hour: 23)).kind,
        GroveLineKind.greetEvening,
      );
      expect(GroveTalk.greetingFor(4), GroveLineKind.greetEvening);
    });

    test('never says the same line twice in a row', () {
      for (var seed = 0; seed < 20; seed++) {
        final talk = GroveTalk(seed: seed);
        final rng = math.Random(seed);
        GroveLine? last;
        for (var i = 0; i < 200; i++) {
          final facts = GroveTalkFacts(
            hour: rng.nextInt(24),
            night: rng.nextBool(),
            playsLeft: rng.nextInt(3),
            motes: rng.nextInt(3) * 7,
            name: rng.nextBool() ? 'Sam' : null,
          );
          final line = talk.next(facts);
          expect(line, isNot(last), reason: 'seed $seed, line $i');
          last = line;
        }
      }
      // Even with nothing to say about plays and motes.
      final quiet = GroveTalk(seed: 1);
      GroveLine? last;
      for (var i = 0; i < 50; i++) {
        final line = quiet.next(const GroveTalkFacts(hour: 10));
        expect(line, isNot(last));
        last = line;
      }
    });

    test('rotates through a nudge, idle thoughts and the motes', () {
      final talk = GroveTalk(seed: 5);
      const facts = GroveTalkFacts(hour: 20, playsLeft: 2, motes: 13);
      final kinds = [for (var i = 0; i < 10; i++) talk.next(facts).kind];
      expect(kinds.first, GroveLineKind.greetEvening);
      expect(kinds, contains(GroveLineKind.nudge));
      expect(kinds, contains(GroveLineKind.motes));
      expect(
        kinds.where(
          (k) => const {
            GroveLineKind.idleFireflies,
            GroveLineKind.idleHere,
            GroveLineKind.idlePond,
            GroveLineKind.idleTree,
          }.contains(k),
        ),
        hasLength(greaterThanOrEqualTo(3)),
      );
      expect(kinds, isNot(contains(GroveLineKind.idlePollen)));
    });

    test('suggests a different game each time, only with plays left', () {
      final talk = GroveTalk(seed: 2);
      const facts = GroveTalkFacts(hour: 9, playsLeft: 2);
      final games = <GroveGame>[];
      for (var i = 0; i < 25; i++) {
        final line = talk.next(facts);
        if (line.kind == GroveLineKind.nudge) {
          expect(line.count, 2);
          games.add(line.game!);
        }
      }
      expect(games.toSet(), hasLength(GroveGame.values.length));
      for (var i = 0; i + 1 < games.length; i++) {
        expect(games[i], isNot(games[i + 1]));
      }

      final none = GroveTalk(seed: 2);
      for (var i = 0; i < 25; i++) {
        expect(
          none.next(const GroveTalkFacts(hour: 9)).kind,
          isNot(GroveLineKind.nudge),
        );
      }
    });

    test('greets by name every other time when there is one', () {
      final talk = GroveTalk(seed: 3);
      const facts = GroveTalkFacts(hour: 9, name: 'Sam');
      final greetings = [for (var i = 0; i < 20; i++) talk.next(facts)]
          .where((l) => l.kind.name.startsWith('greet'))
          .toList();
      expect(greetings.first.kind, GroveLineKind.greetMorning);
      expect(greetings[1].kind, GroveLineKind.greetName);
      expect(greetings[1].name, 'Sam');
    });

    test('talks about motes, or their absence', () {
      final talk = GroveTalk();
      final some = [
        for (var i = 0; i < 5; i++)
          talk.next(const GroveTalkFacts(hour: 9, motes: 30)),
      ].firstWhere((l) => l.kind == GroveLineKind.motes);
      expect(some.count, 30);
      final none = GroveTalk();
      expect([
        for (var i = 0; i < 5; i++)
          none.next(const GroveTalkFacts(hour: 9)).kind,
      ], contains(GroveLineKind.motesNone));
    });
  });
}
