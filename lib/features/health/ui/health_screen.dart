import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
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
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health'),
        actions: [
          IconButton(
            tooltip: 'Daily targets',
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
                "Today's nutrition",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _MacroBar(
            label: 'Calories',
            value: controller.caloriesToday,
            target: controller.calorieTarget.value,
            fraction: controller.calorieFraction,
            unit: 'kcal',
            color: AppColors.health,
          ),
          const SizedBox(height: AppSpacing.md),
          _MacroBar(
            label: 'Protein',
            value: controller.proteinToday,
            target: controller.proteinTarget.value,
            fraction: controller.proteinFraction,
            unit: 'g',
            color: AppColors.secondary,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => context.push('/health/food/new'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add food'),
          ),
        ],
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  const _MacroBar({
    required this.label,
    required this.value,
    required this.target,
    required this.fraction,
    required this.unit,
    required this.color,
  });

  final String label;
  final int value;
  final int target;
  final double fraction;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$value / $target $unit',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 9,
            backgroundColor: AppColors.surfaceHigh,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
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
      return const _MutedHint('No food logged yet today.');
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
                        '${entry.calories} kcal · ${entry.protein}g protein',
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
                  'Activity · Level ${controller.activityLevel.value}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${controller.activitiesThisWeek} this week',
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
            '$progress / $required qualifying days · ${info.levelUpRule}',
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
                        'Activity level up! Now Level ${controller.activityLevel.value}.',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.arrow_upward_rounded),
              label: Text(
                'Level up to Level ${controller.activityLevel.value + 1}',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          OutlinedButton.icon(
            onPressed: () => context.push('/health/activity/new'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Log activity'),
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
      return const _MutedHint('No activity sessions logged yet.');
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
                          '${s.durationMinutes} min · ${s.intensity.title} · ${s.date}',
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

class _MutedHint extends StatelessWidget {
  const _MutedHint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
    );
  }
}
