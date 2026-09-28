import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/health/data/grocery_item.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/grocery.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/food_catalog_store.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';

import '../../support/harness.dart';

// Test foods; `rajma` and `banana` are library ids too, so plates rebuilt
// after the library loads use the library's values.
const rajma = FoodDef(
  id: 'rajma',
  name: 'Rajma',
  per100: Nutrients(kcal: 140, protein: 7, carbs: 20, fat: 3, fiber: 6),
  units: [FoodUnit(FoodUnitKind.katori, 150), FoodUnit.gram],
);

const banana = FoodDef(
  id: 'banana',
  name: 'Banana',
  per100: Nutrients(kcal: 89, protein: 1.1, carbs: 23, fat: 0.3, fiber: 2.6),
  units: [FoodUnit(FoodUnitKind.medium, 120), FoodUnit.gram],
  defaultUnit: FoodUnitKind.medium,
  defaultQty: 1,
);

/// Not in the library.
const khichdi = FoodDef(
  id: 'test_khichdi',
  name: 'Khichdi',
  per100: Nutrients(kcal: 120, protein: 4, carbs: 20, fat: 2),
  units: [FoodUnit(FoodUnitKind.bowl, 250), FoodUnit.gram],
  defaultUnit: FoodUnitKind.bowl,
  defaultQty: 1,
);

List<PlateItem> plate(FoodDef food, [double qty = 1]) => [
  PlateItem.of(food, unit: food.units.first, qty: qty),
];

PlateItem quickItem(String name, double kcal) => PlateItem.quick(
  name: name,
  nutrients: Nutrients(kcal: kcal),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Harness h;
  late MealPlanController plan;
  // Monday 28 September 2026, 9:00.
  final monday = LocalDate(2026, 9, 28);
  final tuesday = monday.addDays(1);
  final wednesday = monday.addDays(2);
  final nextMonday = monday.addDays(7);

  setUp(() async {
    h = await Harness.create(now: DateTime(2026, 9, 28, 9));
    plan = h.mealPlan;
  });

  List<String> names(LocalDate date, MealType meal) => [
    ...?plan.dayPlan(date).meals[meal]?.items.map((item) => item.name),
  ];

  PlanSource? source(LocalDate date, MealType meal) =>
      plan.dayPlan(date).meals[meal]?.source;

  group('scope', () {
    test('every week plans the weekday; this day only the date', () async {
      final revision = plan.revision.value;
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await plan.setMeal(
        wednesday,
        MealType.dinner,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      expect(plan.revision.value, greaterThan(revision));

      expect(names(monday, MealType.lunch), ['Rajma']);
      expect(source(monday, MealType.lunch), PlanSource.weekly);
      expect(names(nextMonday, MealType.lunch), ['Rajma']);
      expect(plan.dayPlan(tuesday).isEmpty, isTrue);

      expect(names(wednesday, MealType.dinner), ['Khichdi']);
      expect(source(wednesday, MealType.dinner), PlanSource.day);
      expect(plan.dayPlan(wednesday).changed, {MealType.dinner});
      expect(plan.dayPlan(wednesday.addDays(7)).isEmpty, isTrue);

      final week = plan.weekPlan(IsoWeek.of(monday));
      expect(week.map((d) => d.date), [
        for (var i = 0; i < 7; i++) monday.addDays(i),
      ]);
      expect(week.map((d) => d.meals.length), [1, 0, 1, 0, 0, 0, 0]);
      expect(plan.hasPlan, isTrue);
      expect(h.totalXp, 0, reason: 'planning never earns XP');
    });

    test(
      "an every-week edit drops the viewed date's one-day change only",
      () async {
        await plan.setMeal(
          monday,
          MealType.lunch,
          plate(khichdi),
          MealPlanScope.thisDay,
        );
        await plan.setMeal(
          nextMonday,
          MealType.lunch,
          plate(banana),
          MealPlanScope.thisDay,
        );
        await plan.setMeal(
          monday,
          MealType.lunch,
          plate(rajma),
          MealPlanScope.everyWeek,
        );
        expect(names(monday, MealType.lunch), ['Rajma']);
        expect(source(monday, MealType.lunch), PlanSource.weekly);
        expect(plan.dayPlan(monday).changed, isEmpty);
        // Other dates keep their own changes.
        expect(names(nextMonday, MealType.lunch), ['Banana']);
        expect(names(monday.addDays(14), MealType.lunch), ['Rajma']);
      },
    );

    test('days before today are read-only', () async {
      final yesterday = monday.addDays(-1);
      await expectLater(
        plan.setMeal(
          yesterday,
          MealType.lunch,
          plate(rajma),
          MealPlanScope.thisDay,
        ),
        throwsStateError,
      );
      await expectLater(
        plan.setMeal(
          yesterday,
          MealType.lunch,
          plate(rajma),
          MealPlanScope.everyWeek,
        ),
        throwsStateError,
      );
      await expectLater(
        plan.clearMeal(yesterday, MealType.lunch, MealPlanScope.thisDay),
        throwsStateError,
      );
      await expectLater(
        plan.clearDay(yesterday, MealPlanScope.everyWeek),
        throwsStateError,
      );
      await expectLater(plan.resetDay(yesterday), throwsStateError);
      await expectLater(
        plan.copyDay(monday, [tuesday, yesterday], MealPlanScope.thisDay),
        throwsStateError,
      );
      expect(plan.hasPlan, isFalse, reason: 'nothing was written');
      // Reading and copying from a past day is fine.
      expect(plan.dayPlan(yesterday).isEmpty, isTrue);
      await plan.copyDay(yesterday, [tuesday], MealPlanScope.thisDay);
    });

    test('an empty plate clears the meal', () async {
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await plan.setMeal(
        monday,
        MealType.lunch,
        const [],
        MealPlanScope.everyWeek,
      );
      expect(plan.dayPlan(monday).isEmpty, isTrue);
      expect(plan.hasPlan, isFalse);
    });

    test('values out of bounds throw and change nothing', () async {
      final many = [
        for (var i = 0; i < 150; i++) quickItem('A long item name $i', 10),
      ];
      await expectLater(
        plan.setMeal(monday, MealType.lunch, many, MealPlanScope.everyWeek),
        throwsArgumentError,
      );
      expect(plan.hasPlan, isFalse);
    });
  });

  group('clearing and undo', () {
    setUp(() async {
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await plan.setMeal(
        monday,
        MealType.breakfast,
        plate(banana),
        MealPlanScope.everyWeek,
      );
    });

    test('clearing one day, then undo', () async {
      final undo = await plan.clearMeal(
        monday,
        MealType.lunch,
        MealPlanScope.thisDay,
      );
      expect(plan.dayPlan(monday).meals.keys, [MealType.breakfast]);
      expect(plan.dayPlan(monday).changed, {MealType.lunch});
      expect(names(nextMonday, MealType.lunch), ['Rajma']);

      await undo();
      expect(names(monday, MealType.lunch), ['Rajma']);
      expect(source(monday, MealType.lunch), PlanSource.weekly);
      expect(plan.dayPlan(monday).changed, isEmpty);
    });

    test('clearing the weekly meal, then undo', () async {
      // A change on the viewed day goes too; other days keep theirs.
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      await plan.setMeal(
        nextMonday,
        MealType.lunch,
        plate(banana),
        MealPlanScope.thisDay,
      );
      final undo = await plan.clearMeal(
        monday,
        MealType.lunch,
        MealPlanScope.everyWeek,
      );
      expect(plan.dayPlan(monday).meals.keys, [MealType.breakfast]);
      expect(plan.dayPlan(monday).changed, isEmpty);
      expect(names(nextMonday, MealType.lunch), ['Banana']);
      expect(plan.dayPlan(monday.addDays(14)).meals.keys, [MealType.breakfast]);

      await undo();
      expect(names(monday, MealType.lunch), ['Khichdi']);
      expect(source(monday, MealType.lunch), PlanSource.day);
      expect(names(monday.addDays(14), MealType.lunch), ['Rajma']);
    });

    test('undo of an overwritten one-day change puts back its items', () async {
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      final undo = await plan.clearMeal(
        monday,
        MealType.lunch,
        MealPlanScope.thisDay,
      );
      expect(plan.dayPlan(monday).meals.containsKey(MealType.lunch), isFalse);
      await undo();
      expect(names(monday, MealType.lunch), ['Khichdi']);
      expect(source(monday, MealType.lunch), PlanSource.day);
    });

    test('clearing a whole day, then undo', () async {
      final undoDay = await plan.clearDay(monday, MealPlanScope.thisDay);
      expect(plan.dayPlan(monday).isEmpty, isTrue);
      expect(plan.dayPlan(monday).changed, {
        MealType.breakfast,
        MealType.lunch,
      });
      expect(plan.dayPlan(nextMonday).meals, hasLength(2));
      await undoDay();
      expect(plan.dayPlan(monday).meals, hasLength(2));
      expect(plan.dayPlan(monday).changed, isEmpty);

      final undoWeekly = await plan.clearDay(monday, MealPlanScope.everyWeek);
      expect(plan.dayPlan(monday).isEmpty, isTrue);
      expect(plan.dayPlan(nextMonday).isEmpty, isTrue);
      expect(plan.hasPlan, isFalse);
      await undoWeekly();
      expect(plan.dayPlan(nextMonday).meals, hasLength(2));
    });

    test('clearing what is not planned does nothing', () async {
      final revision = plan.revision.value;
      final undo = await plan.clearMeal(
        tuesday,
        MealType.dinner,
        MealPlanScope.thisDay,
      );
      expect(plan.revision.value, revision);
      expect(plan.dayPlan(tuesday).changed, isEmpty);
      await undo();
    });

    test('resetting a day drops its one-day changes', () async {
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      await plan.clearMeal(monday, MealType.breakfast, MealPlanScope.thisDay);
      await plan.setMeal(
        monday,
        MealType.dinner,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      expect(plan.dayPlan(monday).changed, {
        MealType.breakfast,
        MealType.lunch,
        MealType.dinner,
      });

      await plan.resetDay(monday, meal: MealType.lunch);
      expect(names(monday, MealType.lunch), ['Rajma']);
      expect(plan.dayPlan(monday).changed, {
        MealType.breakfast,
        MealType.dinner,
      });

      await plan.resetDay(monday);
      expect(plan.dayPlan(monday).changed, isEmpty);
      expect(
        plan.dayPlan(monday).meals.keys,
        unorderedEquals([MealType.breakfast, MealType.lunch]),
      );
    });
  });

  group('copying', () {
    setUp(() async {
      // Monday: banana breakfast (weekly) and khichdi lunch (this Monday).
      await plan.setMeal(
        monday,
        MealType.breakfast,
        plate(banana),
        MealPlanScope.everyWeek,
      );
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      // Wednesday: rajma dinner every week, a snack this Wednesday.
      await plan.setMeal(
        wednesday,
        MealType.dinner,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await plan.setMeal(wednesday, MealType.snack, [
        quickItem('Chai', 90),
      ], MealPlanScope.thisDay);
    });

    test('a day onto another day replaces its plan', () async {
      await plan.copyDay(monday, [wednesday], MealPlanScope.thisDay);
      final day = plan.dayPlan(wednesday);
      expect(day.ordered.map((m) => m.mealType), [
        MealType.breakfast,
        MealType.lunch,
      ]);
      expect(names(wednesday, MealType.lunch), ['Khichdi']);
      expect(day.meals.values.map((m) => m.source).toSet(), {PlanSource.day});
      expect(day.changed, {
        MealType.breakfast,
        MealType.lunch,
        MealType.snack,
        MealType.dinner,
      });
      // Next Wednesday follows the weekly plan.
      expect(plan.dayPlan(wednesday.addDays(7)).meals.keys, [MealType.dinner]);
    });

    test('a day onto weekdays of the weekly plan', () async {
      final thursday = monday.addDays(3);
      await plan.setMeal(
        thursday,
        MealType.dinner,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await plan.copyDay(monday, [thursday], MealPlanScope.everyWeek);
      for (final date in [thursday, thursday.addDays(7)]) {
        expect(
          plan.dayPlan(date).meals.keys,
          unorderedEquals([MealType.breakfast, MealType.lunch]),
        );
        expect(names(date, MealType.lunch), ['Khichdi']);
        expect(source(date, MealType.lunch), PlanSource.weekly);
      }
    });

    test('one meal onto several days', () async {
      await plan.copyDay(
        monday,
        [tuesday, wednesday],
        MealPlanScope.thisDay,
        only: MealType.lunch,
      );
      expect(names(tuesday, MealType.lunch), ['Khichdi']);
      expect(plan.dayPlan(tuesday).meals.keys, [MealType.lunch]);
      expect(names(wednesday, MealType.lunch), ['Khichdi']);
      // Wednesday keeps its other meals.
      expect(names(wednesday, MealType.dinner), ['Rajma']);
      expect(names(wednesday, MealType.snack), ['Chai']);

      // Copying a meal the day lacks changes nothing.
      await plan.copyDay(
        tuesday,
        [wednesday],
        MealPlanScope.thisDay,
        only: MealType.snack,
      );
      expect(names(wednesday, MealType.snack), ['Chai']);
    });
  });

  group('templates', () {
    Future<void> planWeek() async {
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      await plan.setMeal(
        tuesday,
        MealType.dinner,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await plan.clearMeal(tuesday, MealType.dinner, MealPlanScope.thisDay);
      await plan.setMeal(
        wednesday,
        MealType.breakfast,
        plate(banana),
        MealPlanScope.everyWeek,
      );
    }

    test('saving a week keeps its effective plan', () async {
      await planWeek();
      final saved = await plan.saveWeekAsTemplate(
        '  Exam week ',
        IsoWeek.of(monday),
      );
      expect(saved.name, 'Exam week');
      expect(saved.mealCount, 2, reason: 'Tuesday dinner was cleared');
      expect(plan.templates.value.single.uid, saved.uid);

      // Applying it to the next week's weekly plan: Monday's one-day
      // change became the weekly Monday lunch.
      await plan.resetDay(monday);
      await plan.applyTemplate(saved.uid);
      expect(names(nextMonday, MealType.lunch), ['Khichdi']);
      expect(plan.dayPlan(tuesday.addDays(7)).isEmpty, isTrue);
      expect(names(wednesday.addDays(7), MealType.breakfast), ['Banana']);
      expect(h.totalXp, 0);
    });

    test('applying replaces the weekly plan and resets changed days', () async {
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(banana),
        MealPlanScope.everyWeek,
      );
      final template = await plan.saveWeekAsTemplate(
        'Light',
        IsoWeek.of(monday),
      );
      // A different plan meanwhile, with one-day changes.
      await plan.setMeal(
        tuesday,
        MealType.dinner,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await plan.setMeal(
        wednesday,
        MealType.snack,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      // A change on a day that is past by the time the template is applied.
      await plan.setMeal(
        monday,
        MealType.snack,
        plate(khichdi),
        MealPlanScope.thisDay,
      );
      h.advanceDays(1);

      await plan.applyTemplate(template.uid, resetChangedDays: false);
      expect(plan.dayPlan(tuesday.addDays(7)).isEmpty, isTrue);
      expect(names(nextMonday, MealType.lunch), ['Banana']);
      expect(names(wednesday, MealType.snack), ['Khichdi']);

      await plan.applyTemplate(template.uid);
      expect(plan.dayPlan(wednesday).isEmpty, isTrue);
      // Past days keep their changes.
      expect(names(monday, MealType.snack), ['Khichdi']);
    });

    test('names are checked and at most 30 are kept', () async {
      final week = IsoWeek.of(monday);
      for (final bad in ['', '   ', 'x' * 81]) {
        await expectLater(
          plan.saveWeekAsTemplate(bad, week),
          throwsArgumentError,
        );
      }
      for (var i = 0; i < MealPlanLimits.maxTemplates; i++) {
        h.advanceMinutes(1);
        await plan.saveWeekAsTemplate('Week $i', week);
      }
      expect(plan.templates.value, hasLength(30));
      expect(
        plan.templates.value.first.name,
        'Week 29',
        reason: 'newest first',
      );
      await expectLater(
        plan.saveWeekAsTemplate('One more', week),
        throwsArgumentError,
      );

      final first = plan.templates.value.last;
      await plan.deleteTemplate(first.uid);
      expect(plan.templates.value, hasLength(29));
      await plan.saveWeekAsTemplate('Replacement', week);
      await expectLater(plan.restoreTemplate(first.uid), throwsArgumentError);
    });

    test('rename, delete and restore', () async {
      final template = await plan.saveWeekAsTemplate(
        'Week A',
        IsoWeek.of(monday),
      );
      await plan.renameTemplate(template.uid, 'Festive week');
      expect(plan.templates.value.single.name, 'Festive week');
      await expectLater(
        plan.renameTemplate(template.uid, ''),
        throwsArgumentError,
      );
      await plan.deleteTemplate(template.uid);
      expect(plan.templates.value, isEmpty);
      await expectLater(plan.applyTemplate(template.uid), throwsStateError);
      await plan.restoreTemplate(template.uid);
      expect(plan.templates.value.single.name, 'Festive week');
    });
  });

  group('logging', () {
    test('a planned meal logs as one meal of its type, earning only the '
        "meal's XP", () async {
      final library = await h.foods.ensureLoaded();
      final realRajma = library.byId('rajma')!;
      final jeeraRice = library.byId('jeera_rice')!;
      await plan.setMeal(monday, MealType.lunch, [
        PlateItem.of(realRajma, unit: realRajma.unit(FoodUnitKind.katori)),
        PlateItem.of(jeeraRice, unit: jeeraRice.unit(FoodUnitKind.katori)),
        quickItem('Salad', 40),
      ], MealPlanScope.everyWeek);
      await plan.copyDay(monday, [tuesday], MealPlanScope.thisDay);
      await plan.saveWeekAsTemplate('Rajma week', IsoWeek.of(monday));
      expect(h.totalXp, 0);

      final mealId = await plan.logPlanned(MealType.lunch);
      final entries = h.health.todayFood.value;
      expect(entries.map((e) => e.name), ['Rajma', 'Jeera rice', 'Salad']);
      expect(entries.map((e) => e.mealId).toSet(), {mealId});
      expect(entries.map((e) => e.mealType).toSet(), {MealType.lunch});
      expect(entries.map((e) => e.foodId), ['rajma', 'jeera_rice', null]);
      expect(entries.first.unit, 'katori');
      expect(entries.first.qty, 1);
      expect(h.health.mealsToday, 1);
      expect(h.totalXp, 5, reason: 'one food log');
      final foodLogs = [
        for (final e in h.xp.allEntries)
          if (e.id.startsWith('food:')) e.id,
      ];
      expect(foodLogs, ['food:$mealId']);

      // Undo is deleting the meal.
      await h.health.deleteMeal(mealId);
      expect(h.totalXp, 0);
    });

    test('only what is planned for today can be logged', () async {
      await plan.setMeal(
        tuesday,
        MealType.dinner,
        plate(rajma),
        MealPlanScope.thisDay,
      );
      await expectLater(plan.logPlanned(MealType.dinner), throwsStateError);
      await expectLater(plan.logPlanned(MealType.lunch), throwsStateError);
      expect(h.health.todayFood.value, isEmpty);
    });

    test('plates wait for the library and keep food ids', () async {
      final chilla = await h.health.saveCustomFood(
        name: 'Moong chilla',
        per100: const Nutrients(kcal: 180, protein: 11),
        units: const [FoodUnit(FoodUnitKind.piece, 70)],
        defaultUnit: FoodUnitKind.piece,
        defaultQty: 2,
      );
      await plan.setMeal(monday, MealType.breakfast, [
        ...plate(banana, 2),
        PlateItem.of(chilla),
        PlateItem.of(khichdi),
        quickItem('Chai', 90),
      ], MealPlanScope.thisDay);
      expect(h.foods.isLoaded, isFalse);

      final plates = await plan.platesFor(
        plan.todayPlan.value.meals[MealType.breakfast]!,
      );
      expect(h.foods.isLoaded, isTrue);
      final library = h.foods.catalog.value.byId('banana')!;
      expect(plates[0].food, same(library), reason: 'current library values');
      expect(plates[0].unit.kind, FoodUnitKind.medium);
      expect(plates[0].qty, 2);
      expect(plates[1].food!.id, chilla.id);
      expect(plates[1].qty, 2);
      // A food the library no longer has logs with its planned values.
      expect(plates[2].isQuick, isTrue);
      expect(plates[2].name, 'Khichdi');
      expect(plates[2].nutrients.kcal, closeTo(300, 0.1));
      expect(plates[3].isQuick, isTrue);
    });

    test('if the library cannot load, plates keep the planned food', () async {
      final onError = FlutterError.onError;
      FlutterError.onError = (_) {};
      addTearDown(() => FlutterError.onError = onError);
      final broken = MealPlanController(
        repository: h.mealPlanRepo,
        health: h.health,
        foods: FoodCatalogStore(load: () async => throw StateError('no file')),
        kv: h.kv,
        clock: h.clock,
        uuid: h.uuid,
        ownerUid: h.ownerUid,
      );
      await broken.setMeal(
        monday,
        MealType.snack,
        plate(banana, 2),
        MealPlanScope.thisDay,
      );
      final plates = await broken.platesFor(
        broken.dayPlan(monday).meals[MealType.snack]!,
      );
      expect(plates.single.food!.id, 'banana');
      expect(plates.single.unit.kind, FoodUnitKind.medium);
      expect(plates.single.qty, 2);
      expect(plates.single.grams, 240);
      expect(plates.single.nutrients.kcal, closeTo(213.6, 0.1));
    });
  });

  group("today's progress", () {
    setUp(() async {
      for (final meal in [
        MealType.breakfast,
        MealType.lunch,
        MealType.dinner,
      ]) {
        await plan.setMeal(
          monday,
          meal,
          plate(khichdi),
          MealPlanScope.everyWeek,
        );
      }
    });

    test('counts planned types that have an entry of that type', () async {
      var progress = plan.todayProgress.value;
      expect(progress.planned, {
        MealType.breakfast,
        MealType.lunch,
        MealType.dinner,
      });
      expect(progress.logged, isEmpty);
      expect(progress.next, MealType.breakfast);
      expect(progress.done, isFalse);

      // An unplanned type does not count.
      await h.health.logPlate([
        quickItem('Chai', 90),
      ], mealType: MealType.snack);
      expect(plan.todayProgress.value.logged, isEmpty);

      // A meal changed from the plan still counts for its type.
      await h.health.logPlate([
        quickItem('Upma', 250),
        quickItem('Paratha', 300),
      ], mealType: MealType.breakfast);
      // One item of that meal moved to dinner: entries count, not the
      // meal's (first item's) type.
      final paratha = h.health.todayFood.value.firstWhere(
        (e) => e.name == 'Paratha',
      );
      await h.health.updateEntry(paratha, mealType: MealType.dinner);
      expect(h.health.todayMeals.value.map((m) => m.mealType), [
        MealType.snack,
        MealType.breakfast,
      ]);
      progress = plan.todayProgress.value;
      expect(progress.logged, {MealType.breakfast, MealType.dinner});
      expect(progress.next, MealType.lunch);

      await plan.logPlanned(MealType.lunch);
      expect(plan.todayProgress.value.done, isTrue);
      expect(plan.todayProgress.value.next, isNull);
    });

    test('rolls over to the next weekday at midnight', () async {
      await plan.setMeal(
        tuesday,
        MealType.lunch,
        plate(rajma),
        MealPlanScope.everyWeek,
      );
      await h.health.logPlate([
        quickItem('Poha', 250),
      ], mealType: MealType.breakfast);
      expect(plan.todayPlan.value.date, monday);
      expect(plan.todayProgress.value.logged, {MealType.breakfast});

      final notified = <DayPlan>[];
      void listener() => notified.add(plan.todayPlan.value);
      plan.todayPlan.addListener(listener);
      addTearDown(() => plan.todayPlan.removeListener(listener));

      h.clock.value = DateTime(2026, 9, 29, 0, 0, 1);
      await h.lifecycle.checkDay();
      expect(notified, isNotEmpty);
      expect(plan.todayPlan.value.date, tuesday);
      expect(plan.todayPlan.value.meals.keys, [MealType.lunch]);
      final progress = plan.todayProgress.value;
      expect(progress.planned, {MealType.lunch});
      expect(progress.logged, isEmpty);
      expect(progress.next, MealType.lunch);
    });

    test('a day without a plan has no progress', () async {
      await plan.clearDay(monday, MealPlanScope.thisDay);
      expect(plan.todayProgress.value, PlanProgress.none);
      expect(plan.todayProgress.value.hasPlan, isFalse);
    });
  });

  test('hasPlan ignores changes on past days', () async {
    expect(plan.hasPlan, isFalse);
    await plan.setMeal(
      monday,
      MealType.lunch,
      plate(rajma),
      MealPlanScope.thisDay,
    );
    expect(plan.hasPlan, isTrue);
    h.advanceDays(1);
    expect(plan.hasPlan, isFalse);
  });

  test('the diet preference is a synced setting', () async {
    expect(plan.diet.value, isNull);
    await plan.setDiet(FoodDiet.egg);
    expect(plan.diet.value, FoodDiet.egg);
    expect(await h.kv.readString(StorageKeys.healthDiet), 'egg');
    expect(StorageKeys.syncedSettings, contains(StorageKeys.healthDiet));
    plan.diet.value = null;
    await plan.load();
    expect(plan.diet.value, FoodDiet.egg);

    await plan.setDiet(null);
    expect(plan.diet.value, isNull);
    await plan.load();
    expect(plan.diet.value, isNull);
  });

  group('grocery', () {
    test('the shopping week is this week, or next week at the weekend', () {
      expect(plan.shoppingWeek, IsoWeek.of(monday));
      h.clock.value = DateTime(2026, 10, 2, 20); // Friday
      expect(plan.shoppingWeek.key, '2026-W40');
      h.clock.value = DateTime(2026, 10, 3, 9); // Saturday
      expect(plan.shoppingWeek.key, '2026-W41');
      h.clock.value = DateTime(2026, 10, 4, 9); // Sunday
      expect(plan.shoppingWeek.key, '2026-W41');
      // Across the year: New Year's Eve 2026 is in 2026-W53.
      h.clock.value = DateTime(2026, 12, 31, 9);
      expect(plan.shoppingWeek.key, '2026-W53');
      h.clock.value = DateTime(2027, 1, 2, 9); // Saturday
      expect(plan.shoppingWeek.key, '2027-W01');
    });

    test(
      'the current week counts from today; later weeks from Monday',
      () async {
        await plan.setMeal(
          monday,
          MealType.dinner,
          plate(khichdi),
          MealPlanScope.everyWeek,
        );
        for (var i = 1; i < 7; i++) {
          await plan.copyDay(monday, [
            monday.addDays(i),
          ], MealPlanScope.everyWeek);
        }
        h.clock.value = DateTime(2026, 9, 30, 9); // Wednesday
        final thisWeek = await plan.groceryFor(IsoWeek.of(monday));
        expect(thisWeek.from, wednesday);
        expect(thisWeek.to, monday.addDays(6));
        expect(thisWeek.cook.single.name, 'Khichdi');
        expect(thisWeek.cook.single.times, 5);
        final nextWeek = await plan.groceryFor(IsoWeek.of(nextMonday));
        expect(nextWeek.from, nextMonday);
        expect(nextWeek.cook.single.times, 7);
      },
    );

    test('ticks, including the amount they were made for', () async {
      await plan.setMeal(
        monday,
        MealType.lunch,
        plate(khichdi),
        MealPlanScope.everyWeek,
      );
      final week = IsoWeek.of(monday);
      final dish = (await plan.groceryFor(week)).cook.single;
      expect(dish.checked, isFalse);
      await plan.setGroceryChecked(week, dish, true);
      expect((await plan.groceryFor(week)).cook.single.checked, isTrue);
      await plan.setGroceryChecked(week, dish, false);
      expect((await plan.groceryFor(week)).cook.single.checked, isFalse);

      // A bought line stores the amount it was ticked for.
      const bananas = GroceryLine(
        key: 'f:banana',
        section: GrocerySection.buy,
        name: 'Banana',
        foodId: 'banana',
        amount: GroceryAmount.count(6, FoodUnitKind.medium),
      );
      await plan.setGroceryChecked(week, bananas, true);
      final stored = await h.mealPlanRepo.groceryItem(
        GroceryItem.uidFor(week.key, 'f:banana'),
      );
      expect(stored!.amount, 'n:6.0:medium');
      expect(stored.checked, isTrue);
      expect(stored.name, isNull);
    });

    test('with the library: bought foods summed, dishes to cook', () async {
      final library = await h.foods.ensureLoaded();
      FoodDef food(String id) => library.byId(id)!;
      PlateItem of(String id, FoodUnitKind kind) =>
          PlateItem.of(food(id), unit: food(id).unit(kind), qty: 1);
      await plan.setMeal(monday, MealType.breakfast, [
        of('banana', FoodUnitKind.medium),
        of('milk', FoodUnitKind.glass),
        of('boiled_egg', FoodUnitKind.medium),
      ], MealPlanScope.everyWeek);
      await plan.setMeal(monday, MealType.dinner, [
        of('rajma', FoodUnitKind.katori),
        of('omelette', FoodUnitKind.piece),
      ], MealPlanScope.everyWeek);
      await plan.copyDay(monday, [
        for (var i = 1; i < 7; i++) monday.addDays(i),
      ], MealPlanScope.everyWeek);

      final list = await plan.groceryFor(IsoWeek.of(monday));
      final buy = {for (final line in list.buy) line.key: line};
      expect(buy.keys, unorderedEquals(['f:banana', 'f:milk', 'b:eggs']));
      expect(buy['f:banana']!.amount!.key, 'n:7.0:medium');
      expect(buy['f:milk']!.amount!.liquid, isTrue);
      expect(
        buy['f:milk']!.amount!.grams,
        Grocery.roundUpWeight(food('milk').unit(FoodUnitKind.glass)!.grams * 7),
      );
      expect(buy['b:eggs']!.name, 'Eggs');
      expect(
        buy['b:eggs']!.amount!.qty,
        7 * (food('boiled_egg').buy!.each + food('omelette').buy!.each),
      );
      expect(list.cook.map((line) => (line.key, line.times)), [('f:rajma', 7)]);
    });

    test("the user's own lines", () async {
      final week = IsoWeek.of(monday);
      await plan.addGroceryItem(week, '  Dish soap ', amount: ' 2 packs ');
      await plan.addGroceryItem(week, 'Atta', amount: '  ');
      var list = await plan.groceryFor(week);
      expect(list.mine.map((l) => (l.name, l.note)), [
        ('Dish soap', '2 packs'),
        ('Atta', null),
      ]);
      expect(list.mine.first.key, startsWith('c:'));

      await plan.setGroceryChecked(week, list.mine.first, true);
      list = await plan.groceryFor(week);
      expect(list.mine.first.checked, isTrue);
      expect(list.mine.first.note, '2 packs');

      final undo = await plan.deleteGroceryItem(list.mine.first.uid!);
      list = await plan.groceryFor(week);
      expect(list.mine.map((l) => l.name), ['Atta']);
      await undo();
      list = await plan.groceryFor(week);
      expect(list.mine.map((l) => l.name), ['Dish soap', 'Atta']);
      // Other weeks have their own lines.
      expect((await plan.groceryFor(week.next)).mine, isEmpty);

      for (final bad in ['', '  ', 'x' * 81]) {
        await expectLater(plan.addGroceryItem(week, bad), throwsArgumentError);
      }
      await expectLater(
        plan.addGroceryItem(week, 'Rice', amount: 'x' * 41),
        throwsArgumentError,
      );
    });
  });
}
