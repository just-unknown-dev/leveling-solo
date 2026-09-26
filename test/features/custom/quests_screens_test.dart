import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/custom/data/quest.dart';
import 'package:leveling_solo/features/custom/ui/quest_editor_screen.dart';
import 'package:leveling_solo/features/pip/ui/pip_avatar.dart';
import 'package:leveling_solo/shared/widgets/game_tile.dart';
import 'package:leveling_solo/shared/widgets/pixel_art.dart';

import '../../support/app_harness.dart';

/// A small phone with large text: 360×640 logical pixels at 1.3× text.
void useSmallPhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Every icon-only button on screen says what it does.
void expectTooltips(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotNull, reason: '$button');
  }
  for (final menu in tester.widgetList<PopupMenuButton<Object?>>(
    find.byWidgetPredicate((w) => w is PopupMenuButton),
  )) {
    expect(menu.tooltip, isNotNull, reason: '$menu');
  }
}

/// Scrolls the page until [finder] is fully in view.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    // The page's list, not the scrollables inside its text fields.
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(finder);
  await settle(tester);
}

/// Lets database work started by a tap finish, then settles the frames.
Future<void> finishWork(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await settle(tester);
  }
}

const themes = {'Night': ThemeMode.dark, 'Day': ThemeMode.light};

/// The tile that [text] sits in.
GameTile tileOf(WidgetTester tester, String text) => tester.widget<GameTile>(
  find.ancestor(of: find.text(text), matching: find.byType(GameTile)).first,
);

void main() {
  late AppHarness app;

  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  Future<Quest> seedQuest(
    List<String> milestones, {
    int done = 0,
    String title = 'Learn guitar',
  }) async {
    final custom = app.core.custom;
    await custom.addQuest(
      title: title,
      description: 'Play a whole song for friends',
      milestones: milestones,
    );
    final quest = custom.activeQuests.value.firstWhere((q) => q.title == title);
    for (final milestone in custom.currentMilestones(quest).take(done)) {
      await custom.toggleMilestone(milestone);
    }
    return custom.questByUid(quest.uid)!;
  }

  for (final MapEntry(key: name, value: mode) in themes.entries) {
    group(name, () {
      testWidgets('an empty list shows Pip and starter quests', (tester) async {
        useSmallPhone(tester);
        await pumpApp(tester, location: Routes.quests, themeMode: mode);

        expect(find.text('QUESTLINE'), findsOneWidget);
        expect(find.byType(PipAvatar), findsOneWidget);
        expect(
          find.textContaining('Quests are big goals split into small steps'),
          findsOneWidget,
        );
        expect(find.text('New quest'), findsNothing);
        for (final title in [
          'Run a 10K',
          'Read 12 books this year',
          'Build a 3-month emergency fund',
        ]) {
          await scrollTo(tester, find.text(title));
          expect(find.text(title), findsOneWidget);
        }
        expect(find.text('5 levels · starts with 3 steps'), findsWidgets);
        expect(
          tileOf(tester, 'Read 12 books this year').state,
          GameTileState.plain,
        );
        await scrollTo(tester, find.text('Create your own quest'));
        expect(
          tileOf(tester, 'Create your own quest').state,
          GameTileState.invite,
        );
        expectTooltips(tester);
        expect(tester.takeException(), isNull);
      });

      testWidgets('quest cards show level and milestone progress', (
        tester,
      ) async {
        late Quest archived;
        await tester.runAsync(() async {
          await seedQuest(['Chords', 'Strumming', 'A song'], done: 1);
          await seedQuest(['Stretch'], done: 1, title: 'Touch my toes');
          archived = await seedQuest(['Old'], title: 'Juggle');
          await app.core.custom.archiveQuest(archived);
        });
        useSmallPhone(tester);
        await pumpApp(tester, location: Routes.quests, themeMode: mode);

        expect(find.text('New quest'), findsOneWidget);
        expect(find.byType(PipAvatar), findsNothing);
        expect(find.text('Learn guitar'), findsOneWidget);
        expect(find.text('Lv 1/5'), findsWidgets);
        expect(find.text('1/3 milestones'), findsOneWidget);
        expect(find.text('Ready to level up'), findsOneWidget);
        // Ready to level up: lifted. Still going: plain. Archived: quiet.
        expect(tileOf(tester, 'Touch my toes').state, GameTileState.active);
        expect(tileOf(tester, 'Learn guitar').state, GameTileState.plain);
        final flag = tester.widget<AreaIconTile>(
          find.descendant(
            of: find.ancestor(
              of: find.text('Learn guitar'),
              matching: find.byType(GameTile),
            ),
            matching: find.byType(AreaIconTile),
          ),
        );
        expect(flag.glyph, PixelGlyph.flag);
        await scrollTo(tester, find.text('Juggle'));
        expect(find.text('ARCHIVED'), findsOneWidget);
        expect(tileOf(tester, 'Juggle').state, GameTileState.done);
        expectTooltips(tester);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the quest page levels up once every milestone is done', (
        tester,
      ) async {
        late Quest quest;
        await tester.runAsync(() async {
          quest = await seedQuest(['Chords', 'Strumming'], done: 1);
        });
        useSmallPhone(tester);
        await pumpApp(
          tester,
          location: Routes.quest(quest.uid),
          themeMode: mode,
        );

        FilledButton levelUp() => tester.widget<FilledButton>(
          find.ancestor(
            of: find.text('Level up'),
            matching: find.byWidgetPredicate((w) => w is FilledButton),
          ),
        );
        expect(find.text('Learn guitar'), findsOneWidget);
        expect(levelUp().onPressed, isNull);

        await scrollTo(tester, find.text('Strumming'));
        // Done: quiet. The first open milestone: lifted, as the next step.
        expect(tileOf(tester, 'Chords').state, GameTileState.done);
        expect(tileOf(tester, 'Strumming').state, GameTileState.active);
        final open = find.byType(GameCheckButton).last;
        expect(tester.getSize(open).shortestSide, greaterThanOrEqualTo(44));
        expect(
          tester.getSemantics(open),
          isSemantics(
            label: 'Strumming',
            hasCheckedState: true,
            isChecked: false,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.byType(GameCheckButton).first),
          isSemantics(label: 'Chords', hasCheckedState: true, isChecked: true),
        );

        await tester.tap(open);
        await finishWork(tester);
        expect(levelUp().onPressed, isNotNull);
        expect(app.core.totalXp, 20);
        expect(tileOf(tester, 'Strumming').state, GameTileState.done);

        // Tapping the title toggles too, and can be taken back.
        await tester.tap(find.text('Strumming'));
        await finishWork(tester);
        expect(levelUp().onPressed, isNull);
        expect(app.core.totalXp, 10);

        expectTooltips(tester);
        expect(tester.takeException(), isNull);
      });

      testWidgets('deleting a quest from its menu can be undone', (
        tester,
      ) async {
        late Quest quest;
        await tester.runAsync(() async {
          quest = await seedQuest(['Chords'], done: 1);
        });
        useSmallPhone(tester);
        await pumpApp(
          tester,
          location: Routes.quest(quest.uid),
          themeMode: mode,
        );

        await tester.tap(find.byTooltip('Quest options'));
        await settle(tester);
        expect(find.text('Archive quest'), findsOneWidget);
        await tester.tap(find.text('Delete quest'));
        await settle(tester);
        await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
        await finishWork(tester);

        expect(app.core.custom.questByUid(quest.uid), isNull);
        expect(app.core.totalXp, 0);
        expect(find.text('Quest deleted'), findsOneWidget);

        await tester.tap(find.text('Undo'));
        await finishWork(tester);
        expect(app.core.custom.questByUid(quest.uid), isNotNull);
        expect(app.core.totalXp, 10);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the editor adds and removes milestone fields', (
        tester,
      ) async {
        useSmallPhone(tester);
        await pumpApp(tester, location: Routes.questNew, themeMode: mode);

        Finder fieldLabelled(String label) =>
            find.widgetWithText(TextFormField, label);
        expect(fieldLabelled('Milestone 3'), findsOneWidget);
        expect(fieldLabelled('Milestone 4'), findsNothing);

        final add = find.widgetWithText(TextButton, 'Add milestone');
        await scrollTo(tester, add);
        await tester.tap(add);
        await settle(tester);
        await scrollTo(tester, fieldLabelled('Milestone 4'));
        expect(fieldLabelled('Milestone 4'), findsOneWidget);

        await tester.tap(find.byTooltip('Remove milestone 4'));
        await settle(tester);
        expect(fieldLabelled('Milestone 4'), findsNothing);

        // Up to ten fields; then the add button makes way for a hint.
        for (var i = 4; i <= 10; i++) {
          await scrollTo(tester, add);
          await tester.tap(add);
          await settle(tester);
        }
        await scrollTo(tester, find.text('Up to 10 milestones per level.'));
        expect(add, findsNothing);

        // Down to one field, which cannot be removed.
        for (var i = 10; i > 1; i--) {
          final remove = find.byTooltip('Remove milestone $i');
          await scrollTo(tester, remove);
          await tester.tap(remove);
          await settle(tester);
        }
        await scrollTo(tester, find.byTooltip('Remove milestone 1'));
        final last = tester.widget<IconButton>(
          find.ancestor(
            of: find.byIcon(Icons.remove_circle_outline_rounded),
            matching: find.byType(IconButton),
          ),
        );
        expect(last.onPressed, isNull);

        // Nothing typed: the title and a milestone are required.
        final create = find.widgetWithText(FilledButton, 'Create quest');
        await scrollTo(tester, create);
        await tester.tap(create);
        await settle(tester);
        expect(find.text('Add at least one milestone'), findsOneWidget);

        expectTooltips(tester);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('a starter quest opens the editor prefilled and saves', (
    tester,
  ) async {
    useSmallPhone(tester);
    await pumpApp(tester, location: Routes.quests);

    await scrollTo(tester, find.text('Read 12 books this year'));
    await tester.tap(find.text('Read 12 books this year'));
    await settle(tester);

    expect(find.byType(QuestEditorScreen), findsOneWidget);
    // Fields below the fold count too.
    String textOf(String label) => tester
        .widget<TextFormField>(
          find.ancestor(
            of: find.text(label, skipOffstage: false),
            matching: find.byType(TextFormField, skipOffstage: false),
          ),
        )
        .controller!
        .text;
    expect(textOf('Quest title'), 'Read 12 books this year');
    expect(textOf('Milestone 1'), 'Choose your first book');
    expect(textOf('Milestone 3'), 'Finish your first book');

    final create = find.widgetWithText(FilledButton, 'Create quest');
    await scrollTo(tester, create);
    await tester.tap(create);
    await finishWork(tester);

    final quest = app.core.custom.activeQuests.value.single;
    expect(quest.title, 'Read 12 books this year');
    expect(app.core.custom.currentMilestones(quest), hasLength(3));
    expect(find.text('0/3 milestones'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Create your own quest" opens an empty editor', (tester) async {
    await pumpApp(tester, location: Routes.quests);
    await scrollTo(tester, find.text('Create your own quest'));
    await tester.tap(find.text('Create your own quest'));
    await settle(tester);

    final title = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Quest title'),
    );
    expect(title.controller!.text, isEmpty);
  });
}
