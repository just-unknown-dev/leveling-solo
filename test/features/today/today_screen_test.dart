import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/custom/ui/quest_editor_screen.dart';
import 'package:leveling_solo/features/finances/ui/finance_onboarding_screen.dart';
import 'package:leveling_solo/features/grove/grove_screen.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/habits/ui/habit_editor_screen.dart';
import 'package:leveling_solo/features/health/ui/food_entry_editor_screen.dart';
import 'package:leveling_solo/features/pip/ui/character_portrait.dart';
import 'package:leveling_solo/features/profile/profile_screen.dart';
import 'package:leveling_solo/features/today/today_screen.dart';
import 'package:leveling_solo/features/today/widgets/daily_quest_tile.dart';
import 'package:leveling_solo/features/today/widgets/xp_orb.dart';
import 'package:leveling_solo/shared/widgets/game_tile.dart';
import 'package:leveling_solo/shared/widgets/xp_bar.dart';

import '../../support/app_harness.dart';
import 'today_test_utils.dart';

void main() {
  late AppHarness app;

  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  /// A habit, a meal, this month's money and a quest.
  Future<void> seed() async {
    final h = app.core;
    await h.habits.addHabit(
      name: 'Read 10 pages',
      category: HabitCategory.learning,
      schedule: HabitSchedule.daily,
      targetMinutes: 10,
    );
    await h.habits.addHabit(
      name: 'Meditate for 5 minutes',
      category: HabitCategory.mindfulness,
      schedule: HabitSchedule.daily,
      targetMinutes: 5,
    );
    await h.health.addFood(name: 'Poha', calories: 1240, protein: 30);
    await h.finances.completeOnboarding(income: 60000, balance: 20000);
    await h.finances.addTransaction(
      category: FinanceCategory.salary,
      amount: Money.fromMajor(9000, 'INR'),
    );
    await h.finances.addTransaction(
      category: FinanceCategory.food,
      amount: Money.fromMajor(600, 'INR'),
    );
    await h.custom.addQuest(
      title: 'Run a 10K',
      milestones: ['Run 3K without stopping', 'Run 5K'],
    );
    await h.settle();
  }

  /// The state of the game tile holding [text].
  GameTileState tileState(WidgetTester tester, String text) => tester
      .widget<GameTile>(
        find.ancestor(of: find.text(text), matching: find.byType(GameTile)),
      )
      .state;

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final theme = mode == ThemeMode.dark ? 'Night' : 'Day';

    testWidgets('a new user sees invitations, nothing done ($theme)', (
      tester,
    ) async {
      useSmallPhone(tester);
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, themeMode: mode);

      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.textContaining('Good morning'), findsOneWidget);
      expect(find.text('STATUS'), findsOneWidget);
      expect(find.text('LEVEL'), findsOneWidget);
      expect(find.text('E-rank · Awakened'), findsOneWidget);
      expect(find.text('0 / 100 XP'), findsOneWidget);
      expect(find.text('100 XP to level 2'), findsOneWidget);
      expect(find.byType(CharacterPortrait), findsOneWidget);
      // Pip speaks inside the card.
      expect(
        find.text("Start with one small thing. I'll keep track."),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('0 motes'), findsOneWidget);
      expectTapTarget(tester, find.byTooltip("Opens Pip's grove"));
      expectTapTarget(tester, find.byTooltip('Profile'));

      // Areas not started yet invite, over a dashed track.
      expect(find.bySemanticsLabel('Habits: Start one'), findsOneWidget);
      expect(find.bySemanticsLabel('Money: Set up'), findsOneWidget);
      expect(find.bySemanticsLabel('Quests: Start one'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Health: 0 kcal logged today'),
        findsOneWidget,
      );

      await scrollTo(tester, find.text('Set up money tracking'));
      expect(find.text('DAILY QUESTS'), findsOneWidget);
      expect(find.text('0 of 2 done'), findsOneWidget);
      expect(find.text('Start your first habit'), findsOneWidget);
      expect(find.text('Start a quest'), findsOneWidget);
      expect(tileState(tester, 'Log a meal'), GameTileState.active);
      expect(tileState(tester, 'Move for 10 minutes'), GameTileState.plain);
      expect(tileState(tester, 'Set up money tracking'), GameTileState.invite);
      expect(find.text('2,000 kcal left'), findsOneWidget);
      expect(find.text('A walk counts'), findsOneWidget);
      expect(find.byTooltip('Complete: Log a meal'), findsOneWidget);
      expectTapTarget(tester, find.byTooltip('Complete: Log a meal'));
      expect(find.textContaining(', done'), findsNothing);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await scrollThrough(tester);
      expectTooltipsOnIconButtons(tester);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('Today with data renders on a small phone ($theme)', (
      tester,
    ) async {
      await tester.runAsync(seed);
      useSmallPhone(tester);
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, themeMode: mode);

      expect(find.text('1,240 kcal'), findsOneWidget, reason: 'kcal today');
      expect(find.text('0/2'), findsOneWidget, reason: 'habits');
      expect(find.text('+₹8,400'), findsOneWidget, reason: 'money this month');
      expect(find.bySemanticsLabel('Quests: 1 active'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Health: 1,240 kcal logged today'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Money: +₹8,400 net this month'),
        findsOneWidget,
      );

      await scrollTo(tester, find.text('Run 3K without stopping'));
      // The area icon names the area; the line under the title doesn't.
      expect(find.text('Run a 10K'), findsOneWidget);
      expect(find.text('10 min'), findsOneWidget);
      expect(find.textContaining('Habits ·'), findsNothing);
      expect(find.text('+10 XP'), findsWidgets);
      expect(find.byTooltip('Complete: Read 10 pages'), findsOneWidget);
      expect(find.byTooltip('Log a meal, done'), findsOneWidget);
      expect(tileState(tester, 'Log a meal'), GameTileState.done);
      expect(tileState(tester, 'Read 10 pages'), GameTileState.active);
      expect(tileState(tester, 'Meditate for 5 minutes'), GameTileState.plain);

      await scrollThrough(tester);
      expectTooltipsOnIconButtons(tester);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('rewards read at 4.5:1 on their tiles ($theme)', (
      tester,
    ) async {
      await tester.runAsync(seed);
      await pumpApp(tester, themeMode: mode);
      await scrollTo(tester, find.text('Log a meal'));

      Color fillBehind(Finder text) {
        final tile = find.ancestor(of: text, matching: find.byType(GameTile));
        final material = tester.widget<Material>(
          find.descendant(of: tile, matching: find.byType(Material)).first,
        );
        final chip = find.ancestor(
          of: text,
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).color != null,
          ),
        );
        final base = material.color!;
        final inner = find.descendant(of: tile, matching: chip);
        if (inner.evaluate().isEmpty) return base;
        final tint =
            (tester.widget<DecoratedBox>(inner.first).decoration
                    as BoxDecoration)
                .color!;
        return Color.alphaBlend(tint, base);
      }

      double contrast(Color a, Color b) {
        final la = a.computeLuminance();
        final lb = b.computeLuminance();
        return (la > lb ? la + 0.05 : lb + 0.05) /
            (la > lb ? lb + 0.05 : la + 0.05);
      }

      final tiles = find.byType(DailyQuestTile);
      for (final element in tiles.evaluate()) {
        final tile = element.widget as DailyQuestTile;
        final label = tile.rewardLabel;
        if (label == null) continue;
        final text = find.descendant(
          of: find.byWidget(tile),
          matching: find.text(label),
        );
        final color = tester.widget<Text>(text).style!.color!;
        expect(
          contrast(color, fillBehind(text)),
          greaterThanOrEqualTo(4.5),
          reason: '${tile.title} (${tile.done ? 'done' : 'open'})',
        );
      }
    });
  }

  testWidgets('a habit completes in place: orb, cheer, XP, and Undo', (
    tester,
  ) async {
    await tester.runAsync(seed);
    await pumpApp(tester);
    final xp = app.core.totalXp;

    await scrollTo(tester, find.byTooltip('Complete: Read 10 pages'));
    await tester.tap(find.byTooltip('Complete: Read 10 pages'));
    var orb = false;
    for (var i = 0; i < 30 && !orb; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      orb = find.byType(XpOrb).evaluate().isNotEmpty;
    }
    expect(orb, isTrue, reason: 'the XP orb flies to the bar');
    // It lands on the card's segmented XP bar.
    final bar = find.byWidgetPredicate((w) => w is XpBar && w.segments == 10);
    final target = tester.widget<XpOrb>(find.byType(XpOrb)).to;
    final barRect = tester.getRect(bar);
    // (The top of the screen when the bar is scrolled out of view.)
    expect(target.dy, closeTo(math.max(0, barRect.center.dy), 1));
    expect(target.dx, inInclusiveRange(barRect.left, barRect.right));
    expect(
      tester
          .widget<CharacterPortrait>(find.byType(CharacterPortrait))
          .expression,
      PipExpression.cheer,
    );
    await settle(tester);

    expect(app.core.totalXp, xp + 10);
    expect(find.text('Read 10 pages done · +10 XP'), findsOneWidget);
    expect(find.byTooltip('Mark as not done: Read 10 pages'), findsOneWidget);
    expect(find.byType(XpOrb), findsNothing);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(app.core.totalXp, xp);
    expect(find.byTooltip('Complete: Read 10 pages'), findsOneWidget);

    await finish(tester);
  });

  testWidgets('with reduced motion there is no orb', (tester) async {
    await tester.runAsync(seed);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester);

    await scrollTo(tester, find.byTooltip('Complete: Meditate for 5 minutes'));
    await tester.tap(find.byTooltip('Complete: Meditate for 5 minutes'));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.byType(XpOrb), findsNothing);
    }
    await settle(tester);
    expect(find.text('Meditate for 5 minutes done · +10 XP'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('logging items and invitations open their editors', (
    tester,
  ) async {
    await pumpApp(tester);

    await scrollTo(tester, find.byTooltip('Complete: Log a meal'));
    await tester.tap(find.byTooltip('Complete: Log a meal'));
    await settle(tester);
    expect(find.byType(FoodEntryEditorScreen), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    await scrollTo(tester, find.text('Start your first habit'));
    await tester.tap(find.text('Start your first habit'));
    await settle(tester);
    expect(find.byType(HabitEditorScreen), findsOneWidget);
  });

  testWidgets('attributes that invite open their setup', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Set up'));
    await settle(tester);
    expect(find.byType(FinanceOnboardingScreen), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('Start one').last);
    await settle(tester);
    expect(find.byType(QuestEditorScreen), findsOneWidget);
  });

  testWidgets('screen readers can open an attribute', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    final node = tester.getSemantics(find.bySemanticsLabel('Money: Set up'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets("the motes pill and Pip's bubble open the grove", (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip("Opens Pip's grove"));
    await settle(tester);
    expect(find.byType(GroveScreen), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text("Start with one small thing. I'll keep track."));
    await settle(tester);
    expect(find.byType(GroveScreen), findsOneWidget);
    await finish(tester);
  });

  testWidgets('with the companion off Pip stays quiet', (tester) async {
    await tester.runAsync(() => app.settings.setCompanion(false));
    await pumpApp(tester);
    expect(find.byType(CharacterPortrait), findsOneWidget);
    expect(
      find.text("Start with one small thing. I'll keep track."),
      findsNothing,
    );
  });

  testWidgets('the profile button opens Profile', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Profile'));
    await settle(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  group('DailyQuestsHeader pips', () {
    Future<List<Color>> pips(WidgetTester tester, int done, int total) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailyQuestsHeader(
              label: 'Daily quests',
              done: done,
              total: total,
              progressLabel: '$done of $total done',
            ),
          ),
        ),
      );
      return [
        for (final box in tester.widgetList<Container>(
          find.byWidgetPredicate(
            (w) => w is Container && w.constraints?.maxWidth == 8,
          ),
        ))
          (box.decoration! as BoxDecoration).color!,
      ];
    }

    testWidgets('one per quest, filled as they are done', (tester) async {
      final colors = await pips(tester, 2, 3);
      expect(colors, hasLength(3));
      expect(colors[0], colors[1]);
      expect(colors[1], isNot(colors[2]));
      expect(find.text('2 of 3 done'), findsOneWidget);
    });

    testWidgets('at most eight, full only when all are done', (tester) async {
      var colors = await pips(tester, 11, 12);
      expect(colors, hasLength(8));
      expect(colors.last, isNot(colors.first));
      colors = await pips(tester, 12, 12);
      expect(colors.toSet(), hasLength(1));
    });

    testWidgets('none without quests', (tester) async {
      expect(await pips(tester, 0, 0), isEmpty);
      expect(find.text('0 of 0 done'), findsNothing);
    });
  });
}
