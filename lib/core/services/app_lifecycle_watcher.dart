import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

/// Watches the calendar day and the app lifecycle.
///
/// [today] changes at local midnight and when the app resumes on a new day,
/// so "today" views never go stale. [onResumed] and [onPaused] let the app
/// sync when it comes back and save to disk before the OS may kill it.
class AppLifecycleWatcher with WidgetsBindingObserver {
  AppLifecycleWatcher({
    required Clock clock,
    this.onDayChanged,
    this.onResumed,
    this.onPaused,
  }) : _clock = clock,
       today = Signal<LocalDate>(clock.today());

  final Clock _clock;
  final Future<void> Function(LocalDate today)? onDayChanged;
  final Future<void> Function()? onResumed;
  final Future<void> Function()? onPaused;

  /// The current local date.
  final Signal<LocalDate> today;

  Timer? _midnight;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
  }

  void stop() {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(checkDay());
        _scheduleMidnight();
        if (onResumed != null) unawaited(onResumed!());
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (onPaused != null) unawaited(onPaused!());
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  /// Updates [today] if the date has changed since the last check.
  Future<void> checkDay() async {
    final now = _clock.today();
    if (now == today.value) return;
    today.value = now;
    await onDayChanged?.call(now);
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = _clock.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    // A second past midnight, so the new date is certain.
    final wait = next.difference(now) + const Duration(seconds: 1);
    _midnight = Timer(wait, () {
      unawaited(checkDay());
      _scheduleMidnight();
    });
  }
}
