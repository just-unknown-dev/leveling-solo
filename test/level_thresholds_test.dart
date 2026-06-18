import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/core/leveling/level_thresholds.dart';

void main() {
  group('LevelThresholds', () {
    test('starts at level 1 with zero XP', () {
      final p = LevelThresholds.resolve(0);
      expect(p.level, 1);
      expect(p.xpIntoLevel, 0);
      expect(p.xpForNextLevel, 100);
    });

    test('advances to level 2 at 100 XP', () {
      final p = LevelThresholds.resolve(100);
      expect(p.level, 2);
      expect(p.xpIntoLevel, 0);
    });

    test('tracks progress within a level', () {
      final p = LevelThresholds.resolve(150);
      expect(p.level, 2);
      expect(p.xpIntoLevel, 50);
      expect(p.xpForNextLevel, 200);
      expect(p.fraction, closeTo(0.25, 0.001));
    });

    test('clamps negative XP', () {
      final p = LevelThresholds.resolve(-50);
      expect(p.level, 1);
      expect(p.totalXp, 0);
    });

    test('cumulative XP is monotonic', () {
      var previous = -1;
      for (var level = 1; level <= 10; level++) {
        final value = LevelThresholds.cumulativeXpForLevel(level);
        expect(value, greaterThan(previous));
        previous = value;
      }
    });
  });
}
