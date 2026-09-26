import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/glass_card.dart';
import 'auth_controller.dart';

/// Sign in or create an account. Guest sessions start automatically; signing
/// in keeps everything logged so far (the guest is upgraded or merged).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;

  late final AuthController _auth = JustDi.get<AuthController>();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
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
                    const Icon(
                      Icons.bolt_rounded,
                      size: 64,
                      color: AppColors.primaryBright,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.appTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.authIntro,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (cloudEnabled) ...[
                      OutlinedButton.icon(
                        onPressed: busy ? null : _google,
                        icon: const Icon(Icons.account_circle_rounded),
                        label: Text(l10n.authContinueWithGoogle),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              decoration: InputDecoration(
                                labelText: l10n.authEmailLabel,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextField(
                              controller: _password,
                              obscureText: true,
                              autofillHints: [
                                _register
                                    ? AutofillHints.newPassword
                                    : AutofillHints.password,
                              ],
                              decoration: InputDecoration(
                                labelText: l10n.authPasswordLabel,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SignalBuilder<String?>(
                              signal: _auth.errorMessage,
                              builder: (context, error, _) => error == null
                                  ? const SizedBox.shrink()
                                  : Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.sm,
                                      ),
                                      child: Text(
                                        error,
                                        style: const TextStyle(
                                          color: AppColors.danger,
                                        ),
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
                            TextButton(
                              onPressed: () =>
                                  setState(() => _register = !_register),
                              child: Text(
                                _register
                                    ? l10n.authHaveAccount
                                    : l10n.authCreateNewAccount,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ] else
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(
                          l10n.authAccountsUnavailable,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                    TextButton(
                      onPressed: busy ? null : _continueAsGuest,
                      child: Text(l10n.authContinueAsGuest),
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
}
