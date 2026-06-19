import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF6F1E9), Color(0xFFFCFAF6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 720;
              final isDesktop = constraints.maxWidth >= 1100;
              final padding = isDesktop
                  ? const EdgeInsets.fromLTRB(28, 28, 28, 40)
                  : const EdgeInsets.fromLTRB(16, 16, 16, 32);

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: ListView(
                    padding: padding,
                    children: [
                      _Header(auth: auth),
                      const SizedBox(height: AppSpacing.lg),
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: _HeroPanel(
                                xp: xp,
                                auth: auth,
                                habits: habits,
                                health: health,
                                finances: finances,
                                custom: custom,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 5,
                              child: _SnapshotBoard(
                                habits: habits,
                                health: health,
                                finances: finances,
                                custom: custom,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _HeroPanel(
                          xp: xp,
                          auth: auth,
                          habits: habits,
                          health: health,
                          finances: finances,
                          custom: custom,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        GridView.count(
                          crossAxisCount: isDesktop ? 4 : 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: isDesktop
                              ? 1.02
                              : isTablet
                              ? 0.98
                              : 0.9,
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
                        const SizedBox(height: AppSpacing.md),
                        _SnapshotBoard(
                          habits: habits,
                          health: health,
                          finances: finances,
                          custom: custom,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      _SectionHeader(
                        title: 'Focus lanes',
                        subtitle:
                            'Choose the area that needs attention today and keep the rest moving in parallel.',
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.auth});
  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return Row(
      children: [
        Expanded(
          child: SignalBuilder(
            signal: auth.currentUser,
            builder: (context, user, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Welcome back, ${user?.label ?? 'Hero'}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'A lighter workspace for building momentum across every lane.',
                  style: TextStyle(color: AppColors.textSecondary),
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

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.xp,
    required this.auth,
    required this.habits,
    required this.health,
    required this.finances,
    required this.custom,
  });

  final XpEngine xp;
  final AuthController auth;
  final HabitsController habits;
  final HealthController health;
  final FinancesController finances;
  final CustomController custom;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: const LinearGradient(
        colors: [Color(0xFFF4ECE1), Color(0xFFFFFCF8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: SignalConsumer(
        signals: [
          xp.progress,
          auth.currentUser,
          habits.habits,
          health.todayFood,
          health.calorieTarget,
          finances.monthTransactions,
          finances.currencySymbol,
          custom.activeQuests,
        ],
        builder: (context, _) {
          final progress = xp.progress.value;
          final user = auth.currentUser.value;
          return LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;
              final stats = [
                _HeroStat(
                  label: 'Money - ${DateFormat('MMM').format(DateTime.now())}',
                  value:
                      '${finances.monthNet >= 0 ? '+' : '-'}${finances.currencySymbol.value}${finances.monthNet.abs().round()}',
                  tone: AppColors.finances,
                ),
                _HeroStat(
                  label: 'Habits today',
                  value: '${habits.completedToday}/${habits.totalToday}',
                  tone: AppColors.habits,
                ),
                _HeroStat(
                  label: 'Nutrition',
                  value:
                      '${health.caloriesToday}/${health.calorieTarget.value}',
                  tone: AppColors.health,
                ),
                _HeroStat(
                  label: 'Custom quests',
                  value: '${custom.activeQuestCount}',
                  tone: AppColors.custom,
                ),
              ];

              final intro = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: stats,
                  ),
                ],
              );

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Center(child: LevelRing(progress: progress, size: 130)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            "${user?.label ?? 'Hero'} is level ${progress.level}. The next level is ${progress.xpRemaining} XP away, so today is about clean execution across the lanes that matter most.",
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    intro,
                  ],
                );
              }

              return Row(
                children: [
                  LevelRing(progress: progress, size: 142),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(child: intro),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(color: tone, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _SnapshotBoard extends StatelessWidget {
  const _SnapshotBoard({
    required this.habits,
    required this.health,
    required this.finances,
    required this.custom,
  });

  final HabitsController habits;
  final HealthController health;
  final FinancesController finances;
  final CustomController custom;

  @override
  Widget build(BuildContext context) {
    return SignalConsumer(
      signals: [
        habits.habits,
        health.todayFood,
        health.calorieTarget,
        finances.monthTransactions,
        finances.currencySymbol,
        custom.activeQuests,
        custom.milestonesByQuest,
      ],
      builder: (context, _) => GlassCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Snapshot', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'A quick read on the systems currently moving.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SnapshotRow(
              icon: Icons.bolt_rounded,
              color: AppColors.habits,
              title: 'Habits',
              detail:
                  '${habits.completedToday}/${habits.totalToday} completed today',
            ),
            const SizedBox(height: AppSpacing.md),
            _SnapshotRow(
              icon: Icons.favorite_rounded,
              color: AppColors.health,
              title: 'Health',
              detail:
                  '${health.caloriesToday}/${health.calorieTarget.value} kcal tracked',
            ),
            const SizedBox(height: AppSpacing.md),
            _SnapshotRow(
              icon: Icons.savings_rounded,
              color: AppColors.finances,
              title: 'Finances',
              detail:
                  '${finances.monthNet >= 0 ? '+' : '-'}${finances.currencySymbol.value}${finances.monthNet.abs().round()} net this month',
            ),
            const SizedBox(height: AppSpacing.md),
            _SnapshotRow(
              icon: Icons.auto_awesome_rounded,
              color: AppColors.custom,
              title: 'Custom',
              detail:
                  '${custom.activeQuestCount} active quests · ${custom.completedMilestoneCount} milestones finished',
            ),
          ],
        ),
      ),
    );
  }
}

class _SnapshotRow extends StatelessWidget {
  const _SnapshotRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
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
      gradient: LinearGradient(
        colors: [category.color.withValues(alpha: 0.1), Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: category.color.withValues(alpha: 0.22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(category.icon, color: category.color),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            category.title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            category.tagline,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: DefaultTextStyle(
              style: TextStyle(
                color: category.color,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              child: _CategoryMetric(
                category: category,
                xp: xp,
                habits: habits,
                health: health,
                finances: finances,
                custom: custom,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryMetric extends StatelessWidget {
  const _CategoryMetric({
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
    if (category == LifeCategory.habits) {
      return SignalBuilder(
        signal: habits.habits,
        builder: (context, _, _) => Text(
          '${habits.completedToday}/${habits.totalToday} completed today',
        ),
      );
    }

    if (category == LifeCategory.health) {
      return SignalConsumer(
        signals: [health.todayFood, health.calorieTarget],
        builder: (context, _) => Text(
          '${health.caloriesToday}/${health.calorieTarget.value} kcal tracked',
        ),
      );
    }

    if (category == LifeCategory.finances) {
      return SignalConsumer(
        signals: [finances.monthTransactions, finances.currencySymbol],
        builder: (context, _) => Text(
          '${finances.monthNet >= 0 ? '+' : '-'}${finances.currencySymbol.value}${finances.monthNet.abs().round()} net',
        ),
      );
    }

    if (category == LifeCategory.custom) {
      return SignalConsumer(
        signals: [custom.activeQuests, custom.milestonesByQuest],
        builder: (context, _) =>
            Text('${custom.activeQuestCount} quests active'),
      );
    }

    return SignalBuilder(
      signal: xp.categoryXp,
      builder: (context, _, _) => Text('${xp.xpForCategory(category)} XP'),
    );
  }
}
