import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/habits/ui/habit_detail_screen.dart';
import 'package:leveling_solo/features/habits/ui/habit_editor_screen.dart';
import 'package:leveling_solo/features/habits/ui/habits_screen.dart';
import 'package:leveling_solo/shared/widgets/game_tile.dart';
import 'package:leveling_solo/shared/widgets/pixel_art.dart';

import '../../support/app_harness.dart';
import 'habit_fixtures.dart';

/// The tile that [text] sits in.
Finder tileWith(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(GameTile)).first;

void main() {
  setUp(() async {
    app = await AppHarness.create(onboardingDone: true);
    await seedHabits();
  });
  tearDown(AppHarness.reset);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final theme = mode == ThemeMode.dark ? 'Night' : 'Day';

    testWidgets('habits list renders on a small phone ($theme)', (
      tester,
    ) async {
      useSmallPhone(tester);
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, location: Routes.habits, themeMode: mode);

      expect(find.byType(HabitsScreen), findsOneWidget);
      expect(find.text('DISCIPLINE'), findsOneWidget);
      expect(find.text('New habit'), findsOneWidget);
      // Journal and Stretch rest today; the other three count.
      expect(find.text('2 of 3 done'), findsOneWidget);
      expect(find.bySemanticsLabel('Push-up, done today'), findsOneWidget);
      expect(find.text('7-day streak'), findsNWidgets(2));
      expect(find.text('Ready to level up'), findsOneWidget);

      // Each tile shows its category's pixel icon; done habits are quieter.
      PixelGlyph glyphOf(String name) => tester
          .widget<AreaIconTile>(
            find.descendant(
              of: tileWith(name),
              matching: find.byType(AreaIconTile),
            ),
          )
          .glyph!;
      expect(glyphOf('Read 10 pages'), PixelGlyph.book);
      expect(glyphOf('Push-up'), PixelGlyph.bolt);
      expect(
        tester.widget<GameTile>(tileWith('Push-up')).state,
        GameTileState.done,
      );

      await scrollTo(tester, find.bySemanticsLabel('Complete Meditate'));
      expect(find.text('Missed once — never miss twice.'), findsOneWidget);
      // The only open habit today is the next thing to do.
      expect(glyphOf('Meditate'), PixelGlyph.leaf);
      expect(
        tester.widget<GameTile>(tileWith('Meditate')).state,
        GameTileState.active,
      );
      final button = tester.getSize(find.bySemanticsLabel('Complete Meditate'));
      expect(button.width, greaterThanOrEqualTo(44));
      expect(button.height, greaterThanOrEqualTo(44));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await scrollThrough(tester);
      expect(find.text('REST DAY'), findsNWidgets(2));
      expect(find.text('1× a week · done once this week'), findsOneWidget);
      expect(glyphOf('Journal'), PixelGlyph.list);
      expect(
        tester.widget<GameTile>(tileWith('Journal')).state,
        GameTileState.invite,
      );
      expectTooltipsOnIconButtons(tester);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('habit detail renders on a small phone ($theme)', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpApp(
        tester,
        location: Routes.habit(seeded['Push-up']!.uid),
        themeMode: mode,
      );

      expect(find.byType(HabitDetailScreen), findsOneWidget);
      expect(find.text('Done today'), findsOneWidget);
      expect(find.text('Level up to Lv 2'), findsOneWidget);
      expectTooltipsOnIconButtons(tester);

      await scrollThrough(tester);
      expect(find.text('The level path'), findsOneWidget);
      expect(find.text('If I travel, 10 squats.'), findsOneWidget);
      expectTooltipsOnIconButtons(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('habit editor renders on a small phone ($theme)', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpApp(
        tester,
        location: Routes.habitEdit(seeded['Journal']!.uid),
        themeMode: mode,
      );

      expect(find.byType(HabitEditorScreen), findsOneWidget);
      expect(find.text('Edit habit'), findsOneWidget);
      // Category chips carry their pixel icon; the chosen one says so.
      expect(
        find.descendant(
          of: find.byType(Wrap).first,
          matching: find.byType(PixelIcon),
        ),
        findsNWidgets(HabitCategory.values.length),
      );
      expect(
        tester.getSemantics(find.text('Organization')),
        isSemantics(label: 'Organization', isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.text('Fitness')),
        isSemantics(label: 'Fitness', isSelected: false),
      );
      expectTooltipsOnIconButtons(tester);

      await tester.tap(find.text('Per week'));
      await settle(tester);
      expect(find.byTooltip('More times a week'), findsOneWidget);
      expectTooltipsOnIconButtons(tester);

      // The target minutes are shown next to the slider's label.
      await scrollTo(tester, find.byType(Slider));
      expect(find.text('2 min'), findsOneWidget);

      await scrollThrough(tester);
      expectTooltipsOnIconButtons(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('checking off from the list updates the card; Undo takes the '
      'XP back', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.habits);
    final xp = app.core.totalXp;

    await scrollTo(tester, find.bySemanticsLabel('Complete Meditate'));
    await tester.tap(find.bySemanticsLabel('Complete Meditate'));
    await settle(tester);
    expect(find.bySemanticsLabel('Meditate, done today'), findsOneWidget);
    expect(
      tester.widget<GameTile>(tileWith('Meditate')).state,
      GameTileState.done,
    );
    expect(app.core.totalXp, xp + 10);
    expect(find.text('Meditate done for today'), findsOneWidget);
    await tester.drag(page, const Offset(0, 1000));
    await settle(tester);
    expect(find.text('3 of 3 done'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.bySemanticsLabel('Complete Meditate'), findsOneWidget);
    expect(app.core.totalXp, xp);

    await finish(tester);
    semantics.dispose();
  });

  testWidgets('the detail page completes, undoes and archives', (tester) async {
    final meditate = seeded['Meditate']!;
    await pumpApp(tester, location: Routes.habit(meditate.uid));
    final xp = app.core.totalXp;

    await tester.tap(find.text('Complete today'));
    await settle(tester);
    expect(find.text('Done today'), findsOneWidget);
    expect(app.core.totalXp, xp + 10);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Complete today'), findsOneWidget);
    expect(app.core.totalXp, xp);

    await tester.tap(find.byTooltip('More options'));
    await settle(tester);
    await tester.tap(find.text('Archive habit'));
    await settle(tester);
    expect(find.byType(HabitsScreen), findsOneWidget);
    expect(find.text('Meditate'), findsNothing);
    expect(find.text('Meditate archived'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(habits.habitByUid(meditate.uid), isNotNull);
    expect(find.text('Meditate'), findsOneWidget);

    await finish(tester);
  });

  testWidgets('dropping a level asks first', (tester) async {
    final read = seeded['Read 10 pages']!;
    await pumpApp(tester, location: Routes.habit(read.uid));

    await scrollTo(tester, find.text('Drop to Lv 1'));
    await tester.tap(find.text('Drop to Lv 1'));
    await settle(tester);
    expect(find.text('Drop to Level 1?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(habits.habitByUid(read.uid)!.level, 2);

    await tester.tap(find.text('Drop to Lv 1'));
    await settle(tester);
    await tester.tap(find.text('Drop a level'));
    await settle(tester);
    expect(habits.habitByUid(read.uid)!.level, 1);
  });

  testWidgets('a new habit is created from the editor', (tester) async {
    await pumpApp(tester, location: Routes.habits);
    await tester.tap(find.text('New habit'));
    await settle(tester);
    expect(find.byType(HabitEditorScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Floss');
    await tester.tap(find.text('Mindfulness'));
    await tester.tap(find.text('Weekdays'));
    await settle(tester);
    await scrollTo(tester, find.text('Create habit'));
    await tester.tap(find.text('Create habit'));
    await settle(tester);

    final floss = habits.habits.value.singleWhere((h) => h.name == 'Floss');
    expect(floss.category, HabitCategory.mindfulness);
    expect(floss.schedule, isA<WeekdaysSchedule>());
    expect(find.byType(HabitsScreen), findsOneWidget);
  });

  testWidgets('an unknown habit shows "not found"', (tester) async {
    await pumpApp(tester, location: Routes.habit('missing'));
    expect(find.text('Habit not found'), findsOneWidget);
    expect(find.byTooltip('More options'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
