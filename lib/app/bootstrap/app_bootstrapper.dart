import 'package:flutter/material.dart';

import '../../app/di/service_locator.dart';
import '../../core/firebase/firebase_bootstrap.dart';
import '../../l10n/l10n.dart';
import '../app.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

class AppBootstrapper extends StatefulWidget {
  const AppBootstrapper({super.key});

  @override
  State<AppBootstrapper> createState() => _AppBootstrapperState();
}

class _AppBootstrapperState extends State<AppBootstrapper> {
  late final Future<void> _bootstrapFuture = _bootstrap();

  Future<void> _bootstrap() async {
    await FirebaseBootstrap.init();
    await setupServiceLocator();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _bootstrapFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) {
            return StartupShell.failed(error: snapshot.error);
          }
          return const LevelingSoloApp();
        }
        return const StartupShell.loading();
      },
    );
  }
}

/// App chrome for the start-up screens (loading, or a start-up failure),
/// always in Night: settings are not loaded yet.
///
/// It uses `builder` and no `home`, so no Navigator exists yet: on the web a
/// Navigator would report "/" and overwrite the URL the app was opened with
/// (breaking deep links such as /account/delete) before the router exists.
class StartupShell extends StatelessWidget {
  const StartupShell.loading({super.key}) : failed = false, error = null;

  const StartupShell.failed({super.key, this.error}) : failed = true;

  /// Whether start-up failed (shows [error]) rather than still loading.
  final bool failed;
  final Object? error;

  static final ThemeData _theme = AppTheme.night();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: L10n.delegates,
      supportedLocales: L10n.supportedLocales,
      theme: _theme,
      builder: (_, _) => failed
          ? _BootstrapErrorView(error: error)
          : const _BootstrapLoadingView(),
    );
  }
}

const AppTokens _t = AppTokens.night;

class _BootstrapLoadingView extends StatelessWidget {
  const _BootstrapLoadingView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: _t.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt_rounded, size: 64, color: _t.mana),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.appTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.display,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: _t.text,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: 160,
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                    color: _t.mana,
                    backgroundColor: _t.raised,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.appStartingUp,
                  style: TextStyle(
                    fontFamily: AppTypography.sans,
                    fontSize: 14,
                    color: _t.text2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BootstrapErrorView extends StatelessWidget {
  const _BootstrapErrorView({this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _t.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 56, color: _t.danger),
                const SizedBox(height: AppSpacing.md),
                Text(
                  context.l10n.appStartupFailed,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.display,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: _t.text,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  error?.toString() ?? context.l10n.appUnknownError,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.sans,
                    fontSize: 14,
                    color: _t.text2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
