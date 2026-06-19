import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/leveling/level_thresholds.dart';
import '../../core/leveling/life_category.dart';
import '../../core/leveling/xp_engine.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/custom/state/custom_controller.dart';
import '../../features/finances/state/finances_controller.dart';
import '../../features/habits/state/habits_controller.dart';
import '../../features/health/state/health_controller.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/level_ring.dart';

/// Home dashboard: profile level, XP and the four life categories.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.get<XpEngine>();
    final auth = JustDi.get<AuthController>();
    final habits = JustDi.get<HabitsController>();
    final health = JustDi.get<HealthController>();
    final finances = JustDi.get<FinancesController>();
    final custom = JustDi.get<CustomController>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _Header(auth: auth),
            const SizedBox(height: AppSpacing.lg),
            _LevelCard(xp: xp),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Your quests',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.95,
              children: [
                for (final category in LifeCategory.values)
                  _CategoryCard(
                    category: category,
                    xp: xp,
                    habits: habits,
                    health: health,
                    finances: finances,
                    custom: custom,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.auth});
  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SignalBuilder(
            signal: auth.currentUser,
            builder: (context, user, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                Text(
                  user?.label ?? 'Hero',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: () => context.push('/profile'),
          icon: const CircleAvatar(
            backgroundColor: AppColors.surfaceHigh,
            child: Icon(Icons.person_rounded, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.xp});
  final XpEngine xp;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: const LinearGradient(
        colors: [Color(0x336C5CE7), Color(0x1100E0C7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: SignalBuilder<LevelProgress>(
        signal: xp.progress,
        builder: (context, progress, _) => Row(
          children: [
            LevelRing(progress: progress, size: 116),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile level ${progress.level}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${progress.xpRemaining} XP to level ${progress.level + 1}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '${progress.totalXp} total XP earned',
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.xp,
    required this.habits,
    required this.health,
    required this.finances,
    required this.custom,
  });

  final LifeCategory category;
  final XpEngine xp;
  final HabitsController habits;
  final HealthController health;
  final FinancesController finances;
  final CustomController custom;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () => context.push(category.route),
      borderColor: category.color.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(category.icon, color: category.color),
          ),
          const Spacer(),
          Text(
            category.title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            category.tagline,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (category == LifeCategory.habits)
            SignalBuilder(
              signal: habits.habits,
              builder: (context, _, _) => _CategoryFooter(
                label: '${habits.completedToday}/${habits.totalToday} today',
                color: category.color,
              ),
            )
          else if (category == LifeCategory.health)
            SignalConsumer(
              signals: [health.todayFood, health.calorieTarget],
              builder: (context, _) => _CategoryFooter(
                label:
                    '${health.caloriesToday}/${health.calorieTarget.value} kcal',
                color: category.color,
              ),
            )
          else if (category == LifeCategory.finances)
            SignalConsumer(
              signals: [finances.monthTransactions, finances.currencySymbol],
              builder: (context, _) => _CategoryFooter(
                label:
                    '${finances.monthNet >= 0 ? '+' : '-'}${finances.currencySymbol.value}${finances.monthNet.abs().round()} net',
                color: category.color,
              ),
            )
          else if (category == LifeCategory.custom)
            SignalConsumer(
              signals: [custom.activeQuests, custom.milestonesByQuest],
              builder: (context, _) => _CategoryFooter(
                label: '${custom.activeQuestCount} quests active',
                color: category.color,
              ),
            )
          else
            SignalBuilder(
              signal: xp.categoryXp,
              builder: (context, _, _) => _CategoryFooter(
                label: '${xp.xpForCategory(category)} XP',
                color: category.color,
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryFooter extends StatelessWidget {
  const _CategoryFooter({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13),
    );
  }
}
