import 'package:flutter/material.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/firebase/firebase_bootstrap.dart';
import '../../core/leveling/level_thresholds.dart';
import '../../core/leveling/life_category.dart';
import '../../core/leveling/xp_engine.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/level_ring.dart';
import '../auth/auth_controller.dart';

/// Profile screen: shows level, per-category XP and account state.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.get<XpEngine>();
    final auth = JustDi.get<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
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
                            user?.label ?? 'Hero',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            user?.isAnonymous == false
                                ? (user?.email ?? '')
                                : 'Anonymous session',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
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
            'XP by category',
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
                            '${xp.xpForCategory(category)} XP',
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
          if (!FirebaseBootstrap.isReady)
            const GlassCard(
              child: Text(
                'Cloud sync is unavailable right now — your progress is saved '
                'locally and will back up automatically once a connection to '
                'Firebase is available.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}
