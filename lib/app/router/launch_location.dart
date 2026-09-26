import 'package:flutter/widgets.dart';

/// The route the app was opened with (a web URL or an Android deep link).
///
/// Captured in `main()` before anything builds a Navigator: the start-up
/// screens run before the router exists, and on the web the first Navigator
/// to build would otherwise report "/" and replace the URL.
abstract final class LaunchLocation {
  static String? _initial;

  /// The launch route, or null when the app was opened at its root.
  static String? get initial => _initial;

  static void capture() {
    final name = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    _initial = name.isEmpty || name == '/' ? null : name;
  }
}
