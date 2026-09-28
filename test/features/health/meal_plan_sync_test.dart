import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/account/local_data_scope.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/state/meal_reminder_scheduler.dart';

import '../../support/harness.dart';
import '../../support/memory_remote.dart';

const uid = 'user-1';

const dal = FoodDef(
  id: 'test_dal',
  name: 'Dal',
  per100: Nutrients(kcal: 116, protein: 7, carbs: 16, fat: 3, fiber: 4),
  units: [FoodUnit(FoodUnitKind.katori, 150), FoodUnit.gram],
  defaultUnit: FoodUnitKind.katori,
  defaultQty: 1,
);

const poha = FoodDef(
  id: 'test_poha',
  name: 'Poha',
  per100: Nutrients(kcal: 180, protein: 3, carbs: 30, fat: 5),
  units: [FoodUnit(FoodUnitKind.plate, 150), FoodUnit.gram],
  defaultUnit: FoodUnitKind.plate,
  defaultQty: 1,
);

List<PlateItem> plate(FoodDef food) => [PlateItem.of(food)];

void main() {
  // The grocery list reads the food library from the asset bundle.
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemorySyncRemote server;
  late Harness phone;
  late Harness tablet;
  // Monday 28 September 2026, 7:00.
  final monday = LocalDate(2026, 9, 28);
  final now = DateTime(2026, 9, 28, 7);

  setUp(() async {
    server = MemorySyncRemote();
    phone = await Harness.create(remote: server, signedInAs: uid, now: now);
    tablet = await Harness.create(remote: server, signedInAs: uid, now: now);
  });

  Future<void> sync() => settleAll([phone, tablet]);

  List<String> names(Harness device, LocalDate date, MealType meal) => [
    ...?device.mealPlan
        .dayPlan(date)
        .meals[meal]
        ?.items
        .map((item) => item.name),
  ];

  test('LocalDataScope wipes the meal plan tables', () {
    expect(
      LocalDataScope.syncedTables,
      containsAll(['meal_plan_slots', 'meal_plan_templates', 'grocery_items']),
    );
    expect(
      StorageKeys.deviceAccountState,
      containsAll([
        StorageKeys.mealRemindersOn,
        for (final meal in MealType.values)
          StorageKeys.mealReminderTime(meal.name),
      ]),
    );
  });

  test('plan, templates, grocery lines and the diet reach the other '
      'device', () async {
    final plan = phone.mealPlan;
    await plan.setMeal(
      monday,
      MealType.lunch,
      plate(dal),
      MealPlanScope.everyWeek,
    );
    await plan.setMeal(
      monday.addDays(1),
      MealType.breakfast,
      plate(poha),
      MealPlanScope.thisDay,
    );
    await plan.clearMeal(
      monday.addDays(7),
      MealType.lunch,
      MealPlanScope.thisDay,
    );
    final template = await plan.saveWeekAsTemplate(
      'Usual week',
      IsoWeek.of(monday),
    );
    final week = IsoWeek.of(monday);
    await plan.addGroceryItem(week, 'Dish soap', amount: '1');
    final dishes = (await plan.groceryFor(week)).cook;
    expect(dishes.map((l) => l.name), unorderedEquals(['Dal', 'Poha']));
    final dalLine = dishes.firstWhere((l) => l.name == 'Dal');
    await plan.setGroceryChecked(week, dalLine, true);
    await plan.setDiet(FoodDiet.veg);
    await sync();

    final other = tablet.mealPlan;
    expect(names(tablet, monday, MealType.lunch), ['Dal']);
    expect(names(tablet, monday.addDays(14), MealType.lunch), ['Dal']);
    expect(names(tablet, monday.addDays(1), MealType.breakfast), ['Poha']);
    expect(other.dayPlan(monday.addDays(1)).changed, {MealType.breakfast});
    expect(other.dayPlan(monday.addDays(7)).isEmpty, isTrue);
    expect(other.dayPlan(monday.addDays(7)).changed, {MealType.lunch});
    expect(other.templates.value.single.uid, template.uid);
    expect(other.templates.value.single.mealCount, 2);
    final list = await other.groceryFor(week);
    expect(
      {for (final l in list.cook) l.name: l.checked},
      {'Dal': true, 'Poha': false},
    );
    expect(list.mine.single.name, 'Dish soap');
    expect(list.mine.single.note, '1');
    expect(other.diet.value, FoodDiet.veg);
    expect(
      server.document(uid, 'meal_plan_slots', 'plan:w1:lunch')?['key'],
      'w1',
    );
    expect(tablet.totalXp, 0, reason: 'nothing here earns XP');

    // Templates apply on the other device.
    await other.clearDay(monday, MealPlanScope.everyWeek);
    await sync();
    expect(phone.mealPlan.dayPlan(monday.addDays(14)).isEmpty, isTrue);
    await other.applyTemplate(template.uid);
    await sync();
    expect(names(phone, monday.addDays(14), MealType.lunch), ['Dal']);

    // Clearing the diet reaches the other device too.
    tablet.advanceMinutes(1);
    await other.setDiet(null);
    await sync();
    expect(phone.mealPlan.diet.value, isNull);
  });

  test('edits of the same meal converge on the latest', () async {
    await phone.mealPlan.setMeal(
      monday,
      MealType.dinner,
      plate(dal),
      MealPlanScope.everyWeek,
    );
    tablet.advanceMinutes(1);
    await tablet.mealPlan.setMeal(
      monday,
      MealType.dinner,
      plate(poha),
      MealPlanScope.everyWeek,
    );
    await sync();
    expect(names(phone, monday, MealType.dinner), ['Poha']);
    expect(names(tablet, monday, MealType.dinner), ['Poha']);

    // Ticks of the same line converge too.
    final week = IsoWeek.of(monday);
    final dish = (await phone.mealPlan.groceryFor(week)).cook.single;
    phone.advanceMinutes(2);
    await phone.mealPlan.setGroceryChecked(week, dish, true);
    tablet.advanceMinutes(3);
    await tablet.mealPlan.setGroceryChecked(week, dish, false);
    await sync();
    expect(
      (await phone.mealPlan.groceryFor(week)).cook.single.checked,
      isFalse,
    );
    expect(server.countIn(uid, 'grocery_items'), 1);
  });

  test('a cleared weekly meal can be planned again', () async {
    await phone.mealPlan.setMeal(
      monday,
      MealType.lunch,
      plate(dal),
      MealPlanScope.everyWeek,
    );
    await sync();
    tablet.advanceMinutes(1);
    await tablet.mealPlan.clearMeal(
      monday,
      MealType.lunch,
      MealPlanScope.everyWeek,
    );
    await sync();
    expect(phone.mealPlan.dayPlan(monday).isEmpty, isTrue);
    expect(
      server.document(uid, 'meal_plan_slots', 'plan:w1:lunch')?['deleted_at'],
      isNotNull,
    );

    phone.advanceMinutes(2);
    await phone.mealPlan.setMeal(
      monday,
      MealType.lunch,
      plate(poha),
      MealPlanScope.everyWeek,
    );
    await sync();
    expect(names(tablet, monday, MealType.lunch), ['Poha']);
    expect(
      server.document(uid, 'meal_plan_slots', 'plan:w1:lunch')?['deleted_at'],
      isNull,
    );
    expect(server.countIn(uid, 'meal_plan_slots'), 1);
  });

  test("signing out wipes the plan, the diet and this device's reminders; "
      'signing in restores the synced data', () async {
    final plan = phone.mealPlan;
    await plan.setMeal(
      monday,
      MealType.lunch,
      plate(dal),
      MealPlanScope.everyWeek,
    );
    await plan.saveWeekAsTemplate('Usual week', IsoWeek.of(monday));
    await plan.addGroceryItem(IsoWeek.of(monday), 'Atta');
    await plan.setDiet(FoodDiet.egg);
    await phone.mealReminders.setEnabled(true);
    await phone.mealReminders.setTime(MealType.snack, 17 * 60);
    await phone.settle();
    expect(phone.notifications.scheduled, isNotEmpty);
    await sync();

    // What AccountService.signOut does.
    await phone.sync.suspend();
    await phone.notifications.cancelAll();
    await phone.scope.wipe();
    phone.cloudUid.value = null;
    phone.sync.resume();
    await phone.reloadAll();
    await phone.settle();

    expect(plan.hasPlan, isFalse);
    expect(plan.dayPlan(monday).isEmpty, isTrue);
    expect(plan.templates.value, isEmpty);
    expect((await plan.groceryFor(IsoWeek.of(monday))).isEmpty, isTrue);
    expect(plan.diet.value, isNull);
    expect(await phone.kv.readString(StorageKeys.healthDiet), isNull);
    expect(phone.mealReminders.enabled.value, isFalse);
    expect(phone.mealReminders.times.value, MealReminderScheduler.defaultTimes);
    for (final key in StorageKeys.deviceAccountState) {
      expect(await phone.kv.readString(key), isNull, reason: key);
    }
    expect(phone.notifications.scheduled, isEmpty);

    phone.cloudUid.value = uid;
    await sync();
    expect(names(phone, monday, MealType.lunch), ['Dal']);
    expect(plan.templates.value.single.name, 'Usual week');
    expect(
      (await plan.groceryFor(IsoWeek.of(monday))).mine.single.name,
      'Atta',
    );
    expect(plan.diet.value, FoodDiet.egg);
    // Reminders are per device: they stay off until turned on again.
    expect(phone.mealReminders.enabled.value, isFalse);
    expect(phone.notifications.scheduled, isEmpty);
  });
}
