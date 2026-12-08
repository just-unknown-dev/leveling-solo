import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/notification_permission.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../domain/food/food_model.dart';
import '../domain/health_framework.dart';
import '../state/health_controller.dart';
import '../state/meal_plan_controller.dart';
import '../state/meal_reminder_scheduler.dart';
import 'food/food_widgets.dart';
import 'widgets/health_widgets.dart';

/// Health settings: the daily calorie, protein and fibre targets (saved
/// with the button), then the diet preference and meal reminders, which
/// apply as soon as they change.
class HealthSettingsScreen extends StatefulWidget {
  const HealthSettingsScreen({super.key});

  @override
  State<HealthSettingsScreen> createState() => _HealthSettingsScreenState();
}

class _HealthSettingsScreenState extends State<HealthSettingsScreen> {
  static const int _minCalories = 1200;
  static const int _maxCalories = 4000;
  static const int _calorieStep = 50;
  static const int _minProtein = 40;
  static const int _maxProtein = 250;
  static const int _proteinStep = 5;
  static const int _minFiber = 10;
  static const int _maxFiber = 60;
  static const int _fiberStep = 1;

  final HealthController _controller = JustDi.get<HealthController>();

  late int _calories = _controller.calorieTarget.value.clamp(
    _minCalories,
    _maxCalories,
  );
  late int _protein = _controller.proteinTarget.value.clamp(
    _minProtein,
    _maxProtein,
  );
  late int _fiber = _controller.fiberTarget.value.clamp(_minFiber, _maxFiber);

  Future<void> _save() async {
    await _controller.setTargets(
      calories: _calories,
      protein: _protein,
      fiber: _fiber,
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final plan = JustDi.getOrNull<MealPlanController>();
    final reminders = JustDi.getOrNull<MealReminderScheduler>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthSettingsTitle)),
      body: Column(
        children: [
          Expanded(
            child: ReadableListView(
              maxWidth: AppLayout.form,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                TargetStepper(
                  label: l10n.healthDailyCalories,
                  value: _calories,
                  min: _minCalories,
                  max: _maxCalories,
                  step: _calorieStep,
                  format: l10n.commonKcal,
                  color: t.areaHealth,
                  glyph: PixelGlyph.heart,
                  onChanged: (v) => setState(() => _calories = v),
                ),
                const SizedBox(height: AppSpacing.xl),
                TargetStepper(
                  label: l10n.healthDailyProtein,
                  value: _protein,
                  min: _minProtein,
                  max: _maxProtein,
                  step: _proteinStep,
                  format: l10n.commonGrams,
                  glyph: PixelGlyph.bolt,
                  onChanged: (v) => setState(() => _protein = v),
                ),
                const SizedBox(height: AppSpacing.xl),
                TargetStepper(
                  label: l10n.healthDailyFibre,
                  value: _fiber,
                  min: _minFiber,
                  max: _maxFiber,
                  step: _fiberStep,
                  format: l10n.commonGrams,
                  color: t.areaHealth,
                  glyph: PixelGlyph.leaf,
                  onChanged: (v) => setState(() => _fiber = v),
                ),
                if (plan != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  _DietSection(plan: plan),
                ],
                if (reminders != null && reminders.isSupported) ...[
                  const SizedBox(height: AppSpacing.lg),
                  _RemindersSection(reminders: reminders),
                ],
              ],
            ),
          ),
          HealthBottomBar(
            child: FilledButton(
              onPressed: _save,
              child: Text(l10n.healthSaveTargets),
            ),
          ),
        ],
      ),
    );
  }
}

/// A settings group that applies at once: a HUD heading with "Applies
/// right away", on its own surface, so it reads apart from the targets
/// (which wait for the Save button).
class _InstantSection extends StatelessWidget {
  const _InstantSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: 2,
              children: [
                Semantics(
                  header: true,
                  child: HudLabel(title, color: healthNumberColor(t)),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt_rounded, size: 14, color: t.muted),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        l10n.healthDietAppliesNow,
                        style: Theme.of(context).textTheme.bodySmall!
                            .copyWith(fontSize: 12, color: t.muted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Everything / Eggetarian / Vegetarian: which library foods Add food
/// shows. Saved as soon as it is picked.
class _DietSection extends StatelessWidget {
  const _DietSection({required this.plan});

  final MealPlanController plan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    return SignalConsumer(
      signals: [plan.diet],
      builder: (context, _) {
        final diet = plan.diet.value;
        final choices = [
          (null, l10n.healthDietEverything),
          (FoodDiet.egg, l10n.healthDietEgg),
          (FoodDiet.veg, l10n.healthDietVeg),
        ];
        // Non-veg eats everything: it reads as "Everything".
        final current = diet == FoodDiet.nonveg ? null : diet;
        return _InstantSection(
          title: l10n.healthDietTitle,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (value, label) in choices)
                  HealthChoiceChip(
                    label: label,
                    selected: current == value,
                    onSelected: () => unawaited(plan.setDiet(value)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.healthDietNote,
              style: Theme.of(context).textTheme.bodySmall!
                  .copyWith(color: t.text2),
            ),
          ],
        );
      },
    );
  }
}

/// Meal reminders: off until switched on (after the notification
/// permission), then a time (or off) per meal. Applies at once.
class _RemindersSection extends StatefulWidget {
  const _RemindersSection({required this.reminders});

  final MealReminderScheduler reminders;

  @override
  State<_RemindersSection> createState() => _RemindersSectionState();
}

class _RemindersSectionState extends State<_RemindersSection> {
  bool _asking = false;

  /// Each meal's last time, so switching a meal off and on keeps it.
  final Map<MealType, int> _lastTimes = {};

  MealReminderScheduler get _reminders => widget.reminders;

  Future<void> _toggle(bool on) async {
    if (!on) {
      await _reminders.setEnabled(false);
      return;
    }
    if (_asking) return;
    setState(() => _asking = true);
    try {
      final granted = await ensureNotificationPermission(context);
      if (granted) await _reminders.setEnabled(true);
    } finally {
      if (mounted) setState(() => _asking = false);
    }
  }

  int _defaultTime(MealType meal) =>
      _lastTimes[meal] ??
      MealReminderScheduler.defaultTimes[meal] ??
      // Snack has no default reminder: mid-afternoon.
      16 * 60 + 30;

  Future<void> _setMealOn(MealType meal, bool on) async {
    final current = _reminders.times.value[meal];
    if (current != null) _lastTimes[meal] = current;
    await _reminders.setTime(meal, on ? _defaultTime(meal) : null);
  }

  Future<void> _pickTime(MealType meal, int minutes) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null || !mounted) return;
    await _reminders.setTime(meal, picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return SignalConsumer(
      signals: [_reminders.enabled, _reminders.times],
      builder: (context, _) {
        final enabled = _reminders.enabled.value;
        final times = _reminders.times.value;
        return _InstantSection(
          title: l10n.healthReminderTitle,
          children: [
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.healthReminderSwitch,
                          style: text.titleSmall!.copyWith(color: t.text),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.healthReminderNote,
                          style: text.bodySmall!.copyWith(color: t.text2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Switch(
                    value: enabled,
                    activeTrackColor: t.areaHealth,
                    onChanged: _asking ? null : _toggle,
                  ),
                ],
              ),
            ),
            if (enabled) ...[
              const SizedBox(height: AppSpacing.md),
              for (final (i, meal) in mealsInEatingOrder.indexed) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                _ReminderRow(
                  meal: meal,
                  minutes: times[meal],
                  onToggle: (on) => _setMealOn(meal, on),
                  onPick: (minutes) => _pickTime(meal, minutes),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

/// One meal's reminder: its name, the time (tap to change) and a switch.
class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.meal,
    required this.minutes,
    required this.onToggle,
    required this.onPick,
  });

  final MealType meal;

  /// Minutes after midnight; null = no reminder for this meal.
  final int? minutes;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final minutes = this.minutes;
    final on = minutes != null;
    final time = on
        ? MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
            alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          )
        : l10n.healthReminderOff;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          AreaIconTile.icon(
            icon: meal.icon,
            color: t.areaHealth,
            size: 32,
            dim: !on,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              meal.title,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: on ? t.text : t.text2),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // A long "off" ("Desativado") shrinks instead of squeezing the
          // meal name.
          Flexible(
            child: Semantics(
              button: true,
              label: l10n.healthReminderTimeFor(meal.title),
              value: time,
              excludeSemantics: true,
              onTap: on ? () => onPick(minutes) : null,
              child: TextButton(
                onPressed: on ? () => onPick(minutes) : null,
                style: TextButton.styleFrom(
                  foregroundColor: healthNumberColor(t),
                  disabledForegroundColor: t.muted,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: context.textStyles.stat.copyWith(fontSize: 14),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(time, maxLines: 1),
                ),
              ),
            ),
          ),
          Semantics(
            label: l10n.healthReminderFor(meal.title),
            child: Switch(
              value: on,
              activeTrackColor: t.areaHealth,
              onChanged: onToggle,
            ),
          ),
        ],
      ),
    );
  }
}
