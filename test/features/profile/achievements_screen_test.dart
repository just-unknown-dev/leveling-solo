import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/profile/achievement_labels.dart';
import 'package:leveling_solo/features/profile/achievements_screen.dart';
import 'package:leveling_solo/shared/widgets/rank_gem.dart';

import '../../support/app_harness.dart';
import 'screen_test_utils.dart';

void main() {
  late AppHarness app;

  setUp(() async {
    app = await AppHarness.create();
    await earn(app, AchievementId.firstHabit);
    await earn(app, AchievementId.streak7);
  });
  tearDown(AppHarness.reset);

  test('every achievement has a name, goal and tier label', () {
    for (final def in AchievementCatalog.v1.defs) {
      expect(def.label, isNotEmpty, reason: def.id.name);
      expect(def.description, isNotEmpty, reason: def.id.name);
      expect(def.tier.label, isNotEmpty, reason: def.id.name);
      if (def.grantsTitle) {
        expect(def.titleLabel, isNotEmpty, reason: def.id.name);
      } else {
        expect(def.titleLabel, isNull, reason: def.id.name);
      }
    }
    final meals = AchievementCatalog.v1.byId(AchievementId.meals50.name)!;
    expect(meals.description, 'Log 50 meals.');
    expect(AchievementId.rankB.titleLabel, 'Veteran');
  });

  for (final MapEntry(key: theme, value: mode) in themes.entries) {
    testWidgets('achievements render on a small phone ($theme)', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpApp(tester, location: Routes.achievements, themeMode: mode);

      expect(find.byType(AchievementsScreen), findsOneWidget);
      expect(find.text('2 of 18 earned'), findsOneWidget);
      expect(find.text('First step'), findsOneWidget);
      expect(find.text('Earned Sep 25, 2026'), findsNWidgets(2));
      // Locked, with progress toward the target.
      await expectAfterScrolling(tester, find.text('Well fed'));
      expect(find.text('0 / 50'), findsOneWidget);
      await scrollThrough(tester);
      expect(find.text('Fully grown'), findsOneWidget);
      expectTooltipsOnIconButtons(tester);
    });
  }

  testWidgets('rank achievements show their rank gem', (tester) async {
    await tester.runAsync(() => earn(app, AchievementId.rankD));
    await pumpApp(tester, location: Routes.achievements);

    await expectAfterScrolling(tester, find.text('D-rank'));
    final gems = tester.widgetList<RankGem>(find.byType(RankGem));
    expect(gems.map((g) => g.rank), contains(PlayerRank.d));
    expect(gems.every((g) => g.size % 16 == 0), isTrue);
  });

  testWidgets('an earned title can be worn and removed', (tester) async {
    await pumpApp(tester, location: Routes.achievements);
    final achievements = app.core.achievements;

    await tapAfterScrolling(tester, find.text('Steady'));
    expect(find.text('Use as title'), findsOneWidget);
    await tester.tap(find.text('Use as title'));
    await settle(tester);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await settle(tester);

    expect(achievements.selectedTitle.value, AchievementId.streak7);
    expect(find.text("You're now The Steady."), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await settle(tester);
    expect(find.text('Your title: The Steady'), findsOneWidget);
    await finish(tester);

    await tapAfterScrolling(tester, find.text('Steady'));
    await tester.tap(find.text('Stop using title'));
    await settle(tester);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await settle(tester);
    expect(achievements.selectedTitle.value, isNull);
    expect(find.text('Title removed.'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('earned badges without a title only show details', (
    tester,
  ) async {
    await pumpApp(tester, location: Routes.achievements);

    await tapAfterScrolling(tester, find.text('First step'));
    expect(find.text('Complete a habit for the first time.'), findsWidgets);
    expect(find.text('Use as title'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);
    expect(find.text('Use as title'), findsNothing);
  });
}
