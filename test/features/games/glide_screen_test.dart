import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/games/glide/glide_fallback.dart';
import 'package:leveling_solo/features/games/glide/glide_game.dart';
import 'package:leveling_solo/features/games/glide/glide_sim.dart';
import 'package:leveling_solo/features/games/glide/leaf_glide_screen.dart';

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

/// Pumps [seconds] of game time in 100 ms frames.
Future<void> play(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Lets the in-memory database finish a write, then settles.
Future<void> letSave(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await settle(tester);
}

LeafGlideGame gameOf(WidgetTester tester) =>
    tester.widget<LeafGlideFallback>(find.byType(LeafGlideFallback)).game;

/// A steady player: taps when the leaf sinks below the middle of the next
/// gap.
void steer(LeafGlideGame game) {
  final sim = game.sim;
  BranchPair? next;
  for (final p in sim.pairs) {
    if (p.x + 10 > sim.distance - 16) {
      next = p;
      break;
    }
  }
  final target = next == null ? 120.0 : sim.riderLineFor(next);
  if (sim.y > target && sim.vy > -20) game.tap();
}

/// Plays a whole run (to time up or out of hearts) in 50 ms frames, then
/// waits for the results.
Future<void> playRun(WidgetTester tester, {bool steady = true}) async {
  final game = gameOf(tester);
  await tester.tap(find.byType(LeafGlideFallback));
  for (var i = 0; i < 1400 && !game.sim.isOver; i++) {
    if (steady) steer(game);
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(game.sim.isOver, isTrue);
  // The sheet waits a moment after the end.
  await play(tester, 0.6);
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
      await pumpApp(tester, location: Routes.groveGlide, themeMode: mode);

      expect(find.byType(LeafGlideScreen), findsOneWidget);
      expect(find.byType(LeafGlideFallback), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('0'), findsOneWidget, reason: 'the score');
      expect(
        find.text('Tap to float · glide through the gaps'),
        findsOneWidget,
      );
      expect(find.byTooltip('Pause'), findsOneWidget);
      for (final button in tester.widgetList<IconButton>(
        find.byType(IconButton),
      )) {
        expect(button.tooltip, isNotNull);
        expect(
          tester.getSize(find.byWidget(button)).height,
          greaterThanOrEqualTo(44),
        );
      }

      // Mid-run too: branches, dew, gusts and a hit or two.
      final game = gameOf(tester);
      await tester.tap(find.byType(LeafGlideFallback));
      for (var i = 0; i < 60; i++) {
        steer(game);
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(game.sim.pairs, isNotEmpty);
      await play(tester, 4);
      expect(game.sim.hits, greaterThan(0), reason: 'left to fall');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('screen readers hear the score, timer and hearts', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.groveGlide);
    expect(find.bySemanticsLabel('60 seconds left'), findsOneWidget);
    expect(find.bySemanticsLabel('Score: 0 points'), findsOneWidget);
    expect(find.bySemanticsLabel('3 of 3 hearts left'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Leaf Glide')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a tap starts the run and the clock', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveGlide);
    await play(tester, 2);
    expect(find.text('1:00'), findsOneWidget, reason: 'waits for a tap');
    final game = gameOf(tester);
    expect(game.sim.phase, GlidePhase.ready);

    await tester.tap(find.byType(LeafGlideFallback));
    await tester.pump();
    expect(game.sim.taps, 1);
    await play(tester, 2.5);
    expect(find.text('1:00'), findsNothing);
    expect(find.textContaining('0:5'), findsOneWidget);
  });

  testWidgets('Space and the Up arrow lift the leaf', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveGlide);
    final game = gameOf(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(game.sim.started, isTrue);
    expect(game.sim.taps, 1);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(game.sim.taps, 2);
    expect(game.sim.vy, -game.config.lift);
  });

  testWidgets('the hint hides after the first gap', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveGlide);
    final game = gameOf(tester);
    const hint = 'Tap to float · glide through the gaps';
    await tester.tap(find.byType(LeafGlideFallback));
    for (var i = 0; i < 200 && !game.passedAny; i++) {
      steer(game);
      await tester.pump(const Duration(milliseconds: 50));
      if (!game.passedAny) expect(find.text(hint), findsOneWidget);
    }
    await tester.pump();
    expect(game.passedAny, isTrue);
    expect(find.text(hint), findsNothing);
    expect(find.text('${game.sim.score}'), findsOneWidget);
  });

  testWidgets('pause and resume', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveGlide);
    await tester.tap(find.byType(LeafGlideFallback));
    await play(tester, 0.5);
    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    expect(find.text('Paused'), findsOneWidget);
    final game = gameOf(tester);
    expect(game.paused, isTrue);
    final clock = game.sim.clock;
    final taps = game.sim.taps;
    await play(tester, 3);
    expect(game.sim.clock, clock, reason: 'the run stops while paused');
    game.tap();
    expect(game.sim.taps, taps, reason: 'no gusts while paused');
    await tester.tap(find.text('Resume'));
    await settle(tester);
    expect(find.text('Paused'), findsNothing);
    expect(game.paused, isFalse);
    await play(tester, 0.5);
    expect(game.sim.clock, greaterThan(clock));

    // Start over from the pause sheet.
    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    await tester.tap(find.text('Start over'));
    await settle(tester);
    expect(game.sim.phase, GlidePhase.ready);
    expect(find.text('1:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a practice run ends with results and no motes', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveGlide);
    await playRun(tester);

    final sim = gameOf(tester).sim;
    expect(
      find.text(
        sim.endReason == GlideEndReason.time ? 'Time’s up!' : 'Out of hearts',
      ),
      findsOneWidget,
    );
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('GAPS'), findsOneWidget);
    expect(find.text('DEW'), findsOneWidget);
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
    final score = sim.score;
    expect(score, greaterThan(0));
    expect(await app.core.kv.readInt(StorageKeys.glideBest), score);

    await tester.tap(find.text('Play again'));
    await settle(tester);
    expect(find.text('Time’s up!'), findsNothing);
    expect(find.text('1:00'), findsOneWidget);
    expect(gameOf(tester).sim.phase, GlidePhase.ready);
  });

  testWidgets('a rewarded run pays motes, never XP', (tester) async {
    app.core.dailyQuestsDone.value = 1;
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveGlide);
    final xp = app.core.xp.progress.value;
    await playRun(tester);

    final sim = gameOf(tester).sim;
    final motes = app.core.rewards.policy.glideMotes(sim.score);
    expect(find.text('+$motes motes for Pip’s grove'), findsOneWidget);
    expect(app.core.rewards.motes, greaterThanOrEqualTo(motes));
    expect(app.core.rewards.playsUsedToday.value, 1);
    final session = app.core.rewards.sessionsToday.value.single;
    expect(session.game, 'glide');
    expect(session.score, sim.score);
    expect(session.durationSeconds, sim.durationSeconds);
    expect(app.core.xp.progress.value, xp, reason: 'games never give XP');

    await tester.tap(find.text('Back to grove'));
    await settle(tester);
    expect(find.byType(LeafGlideScreen), findsNothing);
  });

  testWidgets('out of hearts: the sheet says so', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveGlide);
    // Never tapping again: the leaf keeps landing in the grass.
    await playRun(tester, steady: false);
    final sim = gameOf(tester).sim;
    expect(sim.endReason, GlideEndReason.hearts);
    expect(find.text('Out of hearts'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a lower score keeps the best', (tester) async {
    await tester.runAsync(
      () => app.core.kv.writeInt(StorageKeys.glideBest, 9999),
    );
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveGlide);
    await playRun(tester);
    expect(find.text('9999'), findsOneWidget, reason: 'best on the sheet');
    expect(find.text('New best!'), findsNothing);
    expect(await app.core.kv.readInt(StorageKeys.glideBest), 9999);
  });

  testWidgets('with reduced motion the world scrolls slower', (tester) async {
    usePhone(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, location: Routes.groveGlide);
    final game = gameOf(tester);
    expect(game.slowScroll, isTrue);
    expect(game.sim.speedScale, 0.85);
    await tester.tap(find.byType(LeafGlideFallback));
    await play(tester, 4);
    expect(game.sim.hits, greaterThan(0));
    expect(game.shake(reduceMotion: true), Offset.zero);
    expect(tester.takeException(), isNull);
  });
}
