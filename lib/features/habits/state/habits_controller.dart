import 'package:just_signals/just_signals.dart';

import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/life_category.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/services/notification_service.dart';
import '../data/habit.dart';
import '../data/habit_repository.dart';

/// Reactive controller orchestrating the Habits feature: loading, completion,
/// streak math, level progression, the "never miss twice" nudge, reminders and
/// XP rewards.
class HabitsController {
  HabitsController({
    required HabitRepository repository,
    required XpEngine xpEngine,
    required NotificationService notifications,
    required SyncService sync,
  }) : _repo = repository,
       _xp = xpEngine,
       _notifications = notifications,
       _sync = sync;

  final HabitRepository _repo;
  final XpEngine _xp;
  final NotificationService _notifications;
  final SyncService _sync;

  final Signal<List<Habit>> habits = Signal<List<Habit>>([]);
  final Signal<bool> loading = Signal<bool>(false);

  int get completedToday =>
      habits.value.where((h) => h.isCompletedToday).length;

  int get totalToday => habits.value.length;

  Future<void> load() async {
    loading.value = true;
    habits.value = await _repo.getHabits();
    loading.value = false;
  }

  Future<Habit> addHabit(Habit habit) async {
    final created = await _repo.create(habit);
    await _scheduleReminder(created);
    await load();
    unawaitedSync();
    return created;
  }

  Future<void> editHabit(Habit habit) async {
    final updated = habit.copyWith(
      updatedAt: DateTime.now().toIso8601String(),
      synced: false,
    );
    await _repo.update(updated);
    await _scheduleReminder(updated);
    await load();
    unawaitedSync();
  }

  Future<void> archiveHabit(Habit habit) async {
    if (habit.id == null) return;
    await _repo.archive(habit.id!);
    await _notifications.cancel(habit.id!);
    await load();
  }

  /// Marks [habit] complete for today: updates streak + level progress, writes
  /// a log, awards XP and flags the row for sync.
  Future<void> completeToday(Habit habit) async {
    if (habit.id == null || habit.isCompletedToday) return;

    final today = todayKey();
    final yesterday = dateKey(DateTime.now().subtract(const Duration(days: 1)));

    final continuesStreak = habit.lastCompletedDate == yesterday;
    final newStreak = continuesStreak ? habit.currentStreak + 1 : 1;
    final newLongest = newStreak > habit.longestStreak
        ? newStreak
        : habit.longestStreak;

    final updated = habit.copyWith(
      currentStreak: newStreak,
      longestStreak: newLongest,
      levelProgressDays: habit.levelProgressDays + 1,
      lastCompletedDate: today,
      updatedAt: DateTime.now().toIso8601String(),
      synced: false,
    );

    await _repo.update(updated);
    await _repo.addLog(
      HabitLog(
        habitId: habit.id!,
        date: today,
        completed: true,
        levelAtCompletion: habit.level,
      ),
    );

    await _xp.award(_xpReward(habit), category: LifeCategory.habits);
    await load();
    unawaitedSync();
  }

  /// Advances a habit to the next level once its progress threshold is met.
  Future<void> levelUp(Habit habit) async {
    if (!habit.canLevelUp) return;
    final next = habit.level + 1;
    final updated = habit.copyWith(
      level: next,
      levelProgressDays: 0,
      targetMinutes: habit.levelInfo.suggestedMinutes,
      updatedAt: DateTime.now().toIso8601String(),
      synced: false,
    );
    await _repo.update(updated);
    await _xp.award(50 * next, category: LifeCategory.habits);
    await load();
    unawaitedSync();
  }

  /// Number of consecutive missed days. >= 2 should trigger the
  /// "never miss twice" nudge to drop a level rather than break the chain.
  int missedConsecutiveDays(Habit habit) {
    if (habit.lastCompletedDate.isEmpty) return 0;
    final last = DateTime.tryParse(habit.lastCompletedDate);
    if (last == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDay = DateTime(last.year, last.month, last.day);
    final diff = today.difference(lastDay).inDays;
    return diff <= 0
        ? 0
        : diff - 1; // today not yet done doesn't count as missed
  }

  bool needsNeverMissTwiceNudge(Habit habit) =>
      missedConsecutiveDays(habit) >= 2;

  int _xpReward(Habit habit) => 10 * habit.level;

  Future<void> _scheduleReminder(Habit habit) async {
    if (habit.id == null) return;
    if (habit.hasReminder) {
      await _notifications.scheduleDailyReminder(
        id: habit.id!,
        title: 'Keep your streak alive 🔥',
        body: '${habit.name} — ${habit.levelInfo.title}',
        hour: habit.reminderHour,
        minute: habit.reminderMinute,
      );
    } else {
      await _notifications.cancel(habit.id!);
    }
  }

  void unawaitedSync() {
    // Fire-and-forget; sync is best-effort and offline-safe.
    _sync.pushHabits();
  }
}
