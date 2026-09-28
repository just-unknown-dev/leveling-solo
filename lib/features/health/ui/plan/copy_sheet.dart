import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../domain/health_framework.dart';
import '../../state/meal_plan_controller.dart';
import '../food/food_widgets.dart';
import 'plan_format.dart';

/// Copies [from]'s plan (every meal, or just [only]) to days of the same
/// week the person picks, into the weekly plan ("Every week", the default)
/// or onto those dates only. Copying replaces what the days had.
///
/// Resolves to how many days were copied to, or null when dismissed.
Future<int?> showCopySheet(
  BuildContext context, {
  required LocalDate from,
  MealType? only,
}) => showFoodSheet<int>(
  context,
  builder: (_) => _CopySheet(from: from, only: only),
);

class _CopySheet extends StatefulWidget {
  const _CopySheet({required this.from, required this.only});

  final LocalDate from;
  final MealType? only;

  @override
  State<_CopySheet> createState() => _CopySheetState();
}

class _CopySheetState extends State<_CopySheet> {
  final MealPlanController _plan = JustDi.get<MealPlanController>();
  final Set<LocalDate> _targets = {};
  MealPlanScope _scope = MealPlanScope.everyWeek;
  bool _busy = false;

  late final LocalDate _today = _plan.today.value;
  late final List<LocalDate> _days = [
    for (var i = 0; i < 7; i++) IsoWeek.of(widget.from).monday.addDays(i),
  ];

  bool _canPick(LocalDate day) => day != widget.from && !day.isBefore(_today);

  void _toggle(LocalDate day) => setState(() {
    if (!_targets.remove(day)) _targets.add(day);
  });

  Future<void> _copy() async {
    if (_busy || _targets.isEmpty) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    try {
      await _plan.copyDay(widget.from, _targets, _scope, only: widget.only);
      if (!mounted) return;
      Navigator.of(context).pop(_targets.length);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.foodPlanPastDay)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final only = widget.only;
    final weekday = l10n.planWeekday(widget.from);
    final source = _plan.dayPlan(widget.from);
    final summary = only == null
        ? l10n.planTemplateMeals(source.meals.length)
        : l10n.planItemsSummary(source.meals[only]?.items ?? const []);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            only == null
                ? l10n.planCopyDayTitle(weekday)
                : l10n.planCopyMealTitle(only.name, weekday),
            style: text.titleLarge!.copyWith(color: t.text),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          summary,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall!.copyWith(color: t.text2),
        ),
        const SizedBox(height: AppSpacing.lg),
        FieldLabel(l10n.planCopyTo),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final day in _days)
              _DayChip(
                date: day,
                selected: _targets.contains(day),
                enabled: _canPick(day),
                past: day.isBefore(_today),
                onTap: () => _toggle(day),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FieldLabel(l10n.planCopyRepeat),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            HealthChoiceChip(
              label: l10n.planCopyEveryWeek,
              icon: Icons.repeat_rounded,
              selected: _scope == MealPlanScope.everyWeek,
              onSelected: () =>
                  setState(() => _scope = MealPlanScope.everyWeek),
            ),
            HealthChoiceChip(
              label: l10n.planCopyOnlyDates,
              icon: Icons.event_rounded,
              selected: _scope == MealPlanScope.thisDay,
              onSelected: () => setState(() => _scope = MealPlanScope.thisDay),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 16, color: t.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.planCopyReplaces,
                style: text.bodySmall!.copyWith(color: t.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          style: AreaButtons.filled(context, t.areaHealth),
          onPressed: _targets.isEmpty || _busy ? null : _copy,
          child: Text(l10n.planCopyConfirm(_targets.length)),
        ),
      ],
    );
  }
}

/// A day to copy to: its short name and number. The day being copied and
/// past days can't be picked.
class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.selected,
    required this.enabled,
    required this.past,
    required this.onTap,
  });

  final LocalDate date;
  final bool selected;
  final bool enabled;
  final bool past;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final at = date.toDateTime();
    final shape = StadiumBorder(
      side: selected
          ? BorderSide(color: t.areaHealth, width: 1.5)
          : BorderSide(color: enabled ? t.line : t.line.withValues(alpha: 0.6)),
    );
    final ink = enabled ? t.text : t.muted;
    final name = DateFormat.EEEE().format(at);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: past ? l10n.planDayPast(name) : DateFormat.MMMMEEEEd().format(at),
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? healthTint(t)
            : (enabled ? t.surface : Color.lerp(t.surface, t.bg, 0.5)),
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 10, end: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected) ...[
                    Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: healthNumberColor(t),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: DateFormat.E().format(at)),
                        TextSpan(
                          text: '  ${DateFormat.d().format(at)}',
                          style: TextStyle(
                            color: enabled ? t.text2 : t.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      fontSize: 13,
                      color: ink,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
