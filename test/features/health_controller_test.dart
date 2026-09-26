import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';

import '../support/harness.dart';

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());

  Future<void> logSession(int minutes) => h.health.logActivity(
    type: ActivityType.walking,
    durationMinutes: minutes,
  );

  test('short sessions are logged but earn nothing', () async {
    await logSession(5);
    expect(h.health.todayActivities.value, hasLength(1));
    expect(h.totalXp, 0);

    await logSession(20);
    expect(h.totalXp, 10);
  });

  test('food XP is capped per day and revoked on delete', () async {
    for (var i = 0; i < 8; i++) {
      await h.health.addFood(name: 'Snack $i', calories: 100, protein: 5);
    }
    expect(h.totalXp, 6 * 5);

    await h.health.deleteFood(h.health.todayFood.value.first);
    expect(h.totalXp, 6 * 5, reason: 'the 7th entry now earns instead');
    expect(h.health.caloriesToday, 700);
  });

  test('activity level comes from qualifying days and pays once', () async {
    for (var day = 0; day < 7; day++) {
      await logSession(15);
      if (day < 6) h.advanceDays(1);
    }
    expect(h.health.activityProgressDays.value, 7);
    expect(h.health.canLevelUpActivity, isTrue);

    await h.health.levelUpActivity();
    await h.health.levelUpActivity();
    expect(h.health.activityLevel.value, 2);
    expect(h.health.activityProgressDays.value, 1, reason: 'today counts');
    expect(h.totalXp, 7 * 10 + 100);
  });
}
