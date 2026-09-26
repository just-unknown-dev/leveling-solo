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

  /// Settings that follow the user across devices (profile document).
  static const List<String> syncedSettings = [
    dailyCalorieTarget,
    dailyProteinTarget,
    monthlySpendingBudget,
    monthlySavingsGoal,
    currencyCode,
    financeOnboardingDone,
    financeMonthlyIncome,
    financeBankBalance,
    financeStartLevel,
    financeStartedOn,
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
