import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_fallback.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_screen.dart';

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

void main() {
  late AppHarness app;
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('renders the HUD in ${mode.name} on a small phone', (
      tester,
    ) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.groveHop, themeMode: mode);

      expect(find.byType(PipHopScreen), findsOneWidget);
      expect(find.byType(PipHopFallback), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      expect(find.text('Tap to hop · hold for a higher jump'), findsOneWidget);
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
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a tap starts the run and the clock', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveHop);
    await play(tester, 2);
    expect(find.text('1:00'), findsOneWidget, reason: 'waits for a tap');

    await tester.tap(find.byType(PipHopFallback));
    await play(tester, 2.5);
    expect(find.text('1:00'), findsNothing);
    expect(find.textContaining('0:5'), findsOneWidget);
  });

  testWidgets('pause and resume', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveHop);
    await tester.tap(find.byType(PipHopFallback));
    await play(tester, 0.5);
    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    expect(find.text('Paused'), findsOneWidget);
    final shown = tester
        .widgetList<Text>(find.textContaining(':'))
        .map((t) => t.data)
        .toList();
    await play(tester, 3);
    expect(
      tester.widgetList<Text>(find.textContaining(':')).map((t) => t.data),
      shown,
      reason: 'the clock stops while paused',
    );
    await tester.tap(find.text('Resume'));
    await settle(tester);
    expect(find.text('Paused'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a practice run ends with results and no motes', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveHop);
    await tester.tap(find.byType(PipHopFallback));
    // Never hop again: Pip falls in three times.
    await play(tester, 16);
    await letSave(tester);

    expect(find.text('Out of hearts'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    expect(find.text('Back to grove'), findsOneWidget);
    expect(
      find.text('Practice run. Finish a daily quest to earn a rewarded play.'),
      findsOneWidget,
    );
    expect(app.core.rewards.motes, 0);
    expect(
      await app.core.kv.readInt(StorageKeys.hopBest),
      anyOf(isNull, greaterThanOrEqualTo(0)),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Play again'));
    await settle(tester);
    expect(find.text('Out of hearts'), findsNothing);
    expect(find.text('1:00'), findsOneWidget);
  });

  testWidgets('a rewarded run pays motes', (tester) async {
    app.core.dailyQuestsDone.value = 1;
    usePhone(tester);
    await pumpApp(tester, location: Routes.groveHop);
    await tester.tap(find.byType(PipHopFallback));
    await play(tester, 16);
    await letSave(tester);

    // The pond is random: a run pays the base 5 motes plus its score
    // (achievements may add more to the balance).
    expect(
      find.textContaining(RegExp(r'^\+\d+ motes for Pip’s grove$')),
      findsOneWidget,
    );
    expect(app.core.rewards.motes, greaterThanOrEqualTo(5));
    expect(app.core.rewards.playsUsedToday.value, 1);

    await tester.tap(find.text('Back to grove'));
    await settle(tester);
    expect(find.byType(PipHopScreen), findsNothing);
  });
}
