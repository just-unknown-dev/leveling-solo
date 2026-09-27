import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/games/lantern/lantern_echo_screen.dart';
import 'package:leveling_solo/features/games/lantern/lantern_fallback.dart';
import 'package:leveling_solo/features/games/lantern/lantern_game.dart';
import 'package:leveling_solo/features/games/lantern/lantern_sim.dart';
import 'package:leveling_solo/features/pip/ui/pip_avatar.dart';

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

LanternEchoGame gameOf(WidgetTester tester) =>
    tester.widget<LanternEchoFallback>(find.byType(LanternEchoFallback)).game;

/// Opening the game settles for a while (the first playback may be over):
/// starts a fresh run, right at the beginning of round 1's playback.
Future<LanternEchoGame> freshRun(WidgetTester tester) async {
  final game = gameOf(tester)..restart(seed: 7);
  await tester.pump();
  expect(game.sim.phase, LanternPhase.watch);
  return game;
}

/// The button over [lantern].
Finder button(Lantern lantern) =>
    find.byKey(ValueKey('lantern_${lantern.name}'));

Lantern other(Lantern lantern) =>
    Lantern.values[(lantern.index + 1) % Lantern.values.length];

/// Pumps 50 ms frames until [done] (at most [seconds] of game time).
Future<void> until(
  WidgetTester tester,
  bool Function() done, {
  double seconds = 40,
}) async {
  for (var i = 0; i < seconds * 20 && !done(); i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(done(), isTrue, reason: 'timed out');
}

/// Waits for the player's turn, then taps the sequence back on the
/// lanterns' buttons.
Future<void> echoRound(WidgetTester tester) async {
  final game = gameOf(tester);
  await until(tester, () => game.sim.phase == LanternPhase.input);
  for (final lantern in game.sim.sequence) {
    await tester.tap(button(lantern));
    await tester.pump(const Duration(milliseconds: 30));
  }
}

/// Waits for the player's turn and taps a wrong lantern.
Future<void> missRound(WidgetTester tester) async {
  final game = gameOf(tester);
  await until(tester, () => game.sim.phase == LanternPhase.input);
  await tester.tap(button(other(game.sim.sequence.first)));
  await tester.pump();
}

/// Lets the in-memory database finish a write, then settles.
Future<void> letSave(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await settle(tester);
}

/// Echoes [rounds] rounds, then loses all three hearts and waits for the
/// results.
Future<void> playRun(WidgetTester tester, {int rounds = 3}) async {
  final game = gameOf(tester);
  for (var r = 0; r < rounds; r++) {
    await echoRound(tester);
  }
  for (var heart = 0; heart < 3; heart++) {
    await missRound(tester);
  }
  await until(tester, () => game.sim.isOver);
  // The sheet waits a moment after the finale.
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await letSave(tester);
}

void main() {
  late AppHarness app;
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('renders the HUD in ${mode.name} on a small phone', (
      tester,
    ) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.groveLantern, themeMode: mode);
      await freshRun(tester);

      expect(find.byType(LanternEchoScreen), findsOneWidget);
      expect(find.byType(LanternEchoFallback), findsOneWidget);
      expect(find.text('ROUND'), findsOneWidget);
      expect(find.text('1'), findsOneWidget, reason: 'the round');
      expect(find.text('WATCH'), findsOneWidget);
      expect(
        find.text('Watch the lanterns · then tap them in order'),
        findsOneWidget,
      );
      expect(find.byTooltip('Pause'), findsOneWidget);
      // Nothing is cut short, and the (two-line) hint stays off Pip.
      for (final text in ['ROUND', 'WATCH']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: text);
      }
      final pip = tester.getRect(
        find
            .descendant(
              of: find.byType(LanternEchoFallback),
              matching: find.byType(PipAvatar),
            )
            .first,
      );
      final hint = tester.getRect(
        find.text('Watch the lanterns · then tap them in order'),
      );
      expect(hint.overlaps(pip), isFalse);
      expect(hint.bottom, lessThanOrEqualTo(640));
      for (final b in tester.widgetList<IconButton>(find.byType(IconButton))) {
        expect(b.tooltip, isNotNull);
        expect(
          tester.getSize(find.byWidget(b)).height,
          greaterThanOrEqualTo(44),
        );
      }

      // Mid-run too: a round echoed, a mistake, lit lanterns.
      await echoRound(tester);
      await until(tester, () => gameOf(tester).sim.litMask != 0);
      await missRound(tester);
      await until(tester, () => gameOf(tester).sim.phase == LanternPhase.watch);
      expect(find.text('2'), findsOneWidget, reason: 'round 2');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the lanterns are big buttons that screen readers can play', (
    tester,
  ) async {
    usePhone(tester);
    final handle = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.groveLantern);
    final game = await freshRun(tester);

    for (final (lantern, name) in [
      (Lantern.leaf, 'Leaf'),
      (Lantern.moon, 'Moon'),
      (Lantern.star, 'Star'),
      (Lantern.drop, 'Drop'),
    ]) {
      final size = tester.getSize(button(lantern));
      expect(size.width, greaterThanOrEqualTo(96), reason: name);
      expect(size.height, greaterThanOrEqualTo(96), reason: name);
      final node = tester.getSemantics(button(lantern));
      expect(node.label, '$name lantern');
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    }
    // They do not overlap.
    final rects = [for (final l in Lantern.values) tester.getRect(button(l))];
    for (var i = 0; i < rects.length; i++) {
      for (var j = i + 1; j < rects.length; j++) {
        expect(rects[i].overlaps(rects[j]), isFalse);
      }
    }

    // A lit lantern says so.
    await until(tester, () => game.sim.litMask != 0);
    final lit = game.sim.sequence.first;
    await tester.pump();
    expect(tester.getSemantics(button(lit)).label, endsWith('lantern, lit'));
    expect(find.bySemanticsLabel('Watch: step 1 of 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Round 1'), findsOneWidget);
    expect(find.bySemanticsLabel('3 of 3 hearts left'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Lantern Echo')), findsOneWidget);

    // A screen reader's double tap plays the lantern too.
    await until(tester, () => game.sim.phase == LanternPhase.input);
    expect(find.bySemanticsLabel('Your turn: step 0 of 1'), findsOneWidget);
    tester.semantics.tap(
      find.semantics.byLabel('${lanternLabel(lit)} lantern'),
    );
    await tester.pump();
    expect(game.sim.score, 1);
    handle.dispose();
  });

  testWidgets('on Android, TalkBack hears the lanterns in a live region', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveLantern);
    final game = await freshRun(tester);
    final liveRegion = find.byWidgetPredicate(
      (w) => w is Semantics && (w.properties.liveRegion ?? false),
    );
    String spoken() =>
        (tester.widget<Semantics>(liveRegion).properties.label ?? '')
            .replaceAll('​', '');

    final first = game.sim.sequence.first;
    await until(tester, () => spoken() == lanternLabel(first));
    await until(tester, () => game.sim.phase == LanternPhase.input);
    expect(spoken(), 'Your turn');
    semantics.dispose();
  });

  testWidgets('screen readers hear the lanterns, their turn and mistakes', (
    tester,
  ) async {
    // iOS and the web get direct announcements; Android uses the live
    // region above.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final announced = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final map = message as Map<Object?, Object?>;
        if (map['type'] == 'announce') {
          announced.add(
            (map['data']! as Map<Object?, Object?>)['message']! as String,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveLantern);
    final game = await freshRun(tester);
    announced.clear();
    await echoRound(tester);
    final first = game.sim.sequence.single;
    expect(announced, [lanternLabel(first), 'Your turn']);

    await until(tester, () => game.sim.phase == LanternPhase.input);
    expect(announced.skip(2), [
      for (final l in game.sim.sequence) lanternLabel(l),
      'Your turn',
    ]);
    announced.clear();
    await missRound(tester);
    expect(announced, ['Not that one. Watch again.']);
    announced.clear();
    await until(tester, () => game.sim.phase == LanternPhase.input);
    expect(announced, [
      for (final l in game.sim.sequence) lanternLabel(l),
      'Your turn',
    ]);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('taps count only on the player’s turn', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveLantern);
    final game = await freshRun(tester);
    await until(tester, () => game.sim.litMask != 0);

    // While the lanterns play: a gentle nudge, nothing counts.
    await tester.tap(button(game.sim.sequence.first));
    await tester.pump();
    expect(game.sim.entered, 0);
    expect(game.sim.echoed, 0);
    expect(game.sim.hearts, 3);
    expect(game.waiting, isTrue);

    await until(tester, () => game.sim.phase == LanternPhase.input);
    expect(find.text('YOUR TURN'), findsOneWidget);
    await tester.tap(button(game.sim.sequence.first));
    await tester.pump();
    expect(game.sim.score, 1);
    expect(find.text('+1'), findsNothing, reason: 'painted, not a widget');
    // The hint goes once a round is echoed back.
    expect(
      find.text('Watch the lanterns · then tap them in order'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keys 1–4 and the arrows play the lanterns', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveLantern);
    final game = gameOf(tester);
    const keys = {
      Lantern.leaf: [LogicalKeyboardKey.digit1, LogicalKeyboardKey.arrowLeft],
      Lantern.moon: [LogicalKeyboardKey.digit2, LogicalKeyboardKey.arrowUp],
      Lantern.star: [LogicalKeyboardKey.digit3, LogicalKeyboardKey.arrowRight],
      Lantern.drop: [LogicalKeyboardKey.digit4, LogicalKeyboardKey.arrowDown],
    };
    for (var round = 0; round < 4; round++) {
      await until(tester, () => game.sim.phase == LanternPhase.input);
      for (final (i, lantern) in game.sim.sequence.indexed) {
        await tester.sendKeyEvent(keys[lantern]![(round + i) % 2]);
        await tester.pump();
      }
      expect(game.sim.score, round + 1);
    }
    expect(game.sim.hearts, 3);

    // Escape pauses.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(find.text('Paused'), findsOneWidget);
    expect(game.paused, isTrue);
  });

  testWidgets('pause, resume and start over', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveLantern);
    final game = gameOf(tester);
    await echoRound(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    expect(find.text('Paused'), findsOneWidget);
    expect(game.paused, isTrue);
    final clock = game.sim.clock;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(game.sim.clock, clock, reason: 'the lanterns wait while paused');
    game.tap(Lantern.leaf);
    expect(game.sim.clock, clock);
    await tester.tap(find.text('Resume'));
    await settle(tester);
    expect(find.text('Paused'), findsNothing);
    expect(game.paused, isFalse);
    await tester.pump(const Duration(milliseconds: 300));
    expect(game.sim.clock, greaterThan(clock));

    // Start over from the pause sheet.
    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    await tester.tap(find.text('Start over'));
    await settle(tester);
    expect(gameOf(tester).sim.round, 1);
    expect(gameOf(tester).sim.score, 0);
    expect(
      find.text('Watch the lanterns · then tap them in order'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a practice run ends with results and no motes', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveLantern);
    await playRun(tester, rounds: 3);

    final sim = gameOf(tester).sim;
    expect(sim.score, 3);
    expect(sim.endReason, LanternEndReason.hearts);
    expect(find.text('Out of hearts'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('LANTERNS'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    expect(find.text('Back to grove'), findsOneWidget);
    expect(
      find.text('Practice run. Finish a daily quest to earn a rewarded play.'),
      findsOneWidget,
    );
    expect(app.core.rewards.motes, 0);
    expect(app.core.rewards.playsUsedToday.value, 0);
    expect(tester.takeException(), isNull);

    // The best score stays on this device.
    expect(await app.core.kv.readInt(StorageKeys.lanternBest), 3);

    await tester.tap(find.text('Play again'));
    await settle(tester);
    expect(find.text('Out of hearts'), findsNothing);
    expect(gameOf(tester).sim.round, 1);
    expect(gameOf(tester).sim.score, 0);
    expect(gameOf(tester).sim.hearts, 3);
  });

  testWidgets('a rewarded run pays motes, never XP', (tester) async {
    app.core.dailyQuestsDone.value = 1;
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveLantern);
    final xp = app.core.xp.progress.value;
    await playRun(tester, rounds: 4);

    final sim = gameOf(tester).sim;
    final motes = app.core.rewards.policy.lanternMotes(sim.score);
    expect(sim.score, 4);
    expect(motes, 17);
    expect(find.text('+$motes motes for Pip’s grove'), findsOneWidget);
    expect(app.core.rewards.motes, greaterThanOrEqualTo(motes));
    expect(app.core.rewards.playsUsedToday.value, 1);
    final session = app.core.rewards.sessionsToday.value.single;
    expect(session.game, 'lantern');
    expect(session.score, 4);
    expect(session.motes, motes);
    expect(session.durationSeconds, sim.durationSeconds);
    expect(app.core.xp.progress.value, xp, reason: 'games never give XP');

    await tester.tap(find.text('Back to grove'));
    await settle(tester);
    expect(find.byType(LanternEchoScreen), findsNothing);
  });

  testWidgets('a lower score keeps the best', (tester) async {
    await tester.runAsync(
      () => app.core.kv.writeInt(StorageKeys.lanternBest, 12),
    );
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveLantern);
    await playRun(tester, rounds: 1);
    expect(find.text('12'), findsOneWidget, reason: 'best on the sheet');
    expect(find.text('New best!'), findsNothing);
    expect(await app.core.kv.readInt(StorageKeys.lanternBest), 12);
  });

  testWidgets('with reduced motion the lanterns play slower', (tester) async {
    usePhone(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, location: Routes.groveLantern);
    final game = gameOf(tester);
    expect(game.slowPlayback, isTrue);
    expect(game.sim.playbackScale, 1.2);
    await echoRound(tester);
    await missRound(tester);
    expect(game.pipHop(reduceMotion: true), 0);
    expect(game.sway(Lantern.leaf, reduceMotion: true), 0);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });
}

/// The English name of [lantern].
String lanternLabel(Lantern lantern) => switch (lantern) {
  Lantern.leaf => 'Leaf',
  Lantern.moon => 'Moon',
  Lantern.star => 'Star',
  Lantern.drop => 'Drop',
};
