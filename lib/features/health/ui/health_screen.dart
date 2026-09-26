import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/food_entry.dart';
import '../domain/health_framework.dart';
import '../state/health_controller.dart';

/// Health home: nutrition tracking against daily targets plus the 4-level
/// physical-activity progression.
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final HealthController _controller = JustDi.get<HealthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.healthTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.healthDailyTargets,
            onPressed: () => context.push('/health/settings'),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: SignalConsumer(
        signals: [
          _controller.todayFood,
          _controller.todayActivities,
          _controller.recentActivities,
          _controller.calorieTarget,
          _controller.proteinTarget,
          _controller.activityLevel,
          _controller.activityProgressDays,
        ],
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _NutritionCard(controller: _controller),
            const SizedBox(height: AppSpacing.md),
            _TodayMeals(controller: _controller),
            const SizedBox(height: AppSpacing.xl),
            _ActivityCard(controller: _controller),
            const SizedBox(height: AppSpacing.md),
            _RecentActivities(controller: _controller),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _NutritionCard extends StatelessWidget {
  const _NutritionCard({required this.controller});
  final HealthController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GlassCard(
      gradient: LinearGradient(
        colors: [AppColors.health.withValues(alpha: 0.22), Colors.transparent],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant_rounded, color: AppColors.health),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.healthTodaysNutrition,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          LabeledProgressBar(
            label: l10n.healthCalories,
            value: '${controller.caloriesToday}',
            target: l10n.commonKcal(controller.calorieTarget.value),
            fraction: controller.calorieFraction,
            color: AppColors.health,
          ),
          const SizedBox(height: AppSpacing.md),
          LabeledProgressBar(
            label: l10n.healthProtein,
            value: '${controller.proteinToday}',
            target: l10n.commonGrams(controller.proteinTarget.value),
            fraction: controller.proteinFraction,
            color: AppColors.secondary,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _MacroStat(
                  label: l10n.healthCarbs,
                  grams: controller.carbsToday,
                  color: AppColors.warning,
                ),
              ),
              Expanded(
                child: _MacroStat(
                  label: l10n.healthFat,
                  grams: controller.fatToday,
                  color: AppColors.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => context.push('/health/food/new'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.healthAddFood),
          ),
        ],
      ),
    );
  }
}

class _TodayMeals extends StatelessWidget {
  const _TodayMeals({required this.controller});
  final HealthController controller;

  @override
  Widget build(BuildContext context) {
    final entries = controller.todayFood.value;
    if (entries.isEmpty) {
      return MutedHint(context.l10n.healthNoFoodToday);
    }
    return Column(
      children: [
        for (final meal in MealType.values)
          ..._mealSection(context, meal, entries),
      ],
    );
  }

  List<Widget> _mealSection(
    BuildContext context,
    MealType meal,
    List<FoodEntry> all,
  ) {
    final entries = all.where((e) => e.mealType == meal).toList();
    if (entries.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(meal.icon, size: 16, color: AppColors.textMuted),
            const SizedBox(width: AppSpacing.xs),
            Text(
              meal.title,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      for (final entry in entries)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.healthFoodEntrySummary(
                          entry.calories,
                          entry.protein,
                        ),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.textMuted,
                  ),
                  onPressed: () => controller.deleteFood(entry),
                ),
              ],
            ),
          ),
        ),
    ];
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.controller});
  final HealthController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = controller.activityLevelInfo;
    final required = controller.daysRequiredForLevel;
    final progress = controller.activityProgressDays.value;
    final fraction = required <= 0
        ? 1.0
        : (progress / required).clamp(0, 1).toDouble();

    return GlassCard(
      borderColor: AppColors.health.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_run_rounded, color: AppColors.health),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.healthActivityCardTitle(controller.activityLevel.value),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                l10n.healthActivitiesThisWeek(controller.activitiesThisWeek),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            info.title,
            style: const TextStyle(
              color: AppColors.health,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            info.focus,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 9,
              backgroundColor: AppColors.surfaceHigh,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.health),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.healthActivityProgress(progress, required, info.levelUpRule),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (controller.canLevelUpActivity) ...[
            FilledButton.icon(
              onPressed: () async {
                await controller.levelUpActivity();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n.healthActivityLevelUpSnack(
                          controller.activityLevel.value,
                        ),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.arrow_upward_rounded),
              label: Text(
                l10n.healthActivityLevelUpButton(
                  controller.activityLevel.value + 1,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          OutlinedButton.icon(
            onPressed: () => context.push('/health/activity/new'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.healthLogActivity),
          ),
        ],
      ),
    );
  }
}

class _RecentActivities extends StatelessWidget {
  const _RecentActivities({required this.controller});
  final HealthController controller;

  @override
  Widget build(BuildContext context) {
    final sessions = controller.recentActivities.value;
    if (sessions.isEmpty) {
      return MutedHint(context.l10n.healthNoActivity);
    }
    return Column(
      children: [
        for (final s in sessions.take(8))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(s.type.icon, color: AppColors.health),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.label,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.healthActivitySessionSummary(
                            s.durationMinutes,
                            s.intensity.title,
                            s.date.toDateTime(),
                          ),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => controller.deleteActivity(s),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MacroStat extends StatelessWidget {
  const _MacroStat({
    required this.label,
    required this.grams,
    required this.color,
  });

  final String label;
  final int grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(width: AppSpacing.xs),
        Text(
          context.l10n.commonGrams(grams),
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
