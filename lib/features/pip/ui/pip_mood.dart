import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart';

/// A brief mood flash for Pip: after a quest is done Pip cheers for about a
/// second, then goes back to the expression of its current line.
///
/// Hold one per screen and dispose it with the screen (that also cancels a
/// running flash). Widgets show [resolve] of their own expression.
class PipMood extends ValueNotifier<PipExpression?> {
  PipMood() : super(null);

  /// How long a cheer lasts.
  static const Duration cheerDuration = Duration(seconds: 1);

  Timer? _timer;

  /// Pip cheers for [duration].
  void cheer({Duration duration = cheerDuration}) =>
      flash(PipExpression.cheer, duration: duration);

  /// Shows [expression] for [duration], replacing a flash in progress.
  void flash(PipExpression expression, {Duration duration = cheerDuration}) {
    _timer?.cancel();
    value = expression;
    _timer = Timer(duration, () {
      _timer = null;
      value = null;
    });
  }

  /// The expression to show: the flash while it runs, else [base].
  PipExpression resolve(PipExpression base) => value ?? base;

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
