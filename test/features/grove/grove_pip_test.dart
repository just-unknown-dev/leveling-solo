import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart'
    show AccessorySlot, LevelProgress, PipExpression, ShopItemId;
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/games/hop/pip_hop_screen.dart';
import 'package:leveling_solo/features/grove/art/grove_art.dart';
import 'package:leveling_solo/features/grove/grove_screen.dart';
import 'package:leveling_solo/features/grove/pip/grove_pip.dart';
import 'package:leveling_solo/features/grove/pip/grove_pip_bubble.dart';
import 'package:leveling_solo/features/grove/pip/grove_pip_layer.dart';
import 'package:leveling_solo/features/grove/widgets/grove_fallback.dart';
import 'package:leveling_solo/features/pip/ui/pip_card.dart';
import 'package:leveling_solo/features/shop/shop_screen.dart';

import '../../support/app_harness.dart';

/// A 360×640 phone with large text.
void _usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 1920)
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

GrovePip _pip(WidgetTester tester) =>
    tester.widget<GroveFallback>(find.byType(GroveFallback)).pip;

Offset _pipCenter(WidgetTester tester) =>
    tester.getCenter(find.byKey(GrovePipLayer.pipKey));

/// Where grove grid point [grid] is on screen.
Offset _onScreen(WidgetTester tester, Offset grid) {
  final scene = tester.getRect(find.byType(GroveFallback));
  return scene.topLeft + grid * (scene.width / GroveArt.width);
}

/// Pumps [seconds] of 100 ms frames.
Future<void> _wait(WidgetTester tester, double seconds) async {
  for (var i = 0; i < (seconds * 10).round(); i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _morning = 'Good morning! The pond is still waking up.';
const _label = 'Pip. Tap to talk, long-press for Pip’s card';

void main() {
  late AppHarness app;
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  testWidgets('tapping Pip shows a line that fades after its lifetime', (
    tester,
  ) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    final scene = tester.getRect(find.byType(GroveFallback));

    await tester.tapAt(_pipCenter(tester));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_morning), findsOneWidget);
    expect(_pip(tester).walker.mode, PipMode.react);
    final bubble = tester.getRect(
      find.descendant(
        of: find.byType(GrovePipBubble),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(scene.contains(bubble.topLeft), isTrue);
    expect(scene.contains(bubble.bottomRight), isTrue);
    expect(bubble.bottom, lessThan(_pipCenter(tester).dy), reason: 'above');

    // Another tap replaces it.
    await tester.tapAt(_pipCenter(tester));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_morning), findsNothing);
    expect(
      find.descendant(
        of: find.byType(GrovePipBubble),
        matching: find.byType(Text),
      ),
      findsOneWidget,
    );

    await _wait(tester, 4);
    expect(
      find.descendant(
        of: find.byType(GrovePipBubble),
        matching: find.byType(Text),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('stroking Pip makes hearts; three pets make it blush', (
    tester,
  ) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    final pip = _pip(tester);

    final stroke = await tester.startGesture(_pipCenter(tester));
    await stroke.moveBy(const Offset(25, 0));
    await tester.pump();
    await stroke.moveBy(const Offset(-30, 0));
    await tester.pump();
    await stroke.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(pip.walker.mode, PipMode.pet);
    expect(pip.walker.expression, PipExpression.happy);
    expect(
      pip.walker.particles.where((p) => p.kind == PipParticleKind.heart),
      isNotEmpty,
    );
    await stroke.moveBy(const Offset(-30, 0));
    await tester.pump();
    await stroke.moveBy(const Offset(30, 0));
    await tester.pump();
    await stroke.up();
    await tester.pump(const Duration(milliseconds: 100));
    expect(pip.walker.expression, PipExpression.cheer);
    expect(find.text('That tickles!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a stroke that starts off Pip does not pet it', (tester) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    final pip = _pip(tester);
    final stroke = await tester.startGesture(
      _onScreen(tester, const Offset(150, 225)),
    );
    for (final dx in const <double>[25, -30, 30, -30, 30]) {
      await stroke.moveBy(Offset(dx, 0));
      await tester.pump();
    }
    await stroke.up();
    await tester.pump();
    expect(pip.walker.particles, isEmpty);
    expect(pip.walker.mode, isNot(PipMode.pet));
  });

  testWidgets('long-press opens Pip’s card; Rename saves the name', (
    tester,
  ) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);

    await tester.longPressAt(_pipCenter(tester));
    await settle(tester);
    expect(find.byType(PipCard), findsOneWidget);
    expect(find.text('Pip'), findsOneWidget);
    expect(find.text('Sprout form'), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('0 of 15 growth marks'), findsOneWidget);
    expect(
      find.text('4 more levels until Pip grows two leaves at D-rank.'),
      findsOneWidget,
    );
    expect(
      find.text('Nothing yet. The shop has a few treats.'),
      findsOneWidget,
    );
    expect(find.text('Shop'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);

    // Pip rests while its card is open.
    final time = _pip(tester).walker.time;
    await _wait(tester, 1);
    expect(_pip(tester).walker.time, time);

    await tester.tap(find.byTooltip('Rename Pip'));
    await settle(tester);
    expect(find.text('Rename Pip'), findsOneWidget);
    final field = find.byKey(const ValueKey('pipCard.name'));
    await tester.enterText(field, '   ');
    await tester.pump();
    final save = find.widgetWithText(FilledButton, 'Save');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(field, '  Mochi  ');
    await tester.pump();
    await tester.tap(save);
    await settle(tester);
    expect(app.settings.pipName.value, 'Mochi');
    expect(find.text('Mochi'), findsOneWidget, reason: 'the card follows');

    await tester.tap(find.text('Shop'));
    await settle(tester);
    expect(find.byType(ShopScreen), findsOneWidget);
  });

  testWidgets('the card wears the equipped accessories and closes', (
    tester,
  ) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    app.core.rewards.equipped.value = {
      AccessorySlot.neck: ShopItemId.bell,
      AccessorySlot.back: ShopItemId.cape,
    };
    await tester.longPressAt(_pipCenter(tester));
    await settle(tester);
    expect(find.text('Bell'), findsOneWidget);
    expect(find.text('Cape'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(find.byType(PipCard), findsNothing);
    final time = _pip(tester).walker.time;
    await _wait(tester, 0.5);
    expect(_pip(tester).walker.time, greaterThan(time), reason: 'awake again');
  });

  testWidgets('the card knows the final form and full growth', (tester) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    final xp = app.core.xp.progress;
    xp.value = const LevelProgress(
      level: 52,
      totalXp: 0,
      xpIntoLevel: 0,
      xpForNextLevel: 100,
    );
    await tester.longPressAt(_pipCenter(tester));
    await settle(tester);
    expect(find.text('Crown form'), findsOneWidget);
    expect(find.text('Level 52'), findsOneWidget);
    expect(find.text('7 of 15 growth marks'), findsOneWidget);
    expect(
      find.text('Pip is in its final form. Every level still adds a mark.'),
      findsOneWidget,
    );

    xp.value = const LevelProgress(
      level: 60,
      totalXp: 0,
      xpIntoLevel: 0,
      xpForNextLevel: 100,
    );
    await tester.pump();
    expect(find.text('15 of 15 growth marks'), findsOneWidget);
    expect(find.text('Pip is fully grown and proud of you'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Let the level-up celebration's timer run out.
    await _wait(tester, 1);
  });

  testWidgets('left alone Pip dozes; a tap wakes it', (tester) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    final pip = _pip(tester);
    for (var i = 0; i < 60 && pip.walker.mode != PipMode.doze; i++) {
      await _wait(tester, 1);
    }
    expect(pip.walker.mode, PipMode.doze);
    expect(pip.walker.expression, PipExpression.sleepy);

    await tester.tapAt(_pipCenter(tester));
    await tester.pump();
    expect(pip.walker.expression, PipExpression.thinking);
    await _wait(tester, 1);
    expect(pip.walker.expression, PipExpression.happy);
    expect(find.text('Oh! Just resting my eyes.'), findsOneWidget);
  });

  testWidgets('tapping the meadow sends Pip there', (tester) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    final pip = _pip(tester);
    final start = pip.walker.feet;
    await tester.tapAt(_onScreen(tester, const Offset(30, 120)));
    await tester.pump();
    expect(pip.walker.mode, PipMode.walk);
    final target = pip.walker.target!;
    // The nearest place on the meadow that no hotspot button covers.
    expect(pip.walker.isFree(target), isTrue);
    for (final pill in pip.walker.blocked) {
      expect(pill.intersects(PipGround.body(target)), isFalse);
    }
    await _wait(tester, 1);
    expect(
      pip.walker.feet.distanceTo(target),
      lessThan(start.distanceTo(target)),
    );
    if ((target.x - start.x).abs() > 4) {
      expect(pip.walker.facing, target.x > start.x ? 1 : -1);
    }
    expect(pip.walker.blocked, hasLength(6), reason: 'the six buttons');
  });

  testWidgets('the hotspots keep their taps', (tester) async {
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);
    await tester.tapAt(_pipCenter(tester));
    await tester.pump(const Duration(milliseconds: 100));
    final pip = _pip(tester);
    final mode = pip.walker.mode;
    await tester.tap(find.text('Pip Hop'));
    await settle(tester);
    expect(find.byType(PipHopScreen), findsOneWidget);
    expect(pip.walker.mode, mode, reason: 'the tap was not Pip’s');
  });

  testWidgets('screen readers can talk to and pet Pip', (tester) async {
    final handle = tester.ensureSemantics();
    _usePhone(tester);
    await pumpApp(tester, location: Routes.grove);

    final node = tester.getSemantics(find.bySemanticsLabel(_label));
    final data = node.getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.hasAction(SemanticsAction.longPress), isTrue);
    expect(data.hasAction(SemanticsAction.customAction), isTrue);
    expect(data.flagsCollection.isButton, isTrue);
    final pet = CustomSemanticsAction(label: 'Pet Pip');
    expect(
      data.customSemanticsActionIds,
      contains(CustomSemanticsAction.getIdentifier(pet)),
    );

    tester.semantics.tap(find.semantics.byLabel(_label));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_morning), findsOneWidget);
    expect(find.semantics.byLabel(RegExp('^$_morning')), findsOne);

    for (var i = 0; i < 3; i++) {
      tester.semantics.performAction(
        find.semantics.byLabel(_label),
        SemanticsAction.customAction,
        args: CustomSemanticsAction.getIdentifier(pet),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('That tickles!'), findsOneWidget);

    tester.semantics.longPress(find.semantics.byLabel(_label));
    await settle(tester);
    expect(find.byType(PipCard), findsOneWidget);
    handle.dispose();
  });

  testWidgets('with reduced motion Pip stays put but still talks', (
    tester,
  ) async {
    _usePhone(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpApp(tester, location: Routes.grove);
    final pip = _pip(tester);
    final start = pip.walker.feet;

    await tester.tapAt(_onScreen(tester, const Offset(30, 120)));
    await _wait(tester, 2);
    expect(pip.walker.feet, start);

    await tester.tapAt(_pipCenter(tester));
    await tester.pump();
    expect(find.text(_morning), findsOneWidget);
    expect(pip.walker.lift, 0);

    final stroke = await tester.startGesture(_pipCenter(tester));
    for (final dx in const <double>[25, -30, 30]) {
      await stroke.moveBy(Offset(dx, 0));
      await tester.pump();
    }
    await stroke.up();
    expect(pip.walker.expression, PipExpression.happy);
    expect(pip.walker.particles, isEmpty);
  });

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('bubble and card fit a small phone in ${mode.name}', (
      tester,
    ) async {
      await tester.runAsync(
        () => app.settings.setPipName('Wwwwwwwwwwwwwwwwwwww'),
      );
      app.core.dailyQuestsDone.value = 2;
      _usePhone(tester);
      await pumpApp(tester, location: Routes.grove, themeMode: mode);
      expect(find.byType(GroveScreen), findsOneWidget);

      // Greeting, then the (longest) nudge.
      for (var i = 0; i < 2; i++) {
        await tester.tapAt(_pipCenter(tester));
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
      }
      expect(find.textContaining('rewarded plays left'), findsOneWidget);
      final scene = tester.getRect(find.byType(GroveFallback));
      final bubble = tester.getRect(
        find.descendant(
          of: find.byType(GrovePipBubble),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(scene.inflate(0.5).contains(bubble.topLeft), isTrue);
      expect(scene.inflate(0.5).contains(bubble.bottomRight), isTrue);

      await tester.longPressAt(_pipCenter(tester));
      await settle(tester);
      expect(find.byType(PipCard), findsOneWidget);
      for (final button in tester.widgetList<IconButton>(
        find.byType(IconButton),
      )) {
        expect(button.tooltip, isNotNull);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
