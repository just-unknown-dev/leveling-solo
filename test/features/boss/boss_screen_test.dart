import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/boss/art/boss_art.dart';
import 'package:leveling_solo/features/boss/ui/boss_screen.dart';
import 'package:leveling_solo/features/habits/data/habit.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';

import '../../support/app_harness.dart';
import '../../support/harness.dart';

/// A 360×640 phone with large text.
void usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 1920)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<List<Habit>> threeHabits(Harness h) async => [
  for (final name in ['Read 10 pages', 'Morning walk', 'Stretch'])
    await h.habits.addHabit(
      name: name,
      category: HabitCategory.fitness,
      schedule: HabitSchedule.daily,
    ),
];

Future<void> completeAll(Harness h, List<Habit> habits) async {
  for (final habit in habits) {
    await h.habits.completeToday(h.habits.habitByUid(habit.uid)!);
  }
}

void main() {
  late AppHarness app;
  tearDown(AppHarness.reset);

  group('boss screen mid-week', () {
    // Friday of 2026-W39.
    setUp(() async {
      app = await AppHarness.create(now: DateTime(2026, 9, 25, 9));
      final h = app.core;
      await h.health.addFood(name: 'Lunch', calories: 500, protein: 20);
      final habits = await threeHabits(h);
      await completeAll(h, habits.take(2).toList());
      await h.boss.load();
    });

    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      testWidgets('renders in ${mode.name} on a small phone', (tester) async {
        usePhone(tester);
        await pumpApp(tester, location: Routes.boss, themeMode: mode);

        final state = app.core.boss.state.value;
        expect(find.byType(BossScreen), findsOneWidget);
        expect(find.text('WEEKLY BOSS'), findsOneWidget);
        expect(find.byType(BossSprite), findsWidgets);
        expect(find.text('3 days left'), findsOneWidget, reason: 'Fri–Sun');
        expect(find.text('${state.hp} / 100'), findsOneWidget);
        expect(state.hp, 100 - 4 - 10 - 10);
        await tester.scrollUntilVisible(find.text('Defeat it by Sunday'), 200);
        expect(
          find.text(
            '50 motes. Your first boss, and your fourth, also earn a title.',
          ),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(find.text('Meal logged'), 200);
        expect(find.text('LAST HITS'), findsOneWidget);
        expect(find.text('Read 10 pages'), findsOneWidget);
        expect(find.text('Morning walk'), findsOneWidget);
        expect(find.text('−10'), findsNWidgets(2));

        for (final button in tester.widgetList<IconButton>(
          find.byType(IconButton),
        )) {
          expect(button.tooltip, isNotNull);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('without the engine the new hits count as seen', (
      tester,
    ) async {
      expect(app.core.boss.unseenHits.value, hasLength(3));
      await pumpApp(tester, location: Routes.boss);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await settle(tester);
      expect(app.core.boss.unseenHits.value, isEmpty);
    });

    testWidgets('screen readers hear the boss and its health', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, location: Routes.boss);
      final name = app.core.boss.state.value.boss.id;
      expect(
        find.bySemanticsLabel(RegExp('^${_names[name]}, ')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Boss health \d+ of 100$')),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('boss screen after a win', () {
    // Monday of 2026-W39; four days of three habits beat the boss on
    // Thursday, and the next Monday brings a new one.
    setUp(() async {
      app = await AppHarness.create(now: DateTime(2026, 9, 21, 9));
      final h = app.core;
      final habits = await threeHabits(h);
      for (var day = 0; day < 4; day++) {
        if (day > 0) h.advanceDays(1);
        await completeAll(h, habits);
      }
      await h.settle();
      await h.boss.load();
      await h.rewards.load();
    });

    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      testWidgets('shows the defeat in ${mode.name}', (tester) async {
        usePhone(tester);
        await pumpApp(tester, location: Routes.boss, themeMode: mode);

        expect(app.core.boss.state.value.defeated, isTrue);
        expect(find.text('Defeated'), findsWidgets);
        await tester.scrollUntilVisible(find.text('Defeated on Thursday'), 200);
        expect(find.text('0 / 100'), findsOneWidget);
        expect(
          find.text('+50 motes for Pip’s grove. A new boss arrives on Monday.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('next week recaps the win', (tester) async {
      final h = app.core;
      h.advanceDays(4); // Monday 2026-09-28
      h.boss.refresh();
      final last = h.boss.lastWeek.value;
      expect(last.defeated, isTrue);

      usePhone(tester);
      await pumpApp(tester, location: Routes.boss);
      await tester.scrollUntilVisible(find.text('LAST WEEK'), 200);
      expect(find.textContaining('You beat the'), findsOneWidget);
      expect(
        find.text(
          'No hits yet. Finish a habit or log a meal to land '
          'the first one.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('boss screen after a miss', () {
    setUp(() async {
      app = await AppHarness.create(now: DateTime(2026, 9, 25, 9));
      final h = app.core;
      await h.health.addFood(name: 'Lunch', calories: 500, protein: 20);
      h.advanceDays(3); // Monday of the next week
      h.boss.refresh();
    });

    testWidgets('the escaped boss is recapped calmly', (tester) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.boss);
      expect(find.text('7 days left'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('LAST WEEK'), 200);
      expect(
        find.textContaining(
          'got away with 96 HP left. This week is a fresh '
          'start.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}

const _names = {
  BossId.snoozeSlime: 'Snooze Slime',
  BossId.doomscrollWisp: 'Doomscroll Wisp',
  BossId.clutterGolem: 'Clutter Golem',
  BossId.impulseImp: 'Impulse Imp',
};
