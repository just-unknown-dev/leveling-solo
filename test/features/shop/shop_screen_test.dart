import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/features/shop/shop_screen.dart';

import '../../support/app_harness.dart';
import 'shop_support.dart';

class _Sfx implements SfxService {
  final List<Sfx> played = [];

  @override
  Future<void> play(Sfx sfx) async => played.add(sfx);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Haptics implements HapticsService {
  int mediumCount = 0;

  @override
  void medium() => mediumCount++;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// A 360×640 phone with large text.
void usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 1920)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Lets database work started by a tap finish (it needs real async), then
/// settles the frames.
Future<void> finishWork(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await settle(tester);
}

void expectTooltips(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotNull, reason: 'icon-only buttons need one');
  }
}

void main() {
  late AppHarness app;
  tearDown(AppHarness.reset);

  group('shop screen', () {
    setUp(() async {
      app = await AppHarness.create();
      await earnMotes(app.core, days: 2);
      await app.core.rewards.purchase(ShopItemId.lanternPost);
    });

    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      testWidgets('renders in ${mode.name} on a small phone', (tester) async {
        usePhone(tester);
        await pumpApp(tester, location: Routes.shop, themeMode: mode);

        expect(find.byType(ShopScreen), findsOneWidget);
        expect(find.text('Treats for Pip'), findsOneWidget);
        expect(find.text('80'), findsOneWidget, reason: '180 − 100 motes');
        expect(find.text('Bandana'), findsOneWidget);
        expect(find.text('Unlocks at D-rank'), findsWidgets);
        expectTooltips(tester);

        await tester.tap(find.text('Decorations'));
        await settle(tester);
        expect(find.text('Lantern post'), findsOneWidget);
        expect(find.text('In the grove'), findsOneWidget);
        await tester.scrollUntilVisible(find.text('Koi'), 200);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('an unaffordable item explains what is missing', (
      tester,
    ) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.shop);

      await tester.tap(find.text('Bell'));
      await settle(tester);
      expect(
        find.text(
          'You have 80 motes. Rewarded plays in the grove and the weekly '
          'boss earn more.',
        ),
        findsOneWidget,
      );
      final buy = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Buy for 160 motes'),
      );
      expect(buy.onPressed, isNull);
    });

    testWidgets('a rank-locked item cannot be bought', (tester) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.shop);

      await tester.tap(find.text('Cape'));
      await settle(tester);
      expect(find.text('Reach D-rank (level 5) to buy this.'), findsOneWidget);
      expect(find.text('Locked'), findsOneWidget);
    });

    testWidgets('an owned decoration can be hidden and shown', (tester) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.shop);
      await tester.tap(find.text('Decorations'));
      await settle(tester);

      await tester.tap(find.text('Lantern post'));
      await settle(tester);
      await tester.tap(find.text('Hide from grove'));
      await settle(tester);
      expect(find.text('Show in grove'), findsOneWidget);
      expect(app.core.rewards.hiddenDecorations.value, {
        ShopItemId.lanternPost,
      });

      await tester.tap(find.text('Show in grove'));
      await settle(tester);
      expect(app.core.rewards.hiddenDecorations.value, isEmpty);
    });

    testWidgets('a purchase waiting for motes shows a gentle notice', (
      tester,
    ) async {
      await tester.runAsync(
        () => recordForeignPurchase(app.core, ShopItemId.koi),
      );
      usePhone(tester);
      await pumpApp(tester, location: Routes.shop);

      expect(find.text('A purchase is waiting for motes'), findsOneWidget);
      expect(find.textContaining('Waiting for motes: Koi.'), findsOneWidget);
    });
  });

  group('shop purchases', () {
    setUp(() async {
      app = await AppHarness.create();
      await earnMotes(app.core, days: 3);
    });

    testWidgets('buy, then swap and take off accessories', (tester) async {
      final sfx = _Sfx();
      final haptics = _Haptics();
      JustDi.unregister<SfxService>();
      JustDi.registerSingleton<SfxService>(sfx);
      JustDi.unregister<HapticsService>();
      JustDi.registerSingleton<HapticsService>(haptics);
      usePhone(tester);
      await pumpApp(tester, location: Routes.shop);
      final rewards = app.core.rewards;

      await tester.tap(find.text('Bandana'));
      await settle(tester);
      await tester.tap(find.text('Buy for 120 motes'));
      await settle(tester);
      expect(
        find.text('It costs 120 motes. You’ll have 150 left.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Buy'));
      await finishWork(tester);

      expect(find.text('The Bandana is yours!'), findsOneWidget);
      expect(sfx.played, [Sfx.purchase]);
      expect(haptics.mediumCount, 1);
      expect(rewards.owns(ShopItemId.bandana), isTrue);
      expect(rewards.equipped.value[AccessorySlot.neck], ShopItemId.bandana);
      expect(find.text('Wearing'), findsOneWidget);
      // 150 left, plus any achievement motes the purchase unlocked.
      expect(rewards.motes, greaterThanOrEqualTo(150));
      expect(find.text('${rewards.motes}'), findsOneWidget);

      await tester.tap(find.text('Bandana'));
      await settle(tester);
      await tester.tap(find.text('Take off'));
      await settle(tester);
      expect(rewards.equipped.value, isEmpty);
      await tester.tap(find.text('Wear'));
      await settle(tester);
      expect(rewards.equipped.value[AccessorySlot.neck], ShopItemId.bandana);
    });
  });
}
