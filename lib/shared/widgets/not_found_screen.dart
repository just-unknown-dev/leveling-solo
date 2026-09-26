import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../l10n/l10n.dart';

/// Shown for unknown routes and for links to records that no longer exist.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.message});

  /// What is missing; defaults to "This page does not exist."
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sharedNotFoundTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.explore_off_rounded, size: 56, color: t.muted),
              const SizedBox(height: AppSpacing.md),
              Text(
                message ?? l10n.sharedPageNotFound,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge!.copyWith(color: t.text2),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => context.go(Routes.today),
                child: Text(l10n.appBackToToday),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
