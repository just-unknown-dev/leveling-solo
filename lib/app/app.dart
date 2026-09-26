import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../core/data/database/app_database.dart';
import '../core/game/game_host.dart';
import '../core/settings/app_settings.dart';
import '../features/celebrate/ui/celebration_host.dart';
import '../l10n/l10n.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root application widget.
class LevelingSoloApp extends StatefulWidget {
  const LevelingSoloApp({super.key, this.initialLocation});

  /// Where to start instead of the launch route (tests and previews).
  final String? initialLocation;

  @override
  State<LevelingSoloApp> createState() => _LevelingSoloAppState();
}

class _LevelingSoloAppState extends State<LevelingSoloApp> {
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
  );
  final AppSettings _settings = JustDi.get<AppSettings>();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<Object>? _saveErrors;
  DateTime? _lastSaveErrorShown;

  static final ThemeData _day = AppTheme.day();
  static final ThemeData _night = AppTheme.night();

  @override
  void initState() {
    super.initState();
    final appDb = JustDi.get<AppDatabase>();
    _saveErrors = appDb.db.persistenceErrors.listen((_) => _onSaveError());
    // Start the game engine shortly after launch, off the first frame.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => JustDi.getOrNull<GameHost>()?.scheduleWarmUp(),
    );
    if (appDb.recoveredFromUnreadable) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _notify(L10n.current.appDataResetNotice),
      );
    }
  }

  @override
  void dispose() {
    _saveErrors?.cancel();
    _router.dispose();
    super.dispose();
  }

  /// Save failures are retried on the next write; tell the user at most
  /// once a minute.
  void _onSaveError() {
    final now = DateTime.now();
    final last = _lastSaveErrorShown;
    if (last != null && now.difference(last) < const Duration(minutes: 1)) {
      return;
    }
    _lastSaveErrorShown = now;
    _notify(L10n.current.appSaveFailedNotice);
  }

  void _notify(String message) {
    _messenger.currentState?.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 8)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SignalBuilder<AppThemeMode>(
      signal: _settings.themeMode,
      builder: (context, mode, _) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: _day,
        darkTheme: _night,
        themeMode: themeModeFor(mode),
        routerConfig: _router,
        scaffoldMessengerKey: _messenger,
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        builder: (context, child) {
          L10n.update(Localizations.localeOf(context), context.l10n);
          return CelebrationHost(child: child ?? const SizedBox.shrink());
        },
      ),
    );
  }
}

/// The Material theme mode for the user's Night/Day choice.
ThemeMode themeModeFor(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => ThemeMode.system,
  AppThemeMode.night => ThemeMode.dark,
  AppThemeMode.day => ThemeMode.light,
};
