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
