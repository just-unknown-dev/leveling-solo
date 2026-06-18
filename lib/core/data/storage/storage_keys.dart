/// Centralized string keys for key-value storage to avoid typos.
abstract final class StorageKeys {
  static const String totalXp = 'xp.total';
  static String categoryXp(String category) => 'xp.category.$category';

  static const String onboardingComplete = 'app.onboarding_complete';
  static const String themeMode = 'app.theme_mode';
  static const String lastSyncAt = 'sync.last_at';
  static const String localUserId = 'auth.local_uid';
}
