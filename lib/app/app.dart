import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../core/data/database/app_database.dart';
import '../l10n/l10n.dart';
import '../shared/widgets/level_up_overlay.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root application widget.
class LevelingSoloApp extends StatefulWidget {
  const LevelingSoloApp({super.key});

  @override
  State<LevelingSoloApp> createState() => _LevelingSoloAppState();
}

class _LevelingSoloAppState extends State<LevelingSoloApp> {
  late final GoRouter _router = buildRouter();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<Object>? _saveErrors;
  DateTime? _lastSaveErrorShown;

  @override
  void initState() {
    super.initState();
    final appDb = JustDi.get<AppDatabase>();
    _saveErrors = appDb.db.persistenceErrors.listen((_) => _onSaveError());
    if (appDb.recoveredFromUnreadable) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _notify(L10n.current.appDataResetNotice),
      );
    }
  }

  @override
  void dispose() {
    _saveErrors?.cancel();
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
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: _router,
      scaffoldMessengerKey: _messenger,
      localizationsDelegates: L10n.delegates,
      supportedLocales: L10n.supportedLocales,
      builder: (context, child) {
        L10n.update(Localizations.localeOf(context), context.l10n);
        return LevelUpOverlay(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
