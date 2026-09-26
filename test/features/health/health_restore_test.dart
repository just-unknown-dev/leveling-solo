import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';

import '../../support/harness.dart';

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());

  group('undo', () {
    test('restoring a deleted food entry gives its XP back', () async {
      await h.health.addFood(name: 'Oats', calories: 150, protein: 5);
      expect(h.totalXp, 5);
      final entry = h.health.todayFood.value.single;

      await h.health.deleteFood(entry);
      expect(h.totalXp, 0);
      expect(h.health.todayFood.value, isEmpty);

      await h.health.restoreFood(entry);
      expect(h.totalXp, 5);
      expect(h.health.todayFood.value.single.uid, entry.uid);
      expect(h.health.caloriesToday, 150);

      // A second undo has nothing left to restore.
      await h.health.restoreFood(entry);
      expect(h.totalXp, 5);
      expect(h.health.todayFood.value, hasLength(1));
    });

    test('restoring re-derives the day the entry was logged on', () async {
      await h.health.addFood(name: 'Eggs', calories: 156, protein: 12);
      final entry = h.health.todayFood.value.single;
      h.advanceDays(1);

      await h.health.deleteFood(entry);
      expect(h.totalXp, 0);

      await h.health.restoreFood(entry);
      expect(h.totalXp, 5, reason: 'yesterday earns again');
      expect(h.health.todayFood.value, isEmpty, reason: 'still yesterday');
    });

    test('restoring a deleted session gives XP and progress back', () async {
      await h.health.logActivity(
        type: ActivityType.walking,
        durationMinutes: 20,
      );
      expect(h.totalXp, 10);
      expect(h.health.activityProgressDays.value, 1);
      final log = h.health.todayActivities.value.single;

      await h.health.deleteActivity(log);
      expect(h.totalXp, 0);
      expect(h.health.activityProgressDays.value, 0);
      expect(h.health.recentActivities.value, isEmpty);

      await h.health.restoreActivity(log);
      expect(h.totalXp, 10);
      expect(h.health.activityProgressDays.value, 1);
      expect(h.health.recentActivities.value.single.uid, log.uid);
    });
  });

  group('recent foods', () {
    setUp(() async => h = await Harness.create(now: DateTime(2026, 9, 1, 9)));

    Future<void> add(String name, {int calories = 100}) async {
      await h.health.addFood(name: name, calories: calories, protein: 1);
      h.advanceMinutes(1);
    }

    test('are distinct names from the last 14 days, newest first', () async {
      await add('Too old'); // 1 Sep: outside the window.
      h.advanceDays(1);
      await add('Edge'); // 2 Sep: the 14th day back, inside.
      h.advanceDays(13); // 15 Sep.
      await add('banana', calories: 90);
      await add('Oats');
      await add('Banana', calories: 105);
      await add('Chicken');
      await h.health.deleteFood(
        h.health.todayFood.value.firstWhere((f) => f.name == 'Chicken'),
      );

      final recent = await h.health.recentFoods();
      expect(recent.map((f) => f.name), ['Banana', 'Oats', 'Edge']);
      expect(recent.first.calories, 105, reason: 'the latest one wins');

      final limited = await h.health.recentFoods(limit: 2);
      expect(limited.map((f) => f.name), ['Banana', 'Oats']);
    });
  });
}
