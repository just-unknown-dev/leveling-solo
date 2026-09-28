import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/services/notification_service.dart';
import '../../../l10n/l10n.dart';
import '../../rewards/state/coalesced_task.dart';
import '../domain/health_framework.dart';
import 'health_controller.dart';
import 'meal_plan_controller.dart';

/// Meal-time reminders for the meal plan: at each meal's time, a nudge when
/// that meal is planned and not logged yet.
///
/// Settings are per device (a phone and a tablet should not both ring) and
/// cleared on sign-out: [enabled] (off until the user turns it on) and a
/// time per meal ([times]).
///
/// Reminders are one-shot notifications for today and the next two days
/// (at most 12), rebuilt by [reschedule] whenever the plan, today's food
/// log, the settings, the day or the app language change: meals not
/// planned, already logged today (any entry of that type), switched off or
/// already past are skipped. They use the reserved ids [firstId] to
/// [lastId], all cancelled before each rebuild.
///
/// For the settings UI:
/// * [enabled] and [times] (minutes after midnight, `null` = off for that
///   meal) are the current values;
/// * [setEnabled] and [setTime] change them (ask for the notification
///   permission with `NotificationService.requestPermission` before turning
///   reminders on);
/// * [isSupported] is false where reminders cannot be shown (web).
class MealReminderScheduler {
  MealReminderScheduler({
    required MealPlanController plan,
    required HealthController health,
    required NotificationService notifications,
    required KvService kv,
    required Clock clock,
    ValueListenable<LocalDate>? today,
    ValueListenable<String>? language,
    ValueListenable<int>? dataEpoch,
    Duration debounce = const Duration(milliseconds: 300),
  }) : _plan = plan,
       _health = health,
       _notifications = notifications,
       _kv = kv,
       _clock = clock,
       _today = today,
       _language = language,
       _dataEpoch = dataEpoch,
       _debounce = debounce,
       _loadedEpoch = dataEpoch?.value {
    for (final source in _sources) {
      source.addListener(_schedule);
    }
  }

  final MealPlanController _plan;
  final HealthController _health;
  final NotificationService _notifications;
  final KvService _kv;
  final Clock _clock;
  final ValueListenable<LocalDate>? _today;
  final ValueListenable<String>? _language;
  final ValueListenable<int>? _dataEpoch;
  final Duration _debounce;

  /// Default reminder times, in minutes after midnight (`null` = off):
  /// breakfast 8:30, lunch 13:00, dinner 20:00, no snack reminder.
  static const Map<MealType, int?> defaultTimes = {
    MealType.breakfast: 8 * 60 + 30,
    MealType.lunch: 13 * 60,
    MealType.dinner: 20 * 60,
    MealType.snack: null,
  };

  /// Days with reminders: today and the next two.
  static const int horizonDays = 3;

  /// The reserved notification ids: 4 days (by epoch day) × 4 meals.
  static const int firstId = 2100000000;
  static const int lastId = firstId + 15;

  /// The notification id of [meal]'s reminder on [date].
  static int idFor(LocalDate date, MealType meal) =>
      firstId + (_epoch.daysUntil(date) % 4) * 4 + meal.index;

  static final LocalDate _epoch = LocalDate(1970, 1, 1);

  /// Whether meal reminders are on (per device; off by default).
  final Signal<bool> enabled = Signal<bool>(false);

  /// Reminder time per meal in minutes after midnight; `null` = no reminder
  /// for that meal. See [defaultTimes].
  final Signal<Map<MealType, int?>> times = Signal<Map<MealType, int?>>(
    defaultTimes,
  );

  /// Whether reminders can be shown on this platform (false on web).
  bool get isSupported => _notifications.isSupported;

  late final List<Listenable> _sources = [
    _plan.revision,
    _health.todayFood,
    ?_today,
    ?_language,
  ];

  late final CoalescedTask _task = CoalescedTask(_run);
  Timer? _timer;
  bool _queued = false;
  bool _disposed = false;
  int? _loadedEpoch;

  /// Reads the settings, then [reschedule]s.
  Future<void> load() async {
    final on = await _kv.readBool(StorageKeys.mealRemindersOn);
    final read = <MealType, int?>{};
    for (final meal in MealType.values) {
      final stored = await _kv.readInt(StorageKeys.mealReminderTime(meal.name));
      read[meal] = stored == null
          ? defaultTimes[meal]
          : (stored < 0 ? null : stored);
    }
    _loadedEpoch = _dataEpoch?.value;
    enabled.value = on;
    times.value = Map.unmodifiable(read);
    await reschedule();
  }

  /// Turns meal reminders on or off (this device only).
  Future<void> setEnabled(bool on) async {
    enabled.value = on;
    await _kv.writeBool(StorageKeys.mealRemindersOn, on);
    await reschedule();
  }

  /// Sets [meal]'s reminder time in [minutes] after midnight (0..1439), or
  /// switches that meal's reminder off with `null`. Throws [ArgumentError]
  /// for a time outside the day.
  Future<void> setTime(MealType meal, int? minutes) async {
    if (minutes != null && (minutes < 0 || minutes >= 24 * 60)) {
      throw ArgumentError.value(minutes, 'minutes', 'not a time of day');
    }
    times.value = Map.unmodifiable({...times.value, meal: minutes});
    await _kv.writeInt(StorageKeys.mealReminderTime(meal.name), minutes ?? -1);
    await reschedule();
  }

  /// Rebuilds the scheduled reminders now. Overlapping calls coalesce; the
  /// returned future completes after a rebuild that started after the call.
  Future<void> reschedule() => _task();

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    for (final source in _sources) {
      source.removeListener(_schedule);
    }
  }

  /// Debounces a burst of changes (a reload touches several sources) into
  /// one rebuild.
  void _schedule() {
    if (_disposed) return;
    if (_debounce == Duration.zero) {
      if (_queued) return;
      _queued = true;
      scheduleMicrotask(() {
        _queued = false;
        if (!_disposed) runInBackground(reschedule(), 'MealReminderScheduler');
      });
      return;
    }
    _timer?.cancel();
    _timer = Timer(
      _debounce,
      () => runInBackground(reschedule(), 'MealReminderScheduler'),
    );
  }

  Future<void> _run() async {
    if (!isSupported) return;
    for (var id = firstId; id <= lastId; id++) {
      await _notifications.cancel(id);
    }
    // Local data was wiped since the settings were read (sign-out): wait
    // for the reload rather than scheduling the previous account's plan.
    final epoch = _dataEpoch;
    if (epoch != null && epoch.value != _loadedEpoch) return;
    if (_disposed || !enabled.value) return;

    final now = _clock.now();
    final today = _clock.today();
    final loggedToday = {
      for (final entry in _health.todayFood.value)
        if (entry.date == today) entry.mealType,
    };
    final l10n = L10n.current;
    final settings = times.value;
    for (var offset = 0; offset < horizonDays; offset++) {
      final date = today.addDays(offset);
      final plan = _plan.dayPlan(date);
      for (final meal in MealType.values) {
        final minutes = settings[meal];
        final planned = plan.meals[meal];
        if (minutes == null || planned == null) continue;
        if (offset == 0 && loggedToday.contains(meal)) continue;
        final hour = minutes ~/ 60;
        final minute = minutes % 60;
        final at = DateTime(date.year, date.month, date.day, hour, minute);
        if (!at.isAfter(now)) continue;
        await _notifications.scheduleMealReminder(
          id: idFor(date, meal),
          title: _title(meal, l10n),
          body: l10n.mealReminderBody(
            planned.items.map((i) => i.name.trim()).join(', '),
          ),
          date: date,
          hour: hour,
          minute: minute,
        );
      }
    }
  }

  static String _title(MealType meal, AppLocalizations l10n) => switch (meal) {
    MealType.breakfast => l10n.mealReminderTitleBreakfast,
    MealType.lunch => l10n.mealReminderTitleLunch,
    MealType.dinner => l10n.mealReminderTitleDinner,
    MealType.snack => l10n.mealReminderTitleSnack,
  };
}
