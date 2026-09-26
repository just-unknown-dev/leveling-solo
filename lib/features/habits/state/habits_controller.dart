import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/progress/level_event_repository.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/services/notification_service.dart';
import '../../../l10n/l10n.dart';
import '../data/habit.dart';
import '../data/habit_repository.dart';
import '../domain/habit_framework.dart';

/// Reactive controller for habits: creation and edits, daily completion,
/// level-ups (and drops), reminders and XP.
///
/// Streaks and level progress are derived from completion records via
/// [HabitRules.computeStats]; nothing is counted by hand.
class HabitsController {
  HabitsController({
    required HabitRepository repository,
    required LevelEventRepository levels,
    required XpEngine xpEngine,
    required NotificationService notifications,
    required SyncService sync,
    required Clock clock,
    required UuidV7 uuid,
    required String Function() ownerUid,
  }) : _repo = repository,
       _levels = levels,
       _xp = xpEngine,
       _notifications = notifications,
       _sync = sync,
       _clock = clock,
       _uuid = uuid,
       _ownerUid = ownerUid;

  final HabitRepository _repo;
  final LevelEventRepository _levels;
  final XpEngine _xp;
  final NotificationService _notifications;
  final SyncService _sync;
  final Clock _clock;
  final UuidV7 _uuid;
  final String Function() _ownerUid;

  final Signal<List<Habit>> habits = Signal<List<Habit>>([]);
  final Signal<Map<String, HabitStats>> stats = Signal<Map<String, HabitStats>>(
    {},
  );
  final Signal<bool> loading = Signal<bool>(false);

  Map<String, List<LocalDate>> _completions = {};

  /// Day the cached [stats] were computed for.
  LocalDate? _statsDay;

  /// Habit uids with an action in progress; guards double taps.
  final Set<String> _inFlight = {};

  LocalDate get today => _clock.today();

  /// Stats for [habit] as of today. Cached stats from an earlier day (the app
  /// stayed open past midnight) are recomputed instead of trusted.
  HabitStats statsFor(Habit habit) => _statsDay == today
      ? stats.value[habit.uid] ?? _compute(habit)
      : _compute(habit);

  /// Habits expected today (weekday habits off-schedule are excluded).
  List<Habit> get dueToday =>
      habits.value.where((h) => h.schedule.isScheduledOn(today)).toList();

  int get completedToday => dueToday.where((h) => statsFor(h).doneToday).length;

  int get totalToday => dueToday.length;

  /// Whether [habit] asks nothing of today: a weekday habit off its
  /// schedule, or a weekly habit whose target this week is already met.
  /// A habit done today is never resting.
  bool isRestingToday(Habit habit) {
    final s = statsFor(habit);
    if (s.doneToday) return false;
    return !s.isScheduledToday ||
        (s.unit == PeriodUnit.week && s.currentPeriodDone);
  }

  /// Habits that are not resting today (see [isRestingToday]), in list order.
  List<Habit> get activeToday =>
      habits.value.where((h) => !isRestingToday(h)).toList();

  /// Every date [habitUid] was completed on (for the history view).
  Set<LocalDate> completionsFor(String habitUid) =>
      (_completions[habitUid] ?? const []).toSet();

  Habit? habitByUid(String uid) =>
      habits.value.where((h) => h.uid == uid).firstOrNull;

  Future<void> load() async {
    loading.value = true;
    try {
      final active = await _repo.activeHabits();
      _completions = await _repo.completionDates(active.map((h) => h.uid));
      habits.value = active;
      _recomputeStats();
    } finally {
      loading.value = false;
    }
  }

  /// Recomputes streaks for a new day without touching storage.
  void refreshForToday() => _recomputeStats();

  /// Re-registers every active habit's reminders (they do not survive
  /// reinstalls or timezone changes).
  Future<void> rescheduleReminders() async {
    for (final habit in habits.value) {
      await _scheduleReminder(habit);
    }
  }

  Future<Habit> addHabit({
    required String name,
    required HabitCategory category,
    required HabitSchedule schedule,
    String anchor = '',
    int? targetMinutes,
    String ifThenFallback = '',
    int? reminderMinutes,
  }) async {
    final now = _clock.nowUtcIso();
    final created = await _repo.insert(
      Habit(
        uid: _uuid.next(),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        name: name,
        category: category,
        schedule: schedule,
        createdOn: today,
        levelStartedOn: today,
        anchor: anchor,
        targetMinutes:
            targetMinutes ?? HabitFramework.forLevel(1).suggestedMinutes,
        ifThenFallback: ifThenFallback,
        reminderMinutes: reminderMinutes,
      ),
    );
    await _scheduleReminder(created);
    await load();
    _syncInBackground();
    return created;
  }

  /// Saves edits to name, schedule, anchor, target and reminder. The level
  /// only changes through [levelUp] / [dropLevel].
  Future<void> editHabit(Habit edited) async {
    final current = habitByUid(edited.uid);
    if (current == null) return;
    final updated = edited
        .copyWith(level: current.level, levelStartedOn: current.levelStartedOn)
        .withMeta(updatedAt: _clock.nowUtcIso());
    await _repo.update(updated);
    await _cancelReminders(current);
    await _scheduleReminder(updated);
    await load();
    _syncInBackground();
  }

  /// Hides [habit] from the lists (its history and XP stay); see
  /// [unarchive].
  Future<void> archiveHabit(Habit habit) async {
    final current = habitByUid(habit.uid);
    if (current == null) return;
    await _repo.setArchived(
      current.uid,
      archived: true,
      nowIso: _clock.nowUtcIso(),
    );
    await _cancelReminders(current);
    await load();
    _syncInBackground();
  }

  /// Brings an archived habit back (e.g. undoing [archiveHabit]), with its
  /// reminders.
  Future<void> unarchive(String uid) async {
    final restored = await _repo.setArchived(
      uid,
      archived: false,
      nowIso: _clock.nowUtcIso(),
    );
    if (restored == null) return;
    await _scheduleReminder(restored);
    await load();
    _syncInBackground();
  }

  /// Marks [habit] done today. Safe to call repeatedly: a completion is one
  /// record per habit per day, so XP is earned once.
  Future<void> completeToday(Habit habit) => _guard(habit, (current) async {
    if (_compute(current).doneToday) return;
    await _repo.complete(
      habit: current,
      date: today,
      ownerUid: _ownerUid(),
      nowIso: _clock.nowUtcIso(),
    );
    await _afterChange(today);
  });

  /// [completeToday] for the habit with [uid]; does nothing when it is not
  /// an active habit.
  Future<void> completeTodayByUid(String uid) async {
    final habit = habitByUid(uid);
    if (habit != null) await completeToday(habit);
  }

  /// Takes back today's completion of [habit] (a mis-tap) and the XP it
  /// earned. Does nothing when it is not done today.
  Future<void> undoCompleteToday(Habit habit) => _guard(habit, (current) async {
    final dates = await _repo.uncomplete(
      habitUid: current.uid,
      date: today,
      nowIso: _clock.nowUtcIso(),
    );
    if (dates.isEmpty) return;
    await load();
    await _xp.reconcileDays(dates);
    _syncInBackground();
  });

  /// [undoCompleteToday] for the habit with [uid].
  Future<void> undoCompleteTodayByUid(String uid) async {
    final habit = habitByUid(uid);
    if (habit != null) await undoCompleteToday(habit);
  }

  /// Advances [habit] once its level progress is met.
  Future<void> levelUp(Habit habit) => _guard(habit, (current) async {
    if (!_compute(current).canLevelUp) return;
    final next = current.level + 1;
    await _setLevel(current, next);
    await _levels.record(
      domain: LevelDomain.habit,
      subjectUid: current.uid,
      level: next,
      date: today,
      nowIso: _clock.nowUtcIso(),
    );
    await _afterChange(today);
  });

  /// Steps back one level ("never miss twice": shrink the habit instead of
  /// quitting). XP already earned for reaching levels is kept, and reaching
  /// them again pays nothing extra.
  Future<void> dropLevel(Habit habit) => _guard(habit, (current) async {
    if (!_compute(current).canDropLevel) return;
    await _setLevel(current, current.level - 1);
    await load();
    _syncInBackground();
  });

  Future<void> _setLevel(Habit habit, int level) => _repo.update(
    habit
        .copyWith(
          level: level,
          levelStartedOn: today,
          targetMinutes: HabitFramework.forLevel(level).suggestedMinutes,
        )
        .withMeta(updatedAt: _clock.nowUtcIso()),
  );

  Future<void> _guard(
    Habit habit,
    Future<void> Function(Habit current) action,
  ) async {
    if (!_inFlight.add(habit.uid)) return;
    try {
      await action(habitByUid(habit.uid) ?? habit);
    } finally {
      _inFlight.remove(habit.uid);
    }
  }

  Future<void> _afterChange(LocalDate date) async {
    await load();
    await _xp.reconcileDay(date);
    _syncInBackground();
  }

  void _recomputeStats() {
    _statsDay = today;
    stats.value = {
      for (final habit in habits.value) habit.uid: _compute(habit),
    };
  }

  HabitStats _compute(Habit habit) => HabitRules.computeStats(
    schedule: habit.schedule,
    level: habit.level,
    completions: _completions[habit.uid] ?? const [],
    createdOn: habit.createdOn,
    levelStartedOn: habit.levelStartedOn,
    today: today,
  );

  /// Notification ids: `localId * 10` for daily reminders, plus the ISO
  /// weekday (1–7) for weekday schedules.
  int _reminderBase(Habit habit) => (habit.id ?? 0) * 10;

  Future<void> _scheduleReminder(Habit habit) async {
    if (habit.id == null || !habit.hasReminder || habit.archived) return;
    final title = L10n.current.habitsReminderTitle;
    final body = L10n.current.habitsReminderBody(
      habit.name,
      habit.levelInfo.title,
    );
    final schedule = habit.schedule;
    if (schedule is WeekdaysSchedule) {
      for (final weekday in schedule.days) {
        await _notifications.scheduleWeeklyReminder(
          id: _reminderBase(habit) + weekday,
          title: title,
          body: body,
          weekday: weekday,
          hour: habit.reminderHour,
          minute: habit.reminderMinute,
        );
      }
    } else {
      await _notifications.scheduleDailyReminder(
        id: _reminderBase(habit),
        title: title,
        body: body,
        hour: habit.reminderHour,
        minute: habit.reminderMinute,
      );
    }
  }

  Future<void> _cancelReminders(Habit habit) async {
    if (habit.id == null) return;
    for (var offset = 0; offset <= 7; offset++) {
      await _notifications.cancel(_reminderBase(habit) + offset);
    }
  }

  void _syncInBackground() {
    // Fire-and-forget; sync is best-effort and offline-safe.
    _sync.pushAll();
  }
}
