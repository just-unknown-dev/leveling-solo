import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_database/just_database.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:just_storage/ui.dart';
import 'package:leveling_core/leveling_core.dart' show LevelProgress;

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/data/database/app_database.dart';
import '../../core/env/app_env.dart';
import '../../core/leveling/life_category.dart';
import '../../core/leveling/xp_engine.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/level_ring.dart';
import '../../shared/widgets/rank_badge.dart';
import '../auth/auth_controller.dart';

/// Profile screen: shows level, per-category XP and account state.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.get<XpEngine>();
    final auth = JustDi.get<AuthController>();
    final appDb = JustDi.get<AppDatabase>();

    // Admin tools never ship in release builds; elsewhere they need debug mode
    // or a non-prod environment.
    final showAdminTools = !kReleaseMode && (kDebugMode || !AppEnv.isProd);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: SignalBuilder<LevelProgress>(
              signal: xp.progress,
              builder: (context, progress, _) => Row(
                children: [
                  LevelRing(progress: progress, size: 96),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: SignalBuilder(
                      signal: auth.currentUser,
                      builder: (context, user, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.label ?? l10n.profileDefaultName,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            user?.isAnonymous == false
                                ? (user?.email ?? '')
                                : l10n.profileGuest,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          RankBadge(level: progress.level, showNext: true),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.profileXpByCategory,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.md),
          SignalBuilder(
            signal: xp.categoryXp,
            builder: (context, _, _) => Column(
              children: [
                for (final category in LifeCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: GlassCard(
                      child: Row(
                        children: [
                          Icon(category.icon, color: category.color),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: Text(category.title)),
                          Text(
                            l10n.commonXp(xp.xpForCategory(category)),
                            style: TextStyle(
                              color: category.color,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _LinkTile(
            icon: Icons.manage_accounts_rounded,
            title: l10n.accountTitle,
            subtitle: auth.hasAccount
                ? l10n.profileAccountSubtitleSignedIn
                : l10n.profileAccountSubtitleGuest,
            onTap: () => context.push('/account'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _LinkTile(
            icon: Icons.privacy_tip_outlined,
            title: l10n.privacyTitle,
            onTap: () => context.push('/privacy'),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (showAdminTools)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin tools',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const JUStorageAdminScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.storage_rounded),
                          label: const Text('Open just_storage Admin Console'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => JustDatabaseAdminWidget(
                                  initialDatabase: appDb.db,
                                  title: 'leveling_solo Database',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.dns_rounded),
                          label: const Text('Open just_database Admin Console'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
