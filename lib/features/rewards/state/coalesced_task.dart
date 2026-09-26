import 'dart:async';

import 'package:flutter/foundation.dart';

/// Starts [future] without awaiting it; failures are logged, never thrown
/// (background refreshes must not crash the app).
void runInBackground(Future<void> future, String owner) => unawaited(
  future.catchError((Object error, StackTrace stack) {
    debugPrint('$owner: $error\n$stack');
  }),
);

/// Runs an async task so that overlapping requests coalesce.
///
/// A request made while the task is running schedules exactly one more run,
/// and every caller's future completes after a run that started after its
/// request, so awaiting [call] always observes the latest data.
class CoalescedTask {
  CoalescedTask(this._task);

  final Future<void> Function() _task;
  Future<void>? _running;
  bool _again = false;

  bool get isRunning => _running != null;

  Future<void> call() {
    _again = true;
    return _running ??= _loop();
  }

  Future<void> _loop() async {
    try {
      while (_again) {
        _again = false;
        await _task();
      }
    } finally {
      _running = null;
    }
  }
}

/// Runs tasks one at a time, in call order (guards double taps).
class SerialQueue {
  Future<void> _tail = Future.value();

  Future<T> run<T>(Future<T> Function() task) {
    final result = _tail.then((_) => task());
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
