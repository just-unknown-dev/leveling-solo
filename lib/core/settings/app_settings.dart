import 'package:just_signals/just_signals.dart';

import '../data/storage/kv_service.dart';
import '../data/storage/storage_keys.dart';

/// How the app picks Night or Day.
enum AppThemeMode { system, night, day }

/// User preferences as signals, backed by [KvService].
///
/// Theme, sound and haptics stay on this device; the companion, Pip's name
/// and onboarding are synced (see [StorageKeys.syncedSettings]).
class AppSettings {
  AppSettings(this._kv);

  final KvService _kv;

  final Signal<AppThemeMode> themeMode = Signal<AppThemeMode>(
    AppThemeMode.system,
  );

  /// Sound effects are off until the user turns them on.
  final Signal<bool> sound = Signal<bool>(false);
  final Signal<bool> haptics = Signal<bool>(true);

  /// Whether Pip shows up with a line on screens.
  final Signal<bool> companion = Signal<bool>(true);
  final Signal<String> pipName = Signal<String>(defaultPipName);

  /// Whether the welcome flow has been finished (the router shows /welcome
  /// until it is).
  final Signal<bool> onboardingDone = Signal<bool>(false);

  static const String defaultPipName = 'Pip';

  Future<void> load() async {
    final mode = await _kv.readString(StorageKeys.themeMode);
    themeMode.value =
        AppThemeMode.values.asNameMap()[mode] ?? AppThemeMode.system;
    sound.value = await _kv.readBool(StorageKeys.soundOn);
    haptics.value = await _kv.readBool(
      StorageKeys.hapticsOn,
      defaultValue: true,
    );
    companion.value = await _kv.readBool(
      StorageKeys.pipCompanion,
      defaultValue: true,
    );
    final name = (await _kv.readString(StorageKeys.pipName))?.trim();
    pipName.value = name == null || name.isEmpty ? defaultPipName : name;
    onboardingDone.value = await _kv.readBool(StorageKeys.onboardingDone);
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    themeMode.value = mode;
    await _kv.writeString(StorageKeys.themeMode, mode.name);
  }

  Future<void> setSound(bool on) async {
    sound.value = on;
    await _kv.writeBool(StorageKeys.soundOn, on);
  }

  Future<void> setHaptics(bool on) async {
    haptics.value = on;
    await _kv.writeBool(StorageKeys.hapticsOn, on);
  }

  Future<void> setCompanion(bool on) async {
    companion.value = on;
    await _kv.writeBool(StorageKeys.pipCompanion, on);
  }

  Future<void> setPipName(String name) async {
    final cleaned = name.trim();
    pipName.value = cleaned.isEmpty ? defaultPipName : cleaned;
    await _kv.writeString(StorageKeys.pipName, pipName.value);
  }

  Future<void> setOnboardingDone(bool done) async {
    onboardingDone.value = done;
    await _kv.writeBool(StorageKeys.onboardingDone, done);
  }
}
