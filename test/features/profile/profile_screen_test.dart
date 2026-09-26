import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/grove/grove_screen.dart';
import 'package:leveling_solo/features/pip/ui/character_portrait.dart';
import 'package:leveling_solo/features/profile/account_screen.dart';
import 'package:leveling_solo/features/profile/achievements_screen.dart';
import 'package:leveling_solo/features/profile/privacy_screen.dart';
import 'package:leveling_solo/features/profile/profile_screen.dart';
import 'package:leveling_solo/features/settings/settings_screen.dart';

import '../../support/app_harness.dart';
import 'screen_test_utils.dart';

void main() {
  late AppHarness app;

  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  for (final MapEntry(key: theme, value: mode) in themes.entries) {
    testWidgets('profile renders on a small phone ($theme)', (tester) async {
      useSmallPhone(tester);
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, location: Routes.profile, themeMode: mode);

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('STATUS'), findsOneWidget);
      expect(find.byType(CharacterPortrait), findsOneWidget);
      expect(find.text('Level 1 · E-rank · Awakened'), findsOneWidget);
      expect(find.bySemanticsLabel('0 motes'), findsOneWidget);
      expect(find.text('0 / 100 XP'), findsOneWidget);
      expect(find.text('XP BY AREA'), findsOneWidget);
      expect(find.bySemanticsLabel('Habits: 0 XP'), findsOneWidget);
      semantics.dispose();
      expectTooltipsOnIconButtons(tester);

      await expectAfterScrolling(tester, find.text('BADGES'));
      expect(find.text('0 of 18'), findsOneWidget);
      await expectAfterScrolling(
        tester,
        find.text('Your first badge is one small step away.'),
      );
      await expectAfterScrolling(tester, find.text('Shop'));
      await expectAfterScrolling(tester, find.text('Settings'));
      await expectAfterScrolling(tester, find.text('Account & sync'));
      await expectAfterScrolling(tester, find.text('Privacy policy'));
      await scrollThrough(tester);
      expectTooltipsOnIconButtons(tester);
    });

    testWidgets('account and privacy render on a small phone ($theme)', (
      tester,
    ) async {
      useSmallPhone(tester);
      await pumpApp(tester, location: Routes.account, themeMode: mode);
      expect(find.byType(AccountScreen), findsOneWidget);
      expect(find.text('ACCOUNT'), findsOneWidget);
      expect(find.text('SYNC'), findsOneWidget);
      await scrollThrough(tester);
      expect(find.text('Delete account and data'), findsOneWidget);
      expectTooltipsOnIconButtons(tester);

      await pumpApp(tester, location: Routes.privacy, themeMode: mode);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await settle(tester);
      expect(find.byType(PrivacyScreen), findsOneWidget);
      await scrollThrough(tester);
      expectTooltipsOnIconButtons(tester);
    });
  }

  testWidgets('shows the worn title, motes and the recent badges', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await earn(app, AchievementId.firstHabit);
      await earn(app, AchievementId.streak7);
      expect(await app.core.achievements.setTitle(AchievementId.streak7), true);
    });
    useSmallPhone(tester);
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, location: Routes.profile);

    // The title sits under the name.
    expect(find.text('The Steady'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^[1-9]\d* motes$')), findsOneWidget);
    expect(find.bySemanticsLabel('0 motes'), findsNothing);
    semantics.dispose();

    await expectAfterScrolling(tester, find.text('2 of 18'));
    await expectAfterScrolling(tester, find.text('First step'));
    await expectAfterScrolling(tester, find.text('Steady'));
  });

  testWidgets('links open achievements and settings', (tester) async {
    await pumpApp(tester, location: Routes.profile);

    // The motes pill opens Pip's grove.
    await tester.tap(find.text('motes'));
    await settle(tester);
    expect(find.byType(GroveScreen), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tapAfterScrolling(tester, find.text('See all'));
    expect(find.byType(AchievementsScreen), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    await tapAfterScrolling(tester, find.text('Settings'));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
