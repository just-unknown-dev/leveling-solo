/// Centralized string keys for key-value storage to avoid typos.
///
/// Only settings live in key-value storage. Progress (XP, levels, streaks) is
/// derived from database records so it can sync across devices.
abstract final class StorageKeys {
  static const String localUserId = 'auth.local_uid';

  /// Who writes XP ledger entries: `client` (this build) or `server`.
  static const String xpAuthority = 'xp.authority';

  // Health — nutrition targets.
  static const String dailyCalorieTarget = 'health.target.calories';
  static const String dailyProteinTarget = 'health.target.protein';
  static const String dailyFiberTarget = 'health.target.fiber';

  /// Diet preference (`veg`, `egg` or `nonveg`, a `FoodDiet` id); unset shows
  /// every food.
  static const String healthDiet = 'health.diet';

  // Finances — targets (display currency) and currency.
  static const String monthlySpendingBudget = 'finance.budget.spending';
  static const String monthlySavingsGoal = 'finance.goal.savings';
  static const String currencyCode = 'finance.currency.code';

  // Finances — onboarding answers and the starting level they produced.
  static const String financeOnboardingDone = 'finance.onboarding.done';
  static const String financeMonthlyIncome = 'finance.onboarding.income';
  static const String financeBankBalance = 'finance.onboarding.balance';
  static const String financeStartLevel = 'finance.onboarding.start_level';
  static const String financeStartedOn = 'finance.onboarding.started_on';
  static const String financeExpenseTagFilter = 'finance.analytics.expense_tag';

  // Companion, profile and onboarding.
  static const String pipCompanion = 'pip.companion';
  static const String pipName = 'pip.name';
  static const String onboardingDone = 'onboarding.done';

  /// What the user asked Pip to call them.
  static const String profileName = 'profile.name';

  /// Comma-separated `LifeCategory` names the user wants to focus on.
  static const String focusAreas = 'profile.focus_areas';

  /// The achievement title shown under the user's name.
  static const String profileTitle = 'profile.title';

  // Shop: equipped Pip accessories (one per slot) and hidden decorations.
  static const String pipEquipNeck = 'pip.equip.neck';
  static const String pipEquipBack = 'pip.equip.back';
  static const String pipEquipHeld = 'pip.equip.held';

  /// Comma-separated ids of owned grove decorations the user hid.
  static const String groveHidden = 'grove.hidden';

  // Device-only preferences (not synced: they depend on the device).
  static const String themeMode = 'ui.theme_mode';
  static const String soundOn = 'fx.sound';
  static const String hapticsOn = 'fx.haptics';

  // Device-only game state.
  /// Last player level celebrated on this device, per account.
  static String celebrateLevelSeen(String ownerUid) =>
      'celebrate.level_seen.$ownerUid';
  static const String bossSeen = 'boss.seen';
  static const String hopBest = 'game.hop.best';

  /// Best Firefly Catch score on this device.
  static const String fireflyBest = 'game.firefly.best';

  /// Best Leaf Glide score on this device.
  static const String glideBest = 'game.glide.best';

  /// Best Lantern Echo score (rounds) on this device.
  static const String lanternBest = 'game.lantern.best';

  // Device-only meal-plan reminders (a phone and a tablet should not both
  // ring), cleared on sign-out so the next account starts with them off.
  static const String mealRemindersOn = 'health.reminders.on';

  /// Reminder time for a meal type (a `MealType` name), in minutes after
  /// midnight; negative means no reminder for that meal. Unset uses the
  /// default (breakfast 8:30, lunch 13:00, dinner 20:00, snack off).
  static String mealReminderTime(String mealType) =>
      'health.reminders.time.$mealType';

  /// Device-only settings of the signed-in account, cleared on sign-out.
  static final List<String> deviceAccountState = [
    mealRemindersOn,
    for (final meal in const ['breakfast', 'lunch', 'dinner', 'snack'])
      mealReminderTime(meal),
  ];

  /// Device-only game state cleared on sign-out.
  static const List<String> deviceGameState = [
    bossSeen,
    hopBest,
    fireflyBest,
    glideBest,
    lanternBest,
  ];

  /// Settings that follow the user across devices (profile document).
  static const List<String> syncedSettings = [
    dailyCalorieTarget,
    dailyProteinTarget,
    dailyFiberTarget,
    healthDiet,
    monthlySpendingBudget,
    monthlySavingsGoal,
    currencyCode,
    financeOnboardingDone,
    financeMonthlyIncome,
    financeBankBalance,
    financeStartLevel,
    financeStartedOn,
    pipCompanion,
    pipName,
    onboardingDone,
    profileName,
    focusAreas,
    profileTitle,
    pipEquipNeck,
    pipEquipBack,
    pipEquipHeld,
    groveHidden,
  ];

  /// Keys cleared when the database is upgraded to schema v2: v1 progress
  /// counters (progress is now derived from records) plus finance settings
  /// whose meaning changed (currency symbol → ISO code, targets scaled by
  /// purchasing power, onboarding start level recomputed).
  static const List<String> resetOnV2Upgrade = [
    'xp.total',
    'xp.category.finances',
    'xp.category.health',
    'xp.category.habits',
    'xp.category.custom',
    'health.activity.level',
    'health.activity.progress_days',
    'health.activity.last_date',
    'finance.level',
    'finance.currency.symbol',
    'finance.budget.spending',
    'finance.goal.savings',
    'finance.onboarding.done',
    'finance.onboarding.income',
    'finance.onboarding.balance',
    'app.onboarding_complete',
    'app.theme_mode',
    'sync.last_at',
  ];
}
