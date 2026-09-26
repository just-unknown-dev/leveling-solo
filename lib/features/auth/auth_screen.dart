import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_typography.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/pixel_art.dart';
import '../../shared/widgets/pixel_stars.dart';
import 'auth_controller.dart';
import 'auth_return.dart';

/// Sign in or create an account. Guest sessions start automatically; signing
/// in keeps everything logged so far (the guest is upgraded or merged).
///
/// When the router sent the user here (`/auth?from=<location>`), continuing
/// goes back to that location; otherwise the screen closes (or opens Today).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.from});

  /// Where to return afterwards; defaults to the route's `from` parameter.
  final String? from;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _showPassword = false;

  late final AuthController _auth = JustDi.get<AuthController>();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// The `from` parameter of the current `/auth` location, if any.
  String? _routeFrom() {
    final router = GoRouter.maybeOf(context);
    if (router == null) return null;
    final uri = router.routerDelegate.currentConfiguration.uri;
    return uri.path == Routes.auth ? uri.queryParameters['from'] : null;
  }

  void _leave() {
    final target = authReturnLocation(widget.from ?? _routeFrom());
    if (target != null) {
      context.go(target);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.today);
    }
  }

  Future<void> _continueAsGuest() async {
    if (_auth.currentUser.value == null) {
      await _auth.signInAnonymously();
    }
    if (mounted) _leave();
  }

  Future<void> _submit() async {
    final ok = _register
        ? await _auth.registerWithEmail(_email.text, _password.text)
        : await _auth.signInWithEmail(_email.text, _password.text);
    if (ok && mounted) _leave();
  }

  Future<void> _google() async {
    final ok = await _auth.signInWithGoogle();
    if (ok && mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final cloudEnabled = _auth.cloudAvailable;
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: context.canPop() ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SignalBuilder<bool>(
                signal: _auth.isBusy,
                builder: (context, busy, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PixelStars(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        child: Column(
                          children: [
                            PixelIcon(PixelGlyph.bolt, color: t.mana, size: 48),
                            const SizedBox(height: AppSpacing.md),
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.appTitle,
                                textAlign: TextAlign.center,
                                style: text.headlineMedium!.copyWith(
                                  fontFamily: AppTypography.display,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.authIntro,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium!.copyWith(color: t.text2),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (cloudEnabled) ...[
                      OutlinedButton.icon(
                        onPressed: busy ? null : _google,
                        icon: const Icon(Icons.account_circle_rounded),
                        label: Text(l10n.authContinueWithGoogle),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _OrDivider(label: l10n.authOr),
                      const SizedBox(height: AppSpacing.md),
                      GlassCard(child: _emailForm(busy)),
                      const SizedBox(height: AppSpacing.md),
                    ] else
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(
                          l10n.authAccountsUnavailable,
                          textAlign: TextAlign.center,
                          style: text.bodySmall!.copyWith(color: t.muted),
                        ),
                      ),
                    TextButton(
                      onPressed: busy ? null : _continueAsGuest,
                      child: Text(l10n.authContinueAsGuest),
                    ),
                    Text(
                      l10n.authGuestNote,
                      textAlign: TextAlign.center,
                      style: text.bodySmall!.copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emailForm(bool busy) {
    final l10n = context.l10n;
    final t = context.tokens;
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: l10n.authEmailLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _password,
            obscureText: !_showPassword,
            textInputAction: TextInputAction.done,
            autofillHints: [
              _register ? AutofillHints.newPassword : AutofillHints.password,
            ],
            onSubmitted: busy ? null : (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.authPasswordLabel,
              suffixIcon: IconButton(
                tooltip: _showPassword
                    ? l10n.authHidePassword
                    : l10n.authShowPassword,
                onPressed: () => setState(() => _showPassword = !_showPassword),
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SignalBuilder<String?>(
            signal: _auth.errorMessage,
            builder: (context, error, _) => error == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      error,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall!.copyWith(color: t.danger),
                    ),
                  ),
          ),
          FilledButton(
            onPressed: busy ? null : _submit,
            child: Text(
              busy
                  ? l10n.authPleaseWait
                  : _register
                  ? l10n.authCreateAccount
                  : l10n.authSignIn,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => setState(() => _register = !_register),
            child: Text(
              _register ? l10n.authHaveAccount : l10n.authCreateNewAccount,
            ),
          ),
        ],
      ),
    );
  }
}

/// A hairline with a word in the middle ("or").
class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Expanded(child: Divider(color: t.line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: t.muted),
          ),
        ),
        Expanded(child: Divider(color: t.line)),
      ],
    );
  }
}
