/// Centralized string keys for key-value storage to avoid typos.
abstract final class StorageKeys {
  static const String totalXp = 'xp.total';
  static String categoryXp(String category) => 'xp.category.$category';

  static const String onboardingComplete = 'app.onboarding_complete';
  static const String themeMode = 'app.theme_mode';
  static const String lastSyncAt = 'sync.last_at';
  static const String localUserId = 'auth.local_uid';

  // Health — nutrition targets and activity progression.
  static const String dailyCalorieTarget = 'health.target.calories';
  static const String dailyProteinTarget = 'health.target.protein';
  static const String activityLevel = 'health.activity.level';
  static const String activityProgressDays = 'health.activity.progress_days';
  static const String lastActiveDate = 'health.activity.last_date';
}
