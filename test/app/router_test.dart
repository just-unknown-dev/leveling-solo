import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/app_router.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/app/shell/app_shell.dart';
import 'package:leveling_solo/features/custom/ui/quest_detail_screen.dart';
import 'package:leveling_solo/features/habits/ui/habit_detail_screen.dart';
import 'package:leveling_solo/features/habits/ui/habits_screen.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/ui/food/add_food_screen.dart';
import 'package:leveling_solo/features/health/ui/food/food_widgets.dart';
import 'package:leveling_solo/features/health/ui/plan/grocery_screen.dart';
import 'package:leveling_solo/features/health/ui/plan/meal_plan_screen.dart';
import 'package:leveling_solo/features/onboarding/welcome_screen.dart';
import 'package:leveling_solo/features/profile/account_screen.dart';
import 'package:leveling_solo/features/today/today_screen.dart';

import '../support/app_harness.dart';

/// The router's current location.
String location(WidgetTester tester) {
  final context = rootNavigatorKey.currentContext!;
  return GoRouter.of(context).routerDelegate.currentConfiguration.uri
      .toString();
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
    });

    testWidgets('phones use a bottom navigation bar', (tester) async {
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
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

    testWidgets('wider windows use a navigation rail', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 1280)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpApp(tester);

      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
    });

    testWidgets('large windows label the rail beside its icons', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpApp(tester);

      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
      expect(find.text('Leveling Solo'), findsOneWidget);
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

  group('meal plan routes', () {
    setUp(() => AppHarness.create());
    tearDown(AppHarness.reset);

    testWidgets('/health/plan opens the plan at today', (tester) async {
      await pumpApp(tester, location: Routes.mealPlan);
      expect(find.byType(MealPlanScreen), findsOneWidget);
      // Friday 25 September 2026 in the harness.
      expect(find.text('Friday, September 25'), findsOneWidget);
    });

    testWidgets('/health/plan?day= opens the plan at that day', (tester) async {
      await pumpApp(
        tester,
        location: Routes.mealPlanAt(LocalDate(2026, 10, 7)),
      );
      expect(find.byType(MealPlanScreen), findsOneWidget);
      expect(find.text('Wednesday, October 7'), findsOneWidget);
    });

    testWidgets('/health/plan/grocery is the grocery list, not a meal', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.grocery());
      expect(location(tester), '/health/plan/grocery');
      expect(find.byType(GroceryScreen), findsOneWidget);
      expect(find.byType(AddFoodScreen), findsNothing);
    });

    testWidgets('/health/plan/grocery?week= shows that week', (tester) async {
      await pumpApp(tester, location: Routes.grocery(week: '2026-W41'));
      expect(find.byType(GroceryScreen), findsOneWidget);
      expect(find.text('OCT 5 – OCT 11'), findsOneWidget);
    });

    testWidgets('/health/plan/<date>/<meal> plans that meal', (tester) async {
      await pumpApp(
        tester,
        location: Routes.planMeal(LocalDate(2026, 9, 26), 'dinner'),
      );
      final screen = tester.widget<AddFoodScreen>(find.byType(AddFoodScreen));
      expect(screen.purpose, FoodPurpose.plan);
      expect(screen.date, LocalDate(2026, 9, 26));
      expect(find.text('Plan dinner'), findsOneWidget);
    });

    for (final bad in [
      '/health/plan/2026-13-01/dinner',
      '/health/plan/tomorrow/lunch',
      '/health/plan/2026-09-26/brunch',
    ]) {
      testWidgets('$bad goes back to the plan', (tester) async {
        await pumpApp(tester, location: bad);
        expect(location(tester), Routes.mealPlan);
        expect(find.byType(MealPlanScreen), findsOneWidget);
        expect(find.byType(AddFoodScreen), findsNothing);
      });
    }

    testWidgets('?plan=1 opens Add food from the plan, for that meal', (
      tester,
    ) async {
      await pumpApp(
        tester,
        location: Routes.foodNewFor('lunch', fromPlan: true),
      );
      final screen = tester.widget<AddFoodScreen>(find.byType(AddFoodScreen));
      expect(screen.fromPlan, isTrue);
      expect(screen.purpose, FoodPurpose.log);
      expect(find.text('LUNCH · TODAY'), findsOneWidget);
    });

    testWidgets('without ?plan=1 Add food starts empty', (tester) async {
      await pumpApp(tester, location: Routes.foodNewFor('dinner'));
      final screen = tester.widget<AddFoodScreen>(find.byType(AddFoodScreen));
      expect(screen.fromPlan, isFalse);
      expect(screen.meal, MealType.dinner);
    });

    testWidgets('the plan pages open above the tabs, back to Health', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.health);
      await tester.tap(find.byTooltip('Meal plan'));
      await settle(tester);
      expect(find.byType(MealPlanScreen), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      await tester.tap(find.byTooltip('Grocery list'));
      await settle(tester);
      expect(find.byType(GroceryScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      expect(location(tester), Routes.health);
    });
  });
}
