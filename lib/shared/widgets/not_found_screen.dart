import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';

/// Shown for unknown routes and for links to records that no longer exist.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.message});

  /// What is missing; defaults to "This page does not exist."
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sharedNotFoundTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.explore_off_rounded,
                size: 56,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                message ?? l10n.sharedPageNotFound,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => context.go('/dashboard'),
                child: Text(l10n.sharedBackToDashboard),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
