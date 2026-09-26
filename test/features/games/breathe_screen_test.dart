import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/games/breathe/breathe_screen.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';

import '../../support/app_harness.dart';

/// A 360×640 phone with large text.
void usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 1920)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pumps [seconds] in 100 ms frames.
Future<void> breathe(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> letSave(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await settle(tester);
}

void main() {
  late AppHarness app;
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('renders the guide in ${mode.name} on a small phone', (
      tester,
    ) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.groveBreathe, themeMode: mode);

      expect(find.byType(BreatheScreen), findsOneWidget);
      expect(find.text('BREATHE WITH PIP'), findsOneWidget);
      expect(find.text('Box · 4-4-4-4'), findsOneWidget);
      expect(find.text('Get ready'), findsOneWidget);
      expect(find.text('BREATH 1 OF 6'), findsOneWidget);
      expect(
        find.text(
          'Hold anywhere while you breathe in.\nLet go to breathe out.',
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Close'), findsOneWidget);
      expect(find.byTooltip('Pause'), findsOneWidget);
      for (final button in tester.widgetList<IconButton>(
        find.byType(IconButton),
      )) {
        expect(button.tooltip, isNotNull);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('follows the box pattern whether or not you hold', (
    tester,
  ) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveBreathe);
    await breathe(tester, 3.5);
    expect(find.text('Breathe in'), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(180, 400));
    await breathe(tester, 4);
    expect(find.text('Hold'), findsOneWidget);
    await gesture.up();
    await breathe(tester, 4);
    expect(find.text('Breathe out'), findsOneWidget);
    await breathe(tester, 4);
    expect(find.text('Hold'), findsOneWidget);
    await breathe(tester, 4);
    expect(find.text('BREATH 2 OF 6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pause, then start over', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveBreathe);
    await breathe(tester, 5);
    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.text('Start over'));
    await settle(tester);
    expect(find.text('Get ready'), findsOneWidget);
  });

  testWidgets('finishing pays a rewarded play and can mark the habit done', (
    tester,
  ) async {
    final h = app.core;
    final habit = await h.habits.addHabit(
      name: 'Meditate 5 min',
      category: HabitCategory.mindfulness,
      schedule: HabitSchedule.daily,
    );
    h.dailyQuestsDone.value = 1;

    usePhone(tester);
    await pumpApp(tester, location: Routes.groveBreathe);
    expect(find.text('Finishing counts toward Meditate 5 min'), findsOneWidget);

    await breathe(tester, 3 + 6 * 16 + 1);
    await letSave(tester);
    expect(find.text('Nicely done'), findsWidgets);
    expect(find.text('6 slow breaths with Pip.'), findsOneWidget);
    expect(find.text('+15 motes for Pip’s grove'), findsOneWidget);
    expect(h.rewards.motes, greaterThanOrEqualTo(15));
    expect(
      h.habits.statsFor(habit).doneToday,
      isFalse,
      reason: 'not by itself',
    );

    await tester.tap(find.text('Mark Meditate 5 min done'));
    await letSave(tester);
    expect(
      h.habits.statsFor(h.habits.habitByUid(habit.uid)!).doneToday,
      isTrue,
    );
    expect(find.text('Meditate 5 min is done for today'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Back to grove'));
    await settle(tester);
    expect(find.byType(BreatheScreen), findsNothing);
  });

  testWidgets('without a play unlocked it is practice', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveBreathe);
    expect(find.textContaining('Finishing counts toward'), findsNothing);
    await breathe(tester, 3 + 6 * 16 + 1);
    await letSave(tester);
    expect(
      find.text('Practice run. Finish a daily quest to earn a rewarded play.'),
      findsOneWidget,
    );
    expect(app.core.rewards.motes, 0);
  });
}
