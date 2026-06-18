import 'package:just_signals/just_signals.dart';

import '../data/storage/kv_service.dart';
import '../data/storage/storage_keys.dart';
import 'level_thresholds.dart';
import 'life_category.dart';

/// Reactive XP/level engine that feeds the unified profile level.
///
/// XP earned in any [LifeCategory] contributes to a single global level while
/// per-category XP is tracked separately so each area can show its own
/// progression. State is persisted via [KvService] so it survives restarts.
class XpEngine {
  XpEngine(this._kv);

  final KvService _kv;

  final Signal<int> totalXp = Signal<int>(0);
  final Signal<LevelProgress> progress = Signal<LevelProgress>(
    LevelProgress.zero,
  );

  /// Per-category cumulative XP (category name -> xp).
  final Signal<Map<String, int>> categoryXp = Signal<Map<String, int>>({});

  /// Loads persisted XP from storage.
  Future<void> load() async {
    final total = await _kv.readInt(StorageKeys.totalXp) ?? 0;
    final categoryMap = <String, int>{};
    for (final category in LifeCategory.values) {
      final value = await _kv.readInt(StorageKeys.categoryXp(category.name));
      if (value != null) categoryMap[category.name] = value;
    }
    totalXp.value = total;
    categoryXp.value = categoryMap;
    progress.value = LevelThresholds.resolve(total);
  }

  /// Awards [amount] XP attributed to [category]. Returns the new progress.
  Future<LevelProgress> award(
    int amount, {
    required LifeCategory category,
  }) async {
    if (amount <= 0) return progress.value;

    final previousLevel = progress.value.level;
    final newTotal = totalXp.value + amount;
    totalXp.value = newTotal;

    final updated = Map<String, int>.from(categoryXp.value);
    updated[category.name] = (updated[category.name] ?? 0) + amount;
    categoryXp.value = updated;

    final newProgress = LevelThresholds.resolve(newTotal);
    progress.value = newProgress;

    await _kv.writeInt(StorageKeys.totalXp, newTotal);
    await _kv.writeInt(
      StorageKeys.categoryXp(category.name),
      updated[category.name]!,
    );

    leveledUp.value = newProgress.level > previousLevel;
    return newProgress;
  }

  /// Pulses true on the frame a level-up happens so the UI can celebrate.
  final Signal<bool> leveledUp = Signal<bool>(false);

  int xpForCategory(LifeCategory category) =>
      categoryXp.value[category.name] ?? 0;

  void acknowledgeLevelUp() => leveledUp.value = false;
}
