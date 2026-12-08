import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/games/firefly/firefly_catch_screen.dart';
import 'package:leveling_solo/features/games/glide/leaf_glide_screen.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_screen.dart';
import 'package:leveling_solo/features/games/lantern/lantern_echo_screen.dart';
import 'package:leveling_solo/features/grove/grove_screen.dart';
import 'package:leveling_solo/features/grove/widgets/grove_fallback.dart';
import 'package:leveling_solo/features/grove/widgets/grove_hotspots.dart';
import 'package:leveling_solo/features/rewards/data/game_session.dart';
import 'package:leveling_solo/features/rewards/state/rewards_controller.dart';
import 'package:leveling_solo/features/shop/shop_screen.dart';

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

const _hotspots = [
  'Pip Hop',
  'Breathe',
  'Weekly Boss',
  'Firefly Catch',
  'Leaf Glide',
  'Lantern Echo',
];

/// The scene's button labelled [label] (wide windows also list the games
/// beside the scene).
Finder _hotspot(String label) =>
    find.descendant(of: find.byType(GroveHotspots), matching: find.text(label));

void expectTooltipsAndTargets(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotNull);
  }
  for (final label in _hotspots) {
    final target = find.ancestor(
      of: find.text(label),
      matching: find.byType(InkWell),
    );
    expect(target, findsOneWidget, reason: label);
    expect(tester.getSize(target).height, greaterThanOrEqualTo(44));
  }
  // The Shop is a header button, not a scene hotspot.
  expect(find.byTooltip('Shop'), findsOneWidget);
  expect(tester.getSize(find.byTooltip('Shop')).height, 44);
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

  testWidgets('the meadow hotspot opens Firefly Catch', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    await tester.tap(find.text('Firefly Catch'));
    await settle(tester);
    expect(find.byType(FireflyCatchScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    await tester.tap(find.text('Back to grove'));
    await settle(tester);
    expect(find.byType(GroveScreen), findsOneWidget);
  });

  testWidgets('the sky hotspot opens Leaf Glide', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    await tester.tap(find.text('Leaf Glide'));
    await settle(tester);
    expect(find.byType(LeafGlideScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    await tester.tap(find.text('Back to grove'));
    await settle(tester);
    expect(find.byType(GroveScreen), findsOneWidget);
  });

  testWidgets('the high sky hotspot opens Lantern Echo', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    await tester.tap(find.text('Lantern Echo'));
    await settle(tester);
    expect(find.byType(LanternEchoScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Pause'));
    await settle(tester);
    await tester.tap(find.text('Back to grove'));
    await settle(tester);
    expect(find.byType(GroveScreen), findsOneWidget);
  });

  testWidgets('phones show the games only in the scene', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    expect(find.byType(GroveGameList), findsNothing);
  });

  testWidgets('wide windows list the games beside the scene', (tester) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, location: Routes.grove);

    final list = find.byType(GroveGameList);
    expect(list, findsOneWidget);
    final scene = tester.getRect(find.byType(GroveFallback));
    expect(tester.getRect(list).right, lessThan(scene.left));
    for (final label in _hotspots) {
      expect(
        find.descendant(of: list, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }

    await tester.tap(
      find.descendant(of: list, matching: find.text('Leaf Glide')),
    );
    await settle(tester);
    expect(find.byType(LeafGlideScreen), findsOneWidget);
  });

  testWidgets('tall windows grow the scene to fill the height', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 1280)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, location: Routes.grove);

    expect(find.byType(GroveGameList), findsNothing);
    expect(tester.getSize(find.byType(GroveFallback)).height, greaterThan(900));
  });

  testWidgets('the header Shop button opens the shop', (tester) async {
    usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    await tester.tap(find.byTooltip('Shop'));
    await settle(tester);
    expect(find.byType(ShopScreen), findsOneWidget);
  });

  testWidgets('screen readers hear the Lantern Echo hotspot and the Shop', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.grove);
    final node = tester.getSemantics(_hotspot('Lantern Echo'));
    expect(node.label, contains('Lantern Echo'));
    expect(node.hint, 'Watch the lanterns light up, then echo them in order');
    final shop = tester.getSemantics(find.byTooltip('Shop')).getSemanticsData();
    expect(shop.tooltip, 'Shop');
    expect(shop.hint, 'Spend motes on decorations and accessories');
    expect(shop.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('screen readers hear the Leaf Glide hotspot', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.grove);
    final node = tester.getSemantics(_hotspot('Leaf Glide'));
    expect(node.label, contains('Leaf Glide'));
    expect(node.hint, 'Ride a falling leaf through the branches');
    handle.dispose();
  });

  testWidgets('screen readers hear the Firefly Catch hotspot', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.grove);
    final node = tester.getSemantics(_hotspot('Firefly Catch'));
    expect(node.label, contains('Firefly Catch'));
    expect(node.hint, 'Catch fireflies in a jar in the meadow');
    handle.dispose();
  });

  for (final width in [360.0, 412.0]) {
    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      for (final text in [1.0, 1.3]) {
        // (The test font is about twice as wide as DM Sans, so this is a
        // crowded grove; grove_hotspots_test checks the real layout.)
        testWidgets(
          'the six hotspots stay apart at $width ${mode.name} text $text',
          (tester) async {
            tester.view
              ..physicalSize = Size(width * 3, 2400)
              ..devicePixelRatio = 3;
            tester.platformDispatcher.textScaleFactorTestValue = text;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            await pumpApp(tester, location: Routes.grove, themeMode: mode);

            final scene = tester.getRect(find.byType(GroveFallback));
            final pills = {
              for (final label in _hotspots)
                label: tester.getRect(
                  find.ancestor(
                    of: find.text(label),
                    matching: find.byType(InkWell),
                  ),
                ),
            };
            for (final MapEntry(key: name, value: rect) in pills.entries) {
              final inside = scene.inflate(0.5);
              expect(
                inside.contains(rect.topLeft) &&
                    inside.contains(rect.bottomRight),
                isTrue,
                reason: '$name inside the scene',
              );
              for (final other in pills.entries) {
                if (other.key.compareTo(name) <= 0) continue;
                expect(
                  rect.overlaps(other.value),
                  isFalse,
                  reason: '$name / ${other.key}',
                );
              }
            }

            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
