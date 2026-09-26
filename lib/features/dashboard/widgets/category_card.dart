import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/leveling/life_category.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../custom/state/custom_controller.dart';
import '../../finances/state/finances_controller.dart';
import '../../habits/state/habits_controller.dart';
import '../../health/state/health_controller.dart';

class LifeCategoryCard extends StatelessWidget {
  const LifeCategoryCard({
    super.key,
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
          context.l10n.dashboardHabitsCompletedToday(
            habits.completedToday,
            habits.totalToday,
          ),
        ),
      );
    }

    if (category == LifeCategory.health) {
      return SignalConsumer(
        signals: [health.todayFood, health.calorieTarget],
        builder: (context, _) => Text(
          context.l10n.dashboardKcalTracked(
            health.caloriesToday,
            health.calorieTarget.value,
          ),
        ),
      );
    }

    if (category == LifeCategory.finances) {
      return SignalConsumer(
        signals: [finances.monthTransactions, finances.currencyCode],
        builder: (context, _) => Text(
          context.l10n.dashboardNet(
            '${finances.monthNet >= 0 ? '+' : '-'}${finances.format(finances.monthNet.abs(), compact: true)}',
          ),
        ),
      );
    }

    if (category == LifeCategory.custom) {
      return SignalConsumer(
        signals: [custom.activeQuests, custom.milestonesByQuest],
        builder: (context, _) =>
            Text(context.l10n.dashboardQuestsActive(custom.activeQuestCount)),
      );
    }

    return SignalBuilder(
      signal: xp.categoryXp,
      builder: (context, _, _) =>
          Text(context.l10n.commonXp(xp.xpForCategory(category))),
    );
  }
}
