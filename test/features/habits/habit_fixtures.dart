import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/habits/data/habit.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/habits/state/habits_controller.dart';

import '../../support/app_harness.dart';

/// Shared setup for the Habits widget tests.
///
/// The seeded habits, as of Thursday 1 October 2026:
/// - Read 10 pages: 7 days in a row, levelled up to 2, done today.
/// - Push-up: 7 days in a row, done today, ready to level up.
/// - Meditate: done Tuesday, missed Wednesday (a nudge), open today.
/// - Stretch: once a week, done Monday (rests for the rest of the week).
/// - Journal: Mon / Wed / Fri (rests on Thursday).
late AppHarness app;
late Map<String, Habit> seeded;

HabitsController get habits => app.core.habits;

Future<void> seedHabits() async {
  final h = app.core;
  Future<Habit> add(
    String name,
    HabitCategory category, [
    HabitSchedule schedule = HabitSchedule.daily,
  ]) => h.habits.addHabit(
    name: name,
    category: category,
    schedule: schedule,
    anchor: 'After breakfast',
    ifThenFallback: name == 'Push-up' ? 'If I travel, 10 squats.' : '',
    reminderMinutes: name == 'Journal' ? 21 * 60 : null,
  );

  final read = await add('Read 10 pages', HabitCategory.learning);
  final pushUp = await add('Push-up', HabitCategory.fitness);
  final meditate = await add('Meditate', HabitCategory.mindfulness);
  final stretch = await add(
    'Stretch',
    HabitCategory.fitness,
    const TimesPerWeekSchedule(1),
  );
  final journal = await add(
    'Journal',
    HabitCategory.organization,
    WeekdaysSchedule({1, 3, 5}),
  );
  // Friday 25 September to Thursday 1 October.
  for (var day = 0; day < 7; day++) {
    await h.habits.completeToday(read);
    await h.habits.completeToday(pushUp);
    if (day == 3) await h.habits.completeToday(stretch);
    if (day == 4) await h.habits.completeToday(meditate);
    if (day < 6) h.advanceDays(1);
  }
  await h.habits.levelUp(read);
  await h.settle();
  seeded = {for (final habit in h.habits.habits.value) habit.name: habit};
  expect(seeded.keys, hasLength(5));
  expect(journal.uid, seeded['Journal']!.uid);
}

/// A small phone with large text.
void useSmallPhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The page's main scroll view.
Finder get page => find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

/// Scrolls the page to its end, so all of it gets built (and laid out,
/// which is where overflows show up).
Future<void> scrollThrough(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.drag(page, const Offset(0, -300));
    await settle(tester);
  }
}

Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 150, scrollable: page);
  await settle(tester);
}

void expectTooltipsOnIconButtons(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotNull, reason: '${button.icon}');
  }
  for (final menu in tester.widgetList<PopupMenuButton<Object?>>(
    find.byWidgetPredicate((w) => w is PopupMenuButton),
  )) {
    expect(menu.tooltip, isNotNull);
  }
}

/// Lets snack bars time out so no timer outlives the test.
Future<void> finish(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await settle(tester);
}
