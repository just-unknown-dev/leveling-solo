import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/rewards/data/unlock.dart';

import '../../support/app_harness.dart';

/// Night and Day, with a readable name for test titles.
const Map<String, ThemeMode> themes = {
  'Night': ThemeMode.dark,
  'Day': ThemeMode.light,
};

/// A small phone (360×640) with large text (×1.3).
void useSmallPhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Scrolls the first list on screen to its end so all of it is built and
/// laid out (where overflows show up).
Future<void> scrollThrough(WidgetTester tester) async {
  final lists = find.byType(Scrollable);
  for (var i = 0; i < 16; i++) {
    if (lists.evaluate().isEmpty) return;
    await tester.drag(lists.first, const Offset(0, -300));
    await settle(tester);
  }
}

/// Scrolls the first list until [finder] is built, and checks it is there.
Future<void> expectAfterScrolling(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await settle(tester);
  expect(finder, findsOneWidget);
}

/// Scrolls [finder] into view and taps it.
Future<void> tapAfterScrolling(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

/// Every icon-only button explains itself.
void expectTooltipsOnIconButtons(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotNull, reason: '${button.icon}');
  }
}

/// Lets snack bars time out so no timer outlives the test.
Future<void> finish(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await settle(tester);
}

/// Records [id] as earned today and reloads the achievements. Needs real
/// async work: call it in `setUp` or `tester.runAsync`.
Future<void> earn(AppHarness app, AchievementId id) async {
  final h = app.core;
  await h.rewardsRepo.addUnlock(
    Unlock.achievement(
      ref: id.name,
      motes: 5,
      date: h.clock.today(),
      ownerUid: h.ownerUid(),
      nowIso: h.clock.nowUtcIso(),
    ),
  );
  await h.achievements.load();
  await h.rewards.load();
}
