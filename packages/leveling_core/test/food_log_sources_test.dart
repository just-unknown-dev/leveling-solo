import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

final LocalDate today = LocalDate(2026, 9, 25);

FoodLogItem item(String uid, {String? meal, LocalDate? date}) =>
    (uid: uid, mealId: meal, date: date ?? today);

void main() {
  group('foodLogSources', () {
    test('a meal of several items is one food log', () {
      final sources = foodLogSources([
        item('m1', meal: 'm1'),
        item('m1-b', meal: 'm1'),
        item('m1-c', meal: 'm1'),
      ]);
      expect(sources.map((s) => s.ledgerId), ['food:m1']);
      expect(sources.single.sourcePath, 'food_entries/m1');
      expect(sources.single.date, today);

      final ledger = deriveLedger(sources, today: today);
      expect(ledger.single.amount, XpPolicy.v1.foodLog);
    });

    test('entries without a meal id keep their per-entry ledger ids', () {
      final sources = foodLogSources([item('a'), item('b')]);
      expect(sources.map((s) => s.ledgerId), ['food:a', 'food:b']);
    });

    test('a meal keeps its id when its first item is gone', () {
      final sources = foodLogSources([
        item('m1-b', meal: 'm1'),
        item('m1-c', meal: 'm1'),
      ]);
      expect(sources.map((s) => s.ledgerId), ['food:m1']);
    });

    test('the daily limit counts meals, not items', () {
      final items = [
        for (var meal = 0; meal < 8; meal++)
          for (var i = 0; i < 3; i++) item('m$meal-$i', meal: 'm$meal'),
      ];
      final ledger = deriveLedger(foodLogSources(items), today: today);
      expect(ledger, hasLength(XpPolicy.v1.foodLogsPerDay));
      expect(ledger.map((e) => e.id), [
        for (var meal = 0; meal < 6; meal++) 'food:m$meal',
      ]);
    });
  });
}
