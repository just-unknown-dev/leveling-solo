import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:leveling_solo/app/router/app_router.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/app/shell/app_shell.dart';
import 'package:leveling_solo/features/custom/ui/quest_detail_screen.dart';
import 'package:leveling_solo/features/habits/ui/habit_detail_screen.dart';
import 'package:leveling_solo/features/habits/ui/habits_screen.dart';
import 'package:leveling_solo/features/onboarding/welcome_screen.dart';
import 'package:leveling_solo/features/profile/account_screen.dart';
import 'package:leveling_solo/features/today/today_screen.dart';

import '../support/app_harness.dart';

/// The router's current location.
String location(WidgetTester tester) {
  final context = rootNavigatorKey.currentContext!;
  return GoRouter.of(
    context,
  ).routerDelegate.currentConfiguration.uri.toString();
}

void main() {
  group('redirect rules', () {
    String? redirect(
      String location, {
      bool signedIn = true,
      bool onboardingDone = true,
    }) => appRedirect(
      Uri.parse(location),
      signedIn: signedIn,
      onboardingDone: onboardingDone,
    );

    test('old links move to their new homes', () {
      expect(redirect('/'), Routes.today);
      expect(redirect('/dashboard'), Routes.today);
      expect(redirect('/custom'), Routes.quests);
      expect(redirect('/custom/new'), Routes.questNew);
      expect(redirect('/custom/abc/edit?x=1'), '/quests/abc/edit?x=1');
      expect(redirect('/customize'), isNull);
      expect(redirect('/quests/abc'), isNull);
    });

    test('without a user, everything goes to sign-in and back', () {
      final to = redirect('/habits/abc?tab=2', signedIn: false)!;
      expect(Uri.parse(to).path, Routes.auth);
      expect(Uri.parse(to).queryParameters['from'], '/habits/abc?tab=2');
      expect(redirect(Routes.auth, signedIn: false), isNull);
    });

    test('until onboarding is done only public pages open', () {
      expect(redirect(Routes.habits, onboardingDone: false), Routes.welcome);
      for (final page in Routes.beforeOnboarding) {
        expect(redirect(page, onboardingDone: false), isNull, reason: page);
      }
      expect(redirect(Routes.welcome), Routes.today);
    });
  });

  group('app router', () {
    setUp(() => AppHarness.create());
    tearDown(AppHarness.reset);

    testWidgets('/dashboard opens Today in the tab shell', (tester) async {
      await pumpApp(tester, location: '/dashboard');

      expect(location(tester), Routes.today);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('/custom/<uid> opens the quest in the Quests tab', (
      tester,
    ) async {
      await pumpApp(tester, location: '/custom/abc');

      expect(location(tester), '/quests/abc');
      expect(find.byType(QuestDetailScreen), findsOneWidget);
    });

    testWidgets('tabs keep their pages; the current tab resets', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.habit('abc'));
      expect(find.byType(HabitDetailScreen), findsOneWidget);

      await tester.tap(find.text('Quests'));
      await settle(tester);
      expect(location(tester), Routes.quests);
      expect(find.byType(HabitDetailScreen), findsNothing);

      await tester.tap(find.text('Habits'));
      await settle(tester);
      expect(location(tester), Routes.habit('abc'));
      expect(find.byType(HabitDetailScreen), findsOneWidget);

      // Choosing the current tab again goes back to its first page.
      await tester.tap(find.text('Habits'));
      await settle(tester);
      expect(location(tester), Routes.habits);
      expect(find.byType(HabitsScreen), findsOneWidget);
      expect(find.byType(HabitDetailScreen), findsNothing);
    });

    testWidgets('wide windows use a navigation rail', (tester) async {
      tester.view
        ..physicalSize = const Size(1200, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpApp(tester);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('unknown pages show the not-found screen', (tester) async {
      await pumpApp(tester, location: '/nowhere');

      expect(find.text('Back to Today'), findsOneWidget);
    });
  });

  group('onboarding', () {
    late AppHarness app;

    setUp(() async => app = await AppHarness.create(onboardingDone: false));
    tearDown(AppHarness.reset);

    testWidgets('new users are sent to /welcome until they finish', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.habits);

      expect(location(tester), Routes.welcome);
      expect(find.byType(WelcomeScreen), findsOneWidget);

      await tester.runAsync(() => app.settings.setOnboardingDone(true));
      await settle(tester);

      expect(location(tester), Routes.today);
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets('/account/delete opens without onboarding', (tester) async {
      await pumpApp(tester, location: Routes.accountDelete);

      expect(location(tester), Routes.accountDelete);
      expect(find.byType(AccountScreen), findsOneWidget);
    });
  });
}
