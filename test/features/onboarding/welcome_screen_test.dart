import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/onboarding/habit_templates.dart';
import 'package:leveling_solo/features/onboarding/onboarding_gate.dart';
import 'package:leveling_solo/features/onboarding/welcome_screen.dart';
import 'package:leveling_solo/features/pip/ui/pip_avatar.dart';
import 'package:leveling_solo/features/today/today_screen.dart';
import 'package:leveling_solo/l10n/l10n.dart';

import '../../support/app_harness.dart';
import '../today/today_test_utils.dart';

void main() {
  late AppHarness app;

  setUp(() async => app = await AppHarness.create(onboardingDone: false));
  tearDown(AppHarness.reset);

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text);
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final theme = mode == ThemeMode.dark ? 'Night' : 'Day';

    testWidgets('every step fits a small phone ($theme)', (tester) async {
      useSmallPhone(tester);
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, themeMode: mode);

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(
        find.text(
          "Hi, I'm Pip. I'll keep track of your progress and nudge you, "
          'gently.',
        ),
        findsOneWidget,
      );
      expect(find.text('E-RANK · SPROUT'), findsOneWidget);
      expect(find.bySemanticsLabel('Step 1 of 4'), findsOneWidget);
      expect(find.bySemanticsLabel('Pip, happy, Sprout form'), findsOneWidget);
      expect(tester.takeException(), isNull);

      for (final step in [2, 3, 4]) {
        await tapText(tester, 'Continue');
        expect(find.bySemanticsLabel('Step $step of 4'), findsOneWidget);
        expect(find.byTooltip('Back'), findsOneWidget);
        expectTooltipsOnIconButtons(tester);
        await scrollThrough(tester);
        expect(tester.takeException(), isNull, reason: 'step $step');
      }
      expect(find.text('Pick a first habit'), findsOneWidget);
      semantics.dispose();
    });
  }

  // Wide windows put Pip beside the step; tall ones keep it above.
  for (final (name, size, beside) in [
    ('landscape phone', const Size(915, 412), true),
    ('portrait tablet', const Size(800, 1280), false),
    ('desktop', const Size(1440, 900), true),
  ]) {
    testWidgets('every step lays out on a $name', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester);

      for (final step in [1, 2, 3, 4]) {
        expect(find.bySemanticsLabel('Step $step of 4'), findsOneWidget);
        final action = tester.getRect(find.byType(FilledButton));
        // The last step shows Pip only beside it.
        if (beside || step < 4) {
          final pip = tester.getRect(find.byType(PipAvatar).first);
          if (beside) {
            expect(pip.right, lessThan(action.left), reason: 'step $step');
          } else {
            expect(pip.bottom, lessThan(action.top), reason: 'step $step');
          }
        }
        expect(tester.takeException(), isNull, reason: 'step $step');
        if (step < 4) await tapText(tester, 'Continue');
      }
    });
  }

  testWidgets('answers are saved and the first habit is created', (
    tester,
  ) async {
    await pumpApp(tester);

    await tapText(tester, 'Continue');
    expect(find.text('What should I call you?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  Aarav ');
    await tapText(tester, 'Continue');
    expect(app.core.kvValues.values[StorageKeys.profileName], 'Aarav');

    expect(find.text('Nice to meet you, Aarav.'), findsOneWidget);
    await tapText(tester, 'Health');
    await tapText(tester, 'Habits');
    await tapText(tester, 'Continue');
    expect(app.core.kvValues.values[StorageKeys.focusAreas], 'habits,health');

    expect(find.text("Let's go"), findsOneWidget);
    await tapText(tester, 'Read 10 pages');
    await tapText(tester, 'Start with this habit');

    expect(app.settings.onboardingDone.value, isTrue);
    expect(find.byType(TodayScreen), findsOneWidget);
    final habit = app.core.habits.habits.value.single;
    expect(habit.name, 'Read 10 pages');
    expect(habit.category, HabitCategory.learning);
    expect(habit.targetMinutes, 10);
    expect(find.textContaining('Aarav'), findsOneWidget);
  });

  testWidgets('every step can be skipped', (tester) async {
    await pumpApp(tester);
    for (var i = 0; i < 4; i++) {
      await tapText(tester, 'Skip');
    }
    expect(app.settings.onboardingDone.value, isTrue);
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(app.core.habits.habits.value, isEmpty);
    expect(app.core.kvValues.values[StorageKeys.profileName], isNull);
    expect(app.core.kvValues.values[StorageKeys.focusAreas], isNull);
  });

  testWidgets('back returns to the previous step', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Continue');
    expect(find.bySemanticsLabel('Step 2 of 4'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('E-RANK · SPROUT'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
  });

  group('templates', () {
    test('six small daily habits with names', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(HabitTemplate.values, hasLength(6));
      for (final template in HabitTemplate.values) {
        expect(template.name(l10n), isNotEmpty);
        expect(template.schedule, HabitSchedule.daily);
        expect(template.targetMinutes, inInclusiveRange(1, 10));
      }
    });
  });

  group('onboarding gate', () {
    test('users with data skip the welcome flow', () async {
      final h = app.core;
      Future<void> gate() => ensureOnboardingState(
        settings: app.settings,
        habits: h.habits,
        health: h.health,
        finances: h.finances,
        custom: h.custom,
      );

      await gate();
      expect(app.settings.onboardingDone.value, isFalse, reason: 'no data');

      await h.custom.addQuest(title: 'Learn to swim');
      await gate();
      expect(app.settings.onboardingDone.value, isTrue);
    });

    test('a food log counts as data', () async {
      final h = app.core;
      await h.health.addFood(name: 'Tea', calories: 40, protein: 1);
      await ensureOnboardingState(
        settings: app.settings,
        habits: h.habits,
        health: h.health,
        finances: h.finances,
        custom: h.custom,
      );
      expect(app.settings.onboardingDone.value, isTrue);
    });
  });
}
