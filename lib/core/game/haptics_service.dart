import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../settings/app_settings.dart';

/// Haptic feedback, gated by the user's haptics setting.
///
/// No-op on the web and without [settings] (tests).
class HapticsService {
  HapticsService({AppSettings? settings}) : _settings = settings;

  final AppSettings? _settings;

  /// Whether haptics may run: the setting is on and this is not the web.
  bool get enabled => !kIsWeb && (_settings?.haptics.value ?? false);

  /// A quiet tick for taps and toggles.
  void selection() => _run(HapticFeedback.selectionClick);

  /// A light tap for completing a quest.
  void light() => _run(HapticFeedback.lightImpact);

  /// A firmer tap for level-ups and rewards.
  void medium() => _run(HapticFeedback.mediumImpact);

  /// A long, heavy tap for rank-ups.
  void heavy() => _run(HapticFeedback.heavyImpact);

  void _run(Future<void> Function() feedback) {
    if (!enabled) return;
    unawaited(
      feedback().catchError(
        (Object error) => debugPrint('HapticsService: $error'),
      ),
    );
  }
}
