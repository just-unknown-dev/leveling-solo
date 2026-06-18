import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/habits/data/habit.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';

void main() {
  Habit base() => Habit(name: 'Test', category: HabitCategory.fitness);

  group('Habit level-up rules', () {
    test('new habit cannot level up', () {
      expect(base().canLevelUp, isFalse);
    });

    test('level 1 unlocks after 7 qualifying days', () {
      final h = base().copyWith(level: 1, levelProgressDays: 7);
      expect(h.canLevelUp, isTrue);
    });

    test('max level cannot advance further', () {
      final h = base().copyWith(level: 4, levelProgressDays: 100);
      expect(h.canLevelUp, isFalse);
    });

    test('level info maps to the framework', () {
      final h = base().copyWith(level: 3);
      expect(h.levelInfo.title, HabitFramework.forLevel(3).title);
    });
  });

  group('Habit serialization', () {
    test('toMap omits id and round-trips via fromRow', () {
      final h = base().copyWith(
        id: 5,
        level: 2,
        currentStreak: 3,
        reminderHour: 8,
        reminderMinute: 30,
      );
      final map = h.toMap();
      expect(map.containsKey('id'), isFalse);

      final restored = Habit.fromRow({'id': 5, ...map});
      expect(restored.id, 5);
      expect(restored.level, 2);
      expect(restored.currentStreak, 3);
      expect(restored.hasReminder, isTrue);
    });
  });

  group('Completion state', () {
    test('isCompletedToday reflects last completion date', () {
      final today = todayKey();
      final h = base().copyWith(lastCompletedDate: today);
      expect(h.isCompletedToday, isTrue);
    });
  });
}
