import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/state/meal_reminder_scheduler.dart';

import '../../support/harness.dart';

PlateItem quick(String name, [double kcal = 150]) => PlateItem.quick(
  name: name,
  nutrients: Nutrients(kcal: kcal),
);

void main() {
  late Harness h;
  late MealReminderScheduler reminders;
  // Monday 28 September 2026.
  final monday = LocalDate(2026, 9, 28);
  final tuesday = monday.addDays(1);
  final wednesday = monday.addDays(2);
  final thursday = monday.addDays(3);

  int id(LocalDate date, MealType meal) =>
      MealReminderScheduler.idFor(date, meal);

  /// Scheduled meal reminders (other reminders use other ids).
  Map<int, String> scheduled() => {
    for (final MapEntry(:key, :value) in h.notifications.scheduled.entries)
      if (key >= MealReminderScheduler.firstId &&
          key <= MealReminderScheduler.lastId)
        key: value,
  };

  Future<void> planMeals(LocalDate date, List<MealType> meals) async {
    for (final meal in meals) {
      await h.mealPlan.setMeal(
        date,
        meal,
        meal == MealType.lunch
            ? [quick('Rajma'), quick('Jeera rice'), quick('Cucumber')]
            : [quick('${meal.title} plate')],
        MealPlanScope.everyWeek,
      );
    }
  }

  setUp(() async {
    h = await Harness.create(now: DateTime(2026, 9, 28, 7));
    reminders = h.mealReminders;
    const all = [
      MealType.breakfast,
      MealType.lunch,
      MealType.snack,
      MealType.dinner,
    ];
    await planMeals(monday, all);
    await planMeals(tuesday, all);
    await planMeals(thursday, [MealType.lunch]);
    await h.settle();
  });

  test('off until turned on', () async {
    expect(reminders.isSupported, isTrue);
    expect(reminders.enabled.value, isFalse);
    expect(reminders.times.value, {
      MealType.breakfast: 510,
      MealType.lunch: 780,
      MealType.dinner: 1200,
      MealType.snack: null,
    });
    expect(scheduled(), isEmpty);
  });

  test('on: planned meals of today and the next two days', () async {
    await reminders.setEnabled(true);
    expect(await h.kv.readBool(StorageKeys.mealRemindersOn), isTrue);
    expect(scheduled(), {
      id(monday, MealType.breakfast): 'meal 2026-09-28 8:30',
      id(monday, MealType.lunch): 'meal 2026-09-28 13:00',
      id(monday, MealType.dinner): 'meal 2026-09-28 20:00',
      id(tuesday, MealType.breakfast): 'meal 2026-09-29 8:30',
      id(tuesday, MealType.lunch): 'meal 2026-09-29 13:00',
      id(tuesday, MealType.dinner): 'meal 2026-09-29 20:00',
      // Nothing on Wednesday; Thursday is beyond the horizon; no snack
      // reminder by default.
    });
    expect(h.notifications.mealTexts[id(monday, MealType.lunch)], (
      title: 'Lunch time',
      body: 'Planned: Rajma, Jeera rice, Cucumber',
    ));
    expect(
      h.notifications.mealTexts[id(tuesday, MealType.dinner)]?.title,
      'Dinner time',
    );

    // Ids are in the reserved range and distinct across the horizon.
    final ids = {
      for (var d = 0; d < MealReminderScheduler.horizonDays; d++)
        for (final meal in MealType.values) id(monday.addDays(d), meal),
    };
    expect(ids, hasLength(12));
    expect(
      ids.every(
        (i) =>
            i >= MealReminderScheduler.firstId &&
            i <= MealReminderScheduler.lastId,
      ),
      isTrue,
    );
    expect(MealReminderScheduler.firstId, 2100000000);
    expect(MealReminderScheduler.lastId, 2100000015);

    await reminders.setEnabled(false);
    expect(scheduled(), isEmpty);
  });

  test('past times and meals already logged are skipped', () async {
    h.clock.value = DateTime(2026, 9, 28, 13, 30);
    await reminders.setEnabled(true);
    expect(scheduled().keys, {
      id(monday, MealType.dinner),
      id(tuesday, MealType.breakfast),
      id(tuesday, MealType.lunch),
      id(tuesday, MealType.dinner),
    });

    // A snack does not cover dinner.
    await h.health.logPlate([quick('Chai')], mealType: MealType.snack);
    await h.settle();
    expect(scheduled(), contains(id(monday, MealType.dinner)));

    // Any dinner logged (as planned or not) cancels today's reminder.
    await h.health.logPlate([quick('Pizza', 800)], mealType: MealType.dinner);
    await h.settle();
    expect(scheduled().keys, {
      id(tuesday, MealType.breakfast),
      id(tuesday, MealType.lunch),
      id(tuesday, MealType.dinner),
    });
  });

  test('plan changes reschedule', () async {
    await reminders.setEnabled(true);
    await h.mealPlan.setMeal(wednesday, MealType.lunch, [
      quick('Khichdi'),
    ], MealPlanScope.thisDay);
    await h.mealPlan.clearMeal(tuesday, MealType.dinner, MealPlanScope.thisDay);
    await h.settle();
    expect(scheduled()[id(wednesday, MealType.lunch)], 'meal 2026-09-30 13:00');
    expect(
      h.notifications.mealTexts[id(wednesday, MealType.lunch)]?.body,
      'Planned: Khichdi',
    );
    expect(scheduled(), isNot(contains(id(tuesday, MealType.dinner))));
  });

  test('times are per meal and editable', () async {
    await reminders.setEnabled(true);
    await reminders.setTime(MealType.snack, 16 * 60 + 15);
    await reminders.setTime(MealType.lunch, null);
    expect(scheduled()[id(monday, MealType.snack)], 'meal 2026-09-28 16:15');
    expect(
      h.notifications.mealTexts[id(monday, MealType.snack)]?.title,
      'Snack time',
    );
    expect(scheduled(), isNot(contains(id(monday, MealType.lunch))));
    expect(reminders.times.value[MealType.lunch], isNull);
    expect(await h.kv.readInt(StorageKeys.mealReminderTime('lunch')), -1);
    expect(await h.kv.readInt(StorageKeys.mealReminderTime('snack')), 975);
    expect(
      StorageKeys.syncedSettings,
      isNot(contains(StorageKeys.mealReminderTime('snack'))),
      reason: 'per device',
    );

    // Read back on the next start.
    reminders.times.value = MealReminderScheduler.defaultTimes;
    await reminders.load();
    expect(reminders.times.value[MealType.snack], 975);
    expect(reminders.times.value[MealType.lunch], isNull);
    expect(reminders.times.value[MealType.dinner], 1200);

    expect(
      () => reminders.setTime(MealType.dinner, 24 * 60),
      throwsArgumentError,
    );
    expect(() => reminders.setTime(MealType.dinner, -5), throwsArgumentError);
  });

  test('a new day moves the horizon', () async {
    await reminders.setEnabled(true);
    h.clock.value = DateTime(2026, 9, 29, 7);
    await h.lifecycle.checkDay();
    await h.settle();
    expect(scheduled().keys, {
      id(tuesday, MealType.breakfast),
      id(tuesday, MealType.lunch),
      id(tuesday, MealType.dinner),
      id(thursday, MealType.lunch),
    });
  });

  test('a language change reschedules', () async {
    final language = ValueNotifier<String>('en');
    final other = MealReminderScheduler(
      plan: h.mealPlan,
      health: h.health,
      notifications: h.notifications,
      kv: h.kv,
      clock: h.clock,
      language: language,
      debounce: Duration.zero,
    );
    addTearDown(other.dispose);
    await other.load();
    await other.setEnabled(true);
    expect(scheduled(), hasLength(6));
    h.notifications.scheduled.clear();
    language.value = 'de';
    await h.settle();
    expect(scheduled(), hasLength(6));
  });

  test(
    "after a wipe, nothing of the previous account's plan is scheduled",
    () async {
      await reminders.setEnabled(true);
      expect(scheduled(), isNotEmpty);
      // Signing out: notifications cancelled and data wiped, but the app has
      // not reloaded yet when a queued rebuild runs.
      await h.notifications.cancelAll();
      await h.scope.wipe();
      await reminders.reschedule();
      await h.health.logPlate([quick('Chai')], mealType: MealType.snack);
      await h.settle();
      expect(scheduled(), isEmpty);

      await h.reloadAll();
      await h.settle();
      expect(reminders.enabled.value, isFalse);
      expect(scheduled(), isEmpty);
    },
  );
}
