import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/area_buttons.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/pixel_stars.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../../shared/widgets/undo_snackbar.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../data/activity_log.dart';
import '../data/food_entry.dart';
import '../domain/health_framework.dart';
import '../state/health_controller.dart';
import 'widgets/health_widgets.dart';

/// Health home: nutrition tracking against daily targets plus the 4-level
/// physical-activity progression.
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  /// Side gutter, as on the other tabs.
  static const double gutter = 20;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final HealthController _controller = JustDi.get<HealthController>();

  Future<void> _deleteFood(FoodEntry entry) async {
    await _controller.deleteFood(entry);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: context.l10n.healthEntryRemoved(entry.name),
      onUndo: () => _controller.restoreFood(entry),
    );
  }

  Future<void> _deleteActivity(ActivityLog log) async {
    await _controller.deleteActivity(log);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: context.l10n.healthEntryRemoved(log.label),
      onUndo: () => _controller.restoreActivity(log),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SignalConsumer(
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
            padding: const EdgeInsets.fromLTRB(
              HealthScreen.gutter,
              AppSpacing.sm,
              HealthScreen.gutter,
              AppSpacing.xxl,
            ),
            children: [
              const PixelStars(child: _Header()),
              const SizedBox(height: AppSpacing.md),
              _NutritionPanel(controller: _controller),
              const SizedBox(height: AppSpacing.xl),
              _TodayMeals(controller: _controller, onDelete: _deleteFood),
              const SizedBox(height: AppSpacing.xl),
              _ActivityCard(controller: _controller),
              const SizedBox(height: AppSpacing.xl),
              _RecentSessions(
                controller: _controller,
                onDelete: _deleteActivity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's date as a HUD label over "Health", with the targets button.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final today = JustDi.get<Clock>().today().toDateTime();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HudLabel(
                  DateFormat.MMMMEEEEd().format(today),
                  color: t.areaHealth,
                ),
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.healthTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          IconButton.outlined(
            tooltip: l10n.healthDailyTargets,
            onPressed: () => context.push(Routes.healthSettings),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(44),
              foregroundColor: t.text2,
              backgroundColor: t.surface,
              side: BorderSide(color: t.line),
            ),
            icon: const Icon(Icons.tune_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Today's calories against the target ("N kcal left") on a segmented bar,
/// then protein and the other macros, in the screen's one status panel.
class _NutritionPanel extends StatelessWidget {
  const _NutritionPanel({required this.controller});

  final HealthController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final styles = context.textStyles;
    final target = controller.calorieTarget.value;
    final eaten = controller.caloriesToday;
    final left = target - eaten;
    final protein = l10n.sharedValueOfTarget(
      '${controller.proteinToday}',
      l10n.commonGrams(controller.proteinTarget.value),
    );

    return StatusPanel(
      accent: t.areaHealth,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PixelIcon(PixelGlyph.heart, color: t.areaHealth, size: 16),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: HudLabel(
                  l10n.healthTodaysNutrition,
                  color: t.areaHealth,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            left >= 0 ? l10n.healthKcalLeft(left) : l10n.healthKcalOver(-left),
            style: styles.stat.copyWith(
              fontSize: 28,
              color: left >= 0 ? t.text : t.reward,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          XpBar(
            fraction: controller.calorieFraction,
            height: 8,
            segments: 10,
            color: t.areaHealth,
            semanticsLabel: l10n.healthCalories,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.healthCalories,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall!.copyWith(color: t.muted),
                ),
              ),
              Text(
                l10n.sharedValueOfTarget(
                  NumberFormat.decimalPattern(l10n.localeName).format(eaten),
                  l10n.commonKcal(target),
                ),
                style: styles.stat.copyWith(fontSize: 12, color: t.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MacroStat(
                  glyph: PixelGlyph.bolt,
                  label: l10n.healthProtein,
                  value: protein,
                  color: t.mana,
                  fraction: controller.proteinFraction,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _MacroStat(
                        glyph: PixelGlyph.leaf,
                        label: l10n.healthCarbs,
                        value: l10n.commonGrams(controller.carbsToday),
                        color: t.reward,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: _MacroStat(
                        glyph: PixelGlyph.spark,
                        label: l10n.healthFat,
                        value: l10n.commonGrams(controller.fatToday),
                        color: t.areaQuests,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            style: AreaButtons.filled(context, context.tokens.areaHealth),
            onPressed: () => context.push(Routes.foodNew),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.healthAddFood),
          ),
        ],
      ),
    );
  }
}

/// One macro as a character attribute: pixel icon, HUD label and value in
/// its colour, over a thin bar when it has a target ([fraction]).
class _MacroStat extends StatelessWidget {
  const _MacroStat({
    required this.glyph,
    required this.label,
    required this.value,
    required this.color,
    this.fraction,
  });

  final PixelGlyph glyph;
  final String label;
  final String value;
  final Color color;
  final double? fraction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Area colours lifted toward the text colour stay readable at 13 px.
    final valueColor = t.isNight ? Color.lerp(color, t.text, 0.35)! : color;
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              PixelIcon(glyph, color: color, size: 12),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.hud.copyWith(
                    color: t.text2,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                value,
                style: context.textStyles.stat.copyWith(
                  fontSize: 13,
                  color: valueColor,
                ),
              ),
            ],
          ),
          if (fraction != null) ...[
            const SizedBox(height: 6),
            XpBar(fraction: fraction!, height: 4, color: color),
          ],
        ],
      ),
    );
  }
}

/// A small HUD heading above a section, in the health colour.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: HudLabel(title, color: context.tokens.areaHealth),
  );
}

/// Today's food, one tile per meal type.
class _TodayMeals extends StatelessWidget {
  const _TodayMeals({required this.controller, required this.onDelete});

  final HealthController controller;
  final ValueChanged<FoodEntry> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = controller.todayFood.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(l10n.healthMealsToday),
        if (entries.isEmpty)
          HealthInviteTile(
            message: l10n.healthNoFoodToday,
            action: l10n.healthAddFood,
            onTap: () => context.push(Routes.foodNew),
          )
        else
          TileList(
            children: [
              for (final meal in MealType.values)
                if (entries.any((e) => e.mealType == meal))
                  _MealTile(
                    meal: meal,
                    entries: entries.where((e) => e.mealType == meal).toList(),
                    onDelete: onDelete,
                  ),
            ],
          ),
      ],
    );
  }
}

/// One meal: its icon tile, name and calories, then each food with a
/// delete button.
class _MealTile extends StatelessWidget {
  const _MealTile({
    required this.meal,
    required this.entries,
    required this.onDelete,
  });

  final MealType meal;
  final List<FoodEntry> entries;
  final ValueChanged<FoodEntry> onDelete;

  /// Food rows line up under the meal name: icon tile plus its gap.
  static const double _indent = 46;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final subtotal = sumNutrition(entries).calories;
    final kcalColor = t.isNight
        ? Color.lerp(t.areaHealth, t.text, 0.35)!
        : t.areaHealth;

    return GameTile(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 0, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: Row(
              children: [
                AreaIconTile.icon(icon: meal.icon, color: t.areaHealth),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      meal.title,
                      style: text.titleSmall!.copyWith(color: t.text),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.commonKcal(subtotal),
                  style: context.textStyles.stat.copyWith(
                    fontSize: 13,
                    color: kcalColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          for (final entry in entries)
            Padding(
              key: ValueKey(entry.uid),
              padding: const EdgeInsetsDirectional.only(start: _indent),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          entry.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium!.copyWith(
                            color: t.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          l10n.healthFoodEntrySummary(
                            entry.calories,
                            entry.protein,
                          ),
                          style: text.bodySmall!.copyWith(color: t.text2),
                        ),
                      ],
                    ),
                  ),
                  HealthDeleteButton(
                    name: entry.name,
                    onPressed: () => onDelete(entry),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The activity level: its focus, progress toward the next level (one
/// segment per qualifying day) and the actions to log a session or level
/// up. Lifted as the next thing to do once a level up is ready.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.controller});

  final HealthController controller;

  Future<void> _levelUp(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await controller.levelUpActivity();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.healthActivityLevelUpSnack(controller.activityLevel.value),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final level = controller.activityLevel.value;
    final info = controller.activityLevelInfo;
    final required = controller.daysRequiredForLevel;
    final progress = controller.activityProgressDays.value;
    final fraction = required <= 0
        ? 1.0
        : (progress / required).clamp(0, 1).toDouble();
    final canLevelUp = controller.canLevelUpActivity;

    return GameTile(
      state: canLevelUp ? GameTileState.active : GameTileState.plain,
      accent: t.areaHealth,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AreaIconTile(glyph: PixelGlyph.star, color: t.areaHealth),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HudLabel(
                      l10n.healthActivityCardTitle(level),
                      color: t.areaHealth,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.title,
                      style: text.titleSmall!.copyWith(color: t.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(info.focus, style: text.bodySmall!.copyWith(color: t.text2)),
          const SizedBox(height: AppSpacing.md),
          XpBar(
            fraction: fraction,
            height: 6,
            segments: required > 1 && required <= 20 ? required : 10,
            color: t.areaHealth,
            semanticsLabel: l10n.healthActivityCardTitle(level),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  l10n.healthActivityProgress(
                    progress,
                    required,
                    info.levelUpRule,
                  ),
                  style: text.bodySmall!.copyWith(color: t.muted),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.healthActivitiesThisWeek(controller.activitiesThisWeek),
                style: text.labelMedium!.copyWith(color: t.text2),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (canLevelUp) ...[
            FilledButton.icon(
              style: AreaButtons.filled(context, context.tokens.areaHealth),
              onPressed: () => _levelUp(context),
              icon: const Icon(Icons.arrow_upward_rounded),
              label: Text(l10n.healthActivityLevelUpButton(level + 1)),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          OutlinedButton.icon(
            style: AreaButtons.outlined(context, context.tokens.areaHealth),
            onPressed: () => context.push(Routes.activityNew),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.healthLogActivity),
          ),
        ],
      ),
    );
  }
}

/// The latest activity sessions, newest first, each tinted by intensity.
class _RecentSessions extends StatelessWidget {
  const _RecentSessions({required this.controller, required this.onDelete});

  final HealthController controller;
  final ValueChanged<ActivityLog> onDelete;

  static const int _shown = 8;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final sessions = controller.recentActivities.value;
    final small = Theme.of(context).textTheme.bodySmall!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(l10n.healthRecentSessions),
        if (sessions.isEmpty)
          HealthInviteTile(
            message: l10n.healthNoActivity,
            action: l10n.healthLogActivity,
            onTap: () => context.push(Routes.activityNew),
          )
        else
          TileList(
            children: [
              for (final s in sessions.take(_shown))
                LoggedTile(
                  key: ValueKey(s.uid),
                  leading: AreaIconTile.icon(
                    icon: s.type.icon,
                    color: s.intensity.colorIn(t),
                  ),
                  title: s.label,
                  subtitle: Text(
                    l10n.healthActivitySessionSummary(
                      s.durationMinutes,
                      s.intensity.title,
                      s.date.toDateTime(),
                    ),
                    style: small.copyWith(color: t.text2),
                  ),
                  onDelete: () => onDelete(s),
                ),
            ],
          ),
      ],
    );
  }
}
