import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/l10n.dart';

/// Wraps [FlutterLocalNotificationsPlugin] for scheduling habit reminders
/// (repeating) and meal-plan reminders (one day at a time).
///
/// Gracefully no-ops on web (where the plugin is unsupported) so the rest of
/// the app can call it unconditionally.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  bool get isSupported => !kIsWeb;

  Future<void> init() async {
    if (!isSupported) return;
    tz.initializeTimeZones();
    await _configureLocalTimezone();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: darwin);
    await _plugin.initialize(settings);
    _ready = true;
  }

  /// Points `tz.local` at the device timezone. Without this the timezone
  /// package defaults to UTC and reminders fire at the wrong wall-clock time.
  Future<void> _configureLocalTimezone() async {
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (e) {
      debugPrint('NotificationService: could not resolve local timezone. $e');
    }
  }

  /// Whether the system currently lets the app post notifications.
  Future<bool> areEnabled() async {
    if (!isSupported || !_ready) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return true;
    return await android.areNotificationsEnabled() ?? false;
  }

  /// Shows the system permission prompt. Call only after explaining why
  /// (when the user sets a reminder), never at startup.
  Future<bool> requestPermission() async {
    if (!isSupported || !_ready) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  /// Channel name and description show in the system settings, so they
  /// follow the app language at the time a reminder is scheduled.
  static NotificationDetails get _habitDetails => NotificationDetails(
    android: AndroidNotificationDetails(
      'habit_reminders',
      L10n.current.notifyChannelHabitsName,
      channelDescription: L10n.current.notifyChannelHabitsDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  static NotificationDetails get _mealDetails => NotificationDetails(
    android: AndroidNotificationDetails(
      'meal_reminders',
      L10n.current.notifyChannelMealsName,
      channelDescription: L10n.current.notifyChannelMealsDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  /// Schedules a single meal reminder at [hour]:[minute] local time on
  /// [date]. Returns false (and schedules nothing) when that moment is less
  /// than a minute away or past, or when reminders are unsupported.
  Future<bool> scheduleMealReminder({
    required int id,
    required String title,
    required String body,
    required LocalDate date,
    required int hour,
    required int minute,
  }) async {
    if (!isSupported || !_ready) return false;
    // Wall-clock time on that date, so daylight-saving changes keep it.
    final when = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    );
    final soonest = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 1));
    if (when.isBefore(soonest)) return false;
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        _mealDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return true;
    } catch (e) {
      debugPrint('NotificationService: meal reminder $id not scheduled. $e');
      return false;
    }
  }

  /// Schedules a daily reminder at [hour]:[minute] for the given [id].
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) => _schedule(
    id: id,
    title: title,
    body: body,
    when: _nextInstanceOf(hour, minute),
    repeat: DateTimeComponents.time,
  );

  /// Schedules a reminder every [weekday] (1 = Monday) at [hour]:[minute].
  Future<void> scheduleWeeklyReminder({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
  }) => _schedule(
    id: id,
    title: title,
    body: body,
    when: _nextInstanceOf(hour, minute, weekday: weekday),
    repeat: DateTimeComponents.dayOfWeekAndTime,
  );

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required DateTimeComponents repeat,
  }) async {
    if (!isSupported || !_ready) return;
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      _habitDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: repeat,
    );
  }

  Future<void> cancel(int id) async {
    if (!isSupported || !_ready) return;
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() async {
    if (!isSupported || !_ready) return;
    await _plugin.cancelAll();
  }

  /// Next local [hour]:[minute] (on [weekday] if given). Uses calendar
  /// arithmetic so the wall-clock time survives daylight-saving changes.
  tz.TZDateTime _nextInstanceOf(int hour, int minute, {int? weekday}) {
    final now = tz.TZDateTime.now(tz.local);
    for (var offset = 0; offset <= 7; offset++) {
      final candidate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + offset,
        hour,
        minute,
      );
      if (candidate.isBefore(now)) continue;
      if (weekday != null && candidate.weekday != weekday) continue;
      return candidate;
    }
    return tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day + 1,
      hour,
      minute,
    );
  }
}
