import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/games/firefly/firefly_catch_screen.dart';
import 'package:leveling_solo/features/games/firefly/firefly_fallback.dart';
import 'package:leveling_solo/features/games/firefly/firefly_game.dart';
import 'package:leveling_solo/features/games/firefly/firefly_sim.dart';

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

FireflyGame gameOf(WidgetTester tester) =>
    tester.widget<FireflyFallback>(find.byType(FireflyFallback)).game;

/// Plays a whole run (60 s and the finale) in 100 ms frames, aiming Pip at
/// the lowest firefly so the jar fills.
Future<void> playRun(WidgetTester tester) async {
  final game = gameOf(tester);
  final c = game.config;
  await tester.tap(find.byType(FireflyFallback));
  for (var i = 0; i < 700 && !game.sim.isOver; i++) {
    FallingThing? next;
    for (final t in game.sim.things) {
      if (t.state != FallingState.falling || t.kind == FireflyKind.puff) {
        continue;
      }
      if (next == null || t.y > next.y) next = t;
    }
    if (next != null) {
      game.sim.setTarget(
        next.x - (c.jarOffset + c.jarHalfWidth - c.bodyHalfWidth) / 2,
      );
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(game.sim.isOver, isTrue);
  // The sheet waits a moment after the finale.
  await play(tester, 0.5);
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
      await pumpApp(tester, location: Routes.groveFirefly, themeMode: mode);

      expect(find.byType(FireflyCatchScreen), findsOneWidget);
      expect(find.byType(FireflyFallback), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('GLOW'), findsOneWidget);
      expect(find.text('×2 at 5'), findsOneWidget);
      expect(
        find.text('Drag to move Pip · catch the fireflies'),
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

      // Mid-run too: things falling, the jar and the glow meter.
      await tester.tap(find.byType(FireflyFallback));
      await play(tester, 3);
      expect(gameOf(tester).sim.things, isNotEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('screen readers hear the timer, jar and glow', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.groveFirefly);
    expect(find.bySemanticsLabel('60 seconds left'), findsOneWidget);
    expect(find.bySemanticsLabel('0 fireflies in the jar'), findsOneWidget);
    expect(find.bySemanticsLabel('Glow streak: 0 of 5'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Firefly Catch')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a tap starts the run and the clock', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveFirefly);
    await play(tester, 2);
    expect(find.text('1:00'), findsOneWidget, reason: 'waits for a touch');
    expect(gameOf(tester).sim.phase, FireflyPhase.ready);

    await tester.tap(find.byType(FireflyFallback));
    await play(tester, 2.5);
    expect(find.text('1:00'), findsNothing);
    expect(find.textContaining('0:5'), findsOneWidget);
  });

  testWidgets('dragging moves Pip toward the finger', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveFirefly);
    final game = gameOf(tester);
    final start = game.sim.pipX;
    final gesture = await tester.startGesture(const Offset(180, 400));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(const Offset(20, 400));
    await play(tester, 2);
    await gesture.up();
    expect(game.sim.started, isTrue);
    expect(game.sim.pipX, lessThan(start - 40));

    // A quick tap on the right half steps Pip right.
    final before = game.sim.pipX;
    await tester.tapAt(const Offset(300, 300));
    await play(tester, 1);
    expect(game.sim.pipX, greaterThan(before + 10));
  });

  testWidgets('pause and resume', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveFirefly);
    await tester.tap(find.byType(FireflyFallback));
    await play(tester, 0.5);
    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    expect(find.text('Paused'), findsOneWidget);
    final game = gameOf(tester);
    expect(game.paused, isTrue);
    final clock = game.sim.clock;
    final shown = tester
        .widgetList<Text>(find.textContaining(':'))
        .map((t) => t.data)
        .toList();
    await play(tester, 3);
    expect(game.sim.clock, clock, reason: 'the run stops while paused');
    expect(
      tester.widgetList<Text>(find.textContaining(':')).map((t) => t.data),
      shown,
    );
    await tester.tap(find.text('Resume'));
    await settle(tester);
    expect(find.text('Paused'), findsNothing);
    expect(game.paused, isFalse);
    await play(tester, 0.5);
    expect(game.sim.clock, greaterThan(clock));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a practice run ends with results and no motes', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveFirefly);
    await playRun(tester);

    expect(find.text('Time’s up!'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('FIREFLIES'), findsOneWidget);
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
    final score = gameOf(tester).sim.score;
    expect(score, greaterThan(0));
    expect(await app.core.kv.readInt(StorageKeys.fireflyBest), score);

    await tester.tap(find.text('Play again'));
    await settle(tester);
    expect(find.text('Time’s up!'), findsNothing);
    expect(find.text('1:00'), findsOneWidget);
    expect(gameOf(tester).sim.phase, FireflyPhase.ready);
  });

  testWidgets('a rewarded run pays motes', (tester) async {
    app.core.dailyQuestsDone.value = 1;
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveFirefly);
    await playRun(tester);

    final score = gameOf(tester).sim.score;
    final motes = app.core.rewards.policy.fireflyMotes(score);
    expect(find.text('+$motes motes for Pip’s grove'), findsOneWidget);
    expect(app.core.rewards.motes, greaterThanOrEqualTo(motes));
    expect(app.core.rewards.playsUsedToday.value, 1);
    final session = app.core.rewards.sessionsToday.value.single;
    expect(session.game, 'firefly');
    expect(session.score, score);
    expect(session.durationSeconds, 60);

    await tester.tap(find.text('Back to grove'));
    await settle(tester);
    expect(find.byType(FireflyCatchScreen), findsNothing);
  });

  testWidgets('a lower score keeps the best', (tester) async {
    await tester.runAsync(
      () => app.core.kv.writeInt(StorageKeys.fireflyBest, 9999),
    );
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveFirefly);
    await playRun(tester);
    expect(find.text('9999'), findsOneWidget, reason: 'best on the sheet');
    expect(find.text('New best!'), findsNothing);
    expect(await app.core.kv.readInt(StorageKeys.fireflyBest), 9999);
  });

  testWidgets('with reduced motion things fall slower', (tester) async {
    usePhone(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, location: Routes.groveFirefly);
    final game = gameOf(tester);
    expect(game.slowFalls, isTrue);
    expect(game.sim.fallScale, 0.8);
    await tester.tap(find.byType(FireflyFallback));
    await play(tester, 2);
    expect(tester.takeException(), isNull);
  });
}
