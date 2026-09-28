import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/health/data/meal_plan_slot.dart';
import 'package:leveling_solo/features/health/data/meal_plan_template.dart';
import 'package:leveling_solo/features/health/data/saved_meal.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/domain/meal_plan.dart';

SavedMealItem item(String name, {double kcal = 100}) => SavedMealItem(
  foodId: name.toLowerCase(),
  name: name,
  unit: FoodUnitKind.piece,
  qty: 1,
  grams: 50,
  nutrients: Nutrients(kcal: kcal, protein: 2),
);

void main() {
  final monday = LocalDate(2026, 9, 28);
  final poha = [item('Poha', kcal: 250)];
  final rajma = [item('Rajma', kcal: 300), item('Jeera rice', kcal: 200)];
  final khichdi = [item('Khichdi', kcal: 350)];
  final fruit = [item('Apple', kcal: 80)];

  group('resolving a day', () {
    final weekly = {
      MealType.breakfast: poha,
      MealType.lunch: rajma,
      MealType.snack: fruit,
    };

    test('with the weekly plan only, every meal comes from it', () {
      final day = resolveDayPlan(monday, weekly: weekly);
      expect(day.date, monday);
      expect(day.meals.keys, unorderedEquals(weekly.keys));
      expect(day.meals.values.map((m) => m.source).toSet(), {
        PlanSource.weekly,
      });
      expect(day.changed, isEmpty);
      expect(day.meals[MealType.lunch]!.items, rajma);
      expect(day.meals[MealType.lunch]!.date, monday);
      expect(day.meals[MealType.lunch]!.totals.kcal, 500);
      expect(day.totals.kcal, 250 + 500 + 80);
      // Eating order, not enum order.
      expect(day.ordered.map((m) => m.mealType), [
        MealType.breakfast,
        MealType.lunch,
        MealType.snack,
      ]);
    });

    test('a one-day change with items replaces the weekly meal', () {
      final day = resolveDayPlan(
        monday,
        weekly: weekly,
        dayChanges: {MealType.lunch: khichdi},
      );
      expect(day.meals[MealType.lunch]!.items, khichdi);
      expect(day.meals[MealType.lunch]!.source, PlanSource.day);
      expect(day.changed, {MealType.lunch});
      // The other meals still follow the weekly plan.
      expect(day.meals[MealType.breakfast]!.source, PlanSource.weekly);
      expect(day.meals[MealType.snack]!.items, fruit);
    });

    test('a one-day change to nothing clears the meal for that day', () {
      final day = resolveDayPlan(
        monday,
        weekly: weekly,
        dayChanges: {MealType.lunch: const []},
      );
      expect(day.meals.containsKey(MealType.lunch), isFalse);
      expect(day.changed, {MealType.lunch});
      expect(day.meals.keys, {MealType.breakfast, MealType.snack});
    });

    test('a one-day change can add a meal the weekly plan lacks', () {
      final day = resolveDayPlan(
        monday,
        weekly: weekly,
        dayChanges: {MealType.dinner: khichdi},
      );
      expect(day.meals[MealType.dinner]!.source, PlanSource.day);
      expect(day.ordered.last.mealType, MealType.dinner);
    });

    test('a deleted change follows the weekly plan; a deleted weekly '
        'meal is nothing', () {
      // Deleted records are not live, so they are simply absent here.
      final day = resolveDayPlan(monday, weekly: {MealType.breakfast: poha});
      expect(day.meals.keys, {MealType.breakfast});
      expect(day.changed, isEmpty);
      expect(resolveDayPlan(monday).isEmpty, isTrue);
      // An empty weekly meal counts as nothing planned.
      expect(
        resolveDayPlan(monday, weekly: {MealType.lunch: const []}).isEmpty,
        isTrue,
      );
    });
  });

  group('ISO weeks', () {
    test('2026 has 53 weeks and New Year 2027 is in its last one', () {
      final newYear = LocalDate(2027, 1, 1);
      final week = IsoWeek.of(newYear);
      expect(week, IsoWeek(2026, 53));
      expect(week.key, '2026-W53');
      expect(IsoWeek.tryParse('2026-W53'), week);
      expect(week.monday, LocalDate(2026, 12, 28));
      expect(week.sunday, LocalDate(2027, 1, 3));
      expect(week.next.key, '2027-W01');
      expect(week.next.monday, LocalDate(2027, 1, 4));
      expect(IsoWeek.tryParse('2027-W53'), isNull);
    });

    test('Sunday belongs to the week that started on Monday', () {
      final sunday = LocalDate(2026, 10, 4);
      expect(IsoWeek.of(sunday), IsoWeek.of(monday));
      expect(IsoWeek.of(sunday).key, '2026-W40');
      expect(MealPlanSlot.weeklyKey(sunday.weekday), 'w7');
      expect(MealPlanSlot.weeklyKey(monday.weekday), 'w1');
    });
  });

  group('stored records', () {
    test('slot keys and uids are deterministic', () {
      expect(MealPlanSlot.dayKey(monday), 'd2026-09-28');
      expect(
        MealPlanSlot.uidFor('d2026-09-28', MealType.lunch),
        'plan:d2026-09-28:lunch',
      );
      for (final key in ['w1', 'w7', 'd2026-09-28']) {
        expect(MealPlanSlot.keyPattern.hasMatch(key), isTrue, reason: key);
      }
      for (final key in ['w0', 'w8', 'd2026-9-28', 'x1', '']) {
        expect(MealPlanSlot.keyPattern.hasMatch(key), isFalse, reason: key);
      }
      const slot = MealPlanSlot(
        uid: 'plan:d2026-09-28:lunch',
        ownerUid: 'u',
        createdAt: '2026-09-28T09:00:00.000Z',
        updatedAt: '2026-09-28T09:00:00.000Z',
        key: 'd2026-09-28',
        mealType: MealType.lunch,
      );
      expect(slot.isWeekly, isFalse);
      expect(slot.date, monday);
      expect(slot.weekday, isNull);
    });

    test('templates round-trip through their JSON', () {
      final slots = {
        1: {MealType.lunch: rajma, MealType.dinner: khichdi},
        7: {MealType.breakfast: poha},
        3: <MealType, List<SavedMealItem>>{MealType.snack: const []},
      };
      final json = MealPlanTemplate.encodeSlots(slots);
      expect(json, startsWith('{"1":{"lunch":['));
      final decoded = MealPlanTemplate.decodeSlots(json);
      expect(decoded.keys, unorderedEquals([1, 7]));
      expect(decoded[1]![MealType.lunch]!.map((i) => i.name), [
        'Rajma',
        'Jeera rice',
      ]);
      expect(decoded[1]![MealType.lunch]!.first.nutrients.kcal, 300);
      expect(decoded[7]![MealType.breakfast]!.single.foodId, 'poha');
      final template = MealPlanTemplate(
        uid: 't',
        ownerUid: 'u',
        createdAt: '2026-09-28T09:00:00.000Z',
        updatedAt: '2026-09-28T09:00:00.000Z',
        name: 'Exam week',
        slots: decoded,
      );
      expect(template.mealCount, 3);
      expect(MealPlanTemplate.decodeSlots('not json'), isEmpty);
      expect(MealPlanTemplate.decodeSlots('{"9":{"lunch":[]}}'), isEmpty);
    });
  });
}
