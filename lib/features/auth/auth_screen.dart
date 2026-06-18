import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/firebase/firebase_bootstrap.dart';
import '../../shared/widgets/glass_card.dart';
import 'auth_controller.dart';

/// Sign-in / account screen. Anonymous (or local guest) sessions start
/// automatically; this screen lets the user upgrade to or sign into a cloud
/// account when Firebase is configured.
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

  Future<void> _continueAsGuest() async {
    if (_auth.currentUser.value == null) {
      await _auth.signInAnonymously();
    }
    if (mounted) context.go('/dashboard');
  }

  Future<void> _submit() async {
    final ok = _register
        ? await _auth.registerWithEmail(_email.text, _password.text)
        : await _auth.signInWithEmail(_email.text, _password.text);
    if (ok && mounted) context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final cloudEnabled = FirebaseBootstrap.isReady;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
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
                    'LevelingSolo',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Level up your health, habits, finances & life.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (cloudEnabled) ...[
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _password,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Password',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SignalBuilder(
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
                          SignalBuilder(
                            signal: _auth.isBusy,
                            builder: (context, busy, _) => FilledButton(
                              onPressed: busy ? null : _submit,
                              child: Text(
                                busy
                                    ? 'Please wait…'
                                    : _register
                                    ? 'Create account'
                                    : 'Sign in',
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _register = !_register),
                            child: Text(
                              _register
                                  ? 'I already have an account'
                                  : 'Create a new account',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  TextButton(
                    onPressed: _continueAsGuest,
                    child: Text(
                      cloudEnabled ? 'Continue as guest' : 'Start leveling up',
                    ),
                  ),
                  if (!cloudEnabled)
                    const Padding(
                      padding: EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(
                        'Cloud accounts unlock after running `flutterfire configure`.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
