import 'package:leveling_core/leveling_core.dart';

/// Route paths. Use these instead of string literals.
abstract final class Routes {
  // --- Tabs (the app shell's branches) ---
  static const String today = '/today';
  static const String habits = '/habits';
  static const String health = '/health';
  static const String finances = '/finances';
  static const String quests = '/quests';

  /// Tab roots in navigation order.
  static const List<String> tabs = [today, habits, health, finances, quests];

  // --- Habits ---
  static const String habitNew = '/habits/new';
  static String habit(String uid) => '/habits/$uid';
  static String habitEdit(String uid) => '/habits/$uid/edit';

  // --- Health ---
  static const String foodNew = '/health/food/new';

  /// Add food, logging as [meal] (a `MealType` name) instead of the meal
  /// for the time of day. With [fromPlan] the plate starts with today's
  /// planned [meal], ready to adjust and log.
  static String foodNewFor(String meal, {bool fromPlan = false}) => Uri(
    path: foodNew,
    queryParameters: {'meal': meal, if (fromPlan) 'plan': '1'},
  ).toString();

  /// The meal plan, open at the week of [day] (today when null).
  static const String mealPlan = '/health/plan';
  static String mealPlanAt(LocalDate day) =>
      Uri(path: mealPlan, queryParameters: {'day': day.key}).toString();

  /// Plan [meal] (a `MealType` name) on [day]: Add food in plan mode.
  static String planMeal(LocalDate day, String meal) =>
      '$mealPlan/${day.key}/$meal';

  /// The grocery list for the ISO [week] (a key like `2026-W40`); the
  /// current shopping week when null.
  static String grocery({String? week}) => week == null
      ? '$mealPlan/grocery'
      : Uri(
          path: '$mealPlan/grocery',
          queryParameters: {'week': week},
        ).toString();

  /// The editor for a new food of the user's own, its name preset to [name].
  static String customFoodNew({String? name}) => name == null || name.isEmpty
      ? '/health/food/custom/new'
      : Uri(
          path: '/health/food/custom/new',
          queryParameters: {'name': name},
        ).toString();

  /// The editor for the user's food [id] (`custom:<uid>`).
  static String customFood(String id) =>
      '/health/food/custom/${Uri.encodeComponent(id)}';

  static const String activityNew = '/health/activity/new';
  static const String healthSettings = '/health/settings';

  // --- Money ---
  /// The transaction editor, optionally preset to a kind (`expense`,
  /// `income`, ...).
  static String transactionNew({String? kind}) => kind == null
      ? '/finances/new'
      : Uri(path: '/finances/new', queryParameters: {'kind': kind}).toString();
  static const String financeSettings = '/finances/settings';
  static const String financeOnboarding = '/finances/onboarding';

  // --- Quests ---
  static const String questNew = '/quests/new';
  static String quest(String uid) => '/quests/$uid';
  static String questEdit(String uid) => '/quests/$uid/edit';

  // --- Full-screen pages ---
  static const String auth = '/auth';

  /// Sign-in, returning to [from] afterwards.
  static String authFrom(String from) =>
      Uri(path: auth, queryParameters: {'from': from}).toString();
  static const String welcome = '/welcome';
  static const String profile = '/profile';
  static const String account = '/account';
  static const String accountDelete = '/account/delete';
  static const String privacy = '/privacy';
  static const String settings = '/settings';
  static const String grove = '/grove';
  static const String groveHop = '/grove/hop';
  static const String groveBreathe = '/grove/breathe';
  static const String groveFirefly = '/grove/firefly';
  static const String groveGlide = '/grove/glide';
  static const String groveLantern = '/grove/lantern';
  static const String boss = '/boss';
  static const String shop = '/shop';
  static const String achievements = '/achievements';

  /// Pages reachable before onboarding is finished.
  static const Set<String> beforeOnboarding = {
    welcome,
    auth,
    accountDelete,
    privacy,
  };
}
