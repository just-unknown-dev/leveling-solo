import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/today/today_screen.dart';
import 'package:leveling_solo/l10n/l10n.dart';

import '../../support/app_harness.dart';
import 'today_test_utils.dart';

/// Today in every language on a small phone with large text, for the states
/// the app-wide locale smoke test doesn't seed: a brand-new user (every
/// attribute inviting, Pip's first line) and a half-done day in the evening.
///
/// The test font draws each glyph 1 em wide, so this errs on the side of
/// catching overflows.
void main() {
  late AppHarness app;

  Future<void> halfDone() async {
    final h = app.core;
    await h.habits.addHabit(
      name: 'Walk for 10 minutes',
      category: HabitCategory.fitness,
      schedule: HabitSchedule.daily,
      targetMinutes: 10,
    );
    await h.settle();
    await h.habits.completeToday(h.habits.habits.value.first);
    await h.health.addFood(name: 'Apple', calories: 100, protein: 1);
    await h.settle();
  }

  for (final locale in L10n.supportedLocales) {
    group(locale.toLanguageTag(), () {
      tearDown(AppHarness.reset);

      for (final (name, seed) in [
        ('new user', null),
        ('half done', halfDone),
      ]) {
        testWidgets(name, (tester) async {
          await tester.runAsync(() async {
            app = await AppHarness.create(now: DateTime(2026, 9, 26, 20));
            if (seed != null) await seed();
          });
          useSmallPhone(tester);
          tester.platformDispatcher.localesTestValue = [locale];
          addTearDown(tester.platformDispatcher.clearLocalesTestValue);

          // Layout errors (overflows) fail the test with the full report.
          await pumpApp(tester);
          expect(find.byType(TodayScreen), findsOneWidget);
          await scrollThrough(tester);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }
}
