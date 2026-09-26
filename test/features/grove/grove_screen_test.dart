import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_screen.dart';
import 'package:leveling_solo/features/grove/grove_screen.dart';
import 'package:leveling_solo/features/grove/widgets/grove_fallback.dart';
import 'package:leveling_solo/features/rewards/data/game_session.dart';
import 'package:leveling_solo/features/rewards/state/rewards_controller.dart';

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

void expectTooltipsAndTargets(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotNull);
  }
  for (final label in ['Pip Hop', 'Breathe', 'Weekly Boss', 'Shop']) {
    final target = find.ancestor(
      of: find.text(label),
      matching: find.byType(InkWell),
    );
    expect(target, findsOneWidget, reason: label);
    expect(tester.getSize(target).height, greaterThanOrEqualTo(44));
  }
}

void main() {
  late AppHarness app;
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('renders the grove in ${mode.name} on a small phone', (
      tester,
    ) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.grove, themeMode: mode);

      expect(find.byType(GroveScreen), findsOneWidget);
      expect(find.byType(GroveFallback), findsOneWidget);
      expect(find.text('PIP’S GROVE'), findsOneWidget);
      expect(find.text('Take a break'), findsOneWidget);
      expect(find.text('Rewarded plays today'), findsOneWidget);
      expect(find.text('0 of 3'), findsOneWidget);
      expect(
        find.text(
          'Each daily quest you finish earns a play. Games give motes for '
          'Pip’s grove, never XP.',
        ),
        findsOneWidget,
      );
      expectTooltipsAndTargets(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows plays left, motes and owned decorations', (tester) async {
    final h = app.core;
    await tester.runAsync(() async {
      h.dailyQuestsDone.value = 3;
      for (var i = 0; i < 3; i++) {
        await h.rewards.recordPlay(
          game: GameSession.hop,
          score: 100,
          durationSeconds: 60,
        );
      }
      // 3 × 30 motes buys the stone path (90).
      expect(await h.rewards.purchase(ShopItemId.stonePath), PurchaseResult.ok);
      await h.rewards.load();
    });

    usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    expect(find.text('0 of 3'), findsOneWidget, reason: 'all three used');
    final fallback = tester.widget<GroveFallback>(find.byType(GroveFallback));
    expect(fallback.decorations, [ShopItemId.stonePath]);
    expect(tester.takeException(), isNull);

    await tester.runAsync(
      () => h.rewards.setDecorationHidden(ShopItemId.stonePath, true),
    );
    await settle(tester);
    expect(
      tester.widget<GroveFallback>(find.byType(GroveFallback)).decorations,
      isEmpty,
    );
  });

  testWidgets('the plays panel counts unlocked plays', (tester) async {
    app.core.dailyQuestsDone.value = 2;
    usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    expect(find.text('2 of 3'), findsOneWidget);
  });

  testWidgets('screen readers hear the scene, plays and motes', (tester) async {
    final handle = tester.ensureSemantics();
    app.core.dailyQuestsDone.value = 1;
    await pumpApp(tester, location: Routes.grove);
    expect(
      find.bySemanticsLabel(RegExp('^Pip’s grove: a pond')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Rewarded plays left today: 1 of 3. Used today: 0.',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('0 motes'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the pond hotspot opens Pip Hop', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    await tester.tap(find.text('Pip Hop'));
    await settle(tester);
    expect(find.byType(PipHopScreen), findsOneWidget);
  });
}
