import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_choice_chip.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/notification_permission.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../data/habit.dart';
import '../domain/habit_framework.dart';
import '../state/habits_controller.dart';
import 'habit_glyphs.dart';
import 'habit_labels.dart';

enum _ScheduleKind { daily, timesPerWeek, weekdays }

/// Create or edit a habit: name, category, schedule, stacking anchor, target
/// minutes, reminder and an if-then fallback plan.
///
/// New habits always start at level 1 and levels only change through earned
/// level-ups, so the editor cannot be used to skip ahead.
class HabitEditorScreen extends StatefulWidget {
  const HabitEditorScreen({super.key, this.existing});

  final Habit? existing;

  @override
  State<HabitEditorScreen> createState() => _HabitEditorScreenState();
}

class _HabitEditorScreenState extends State<HabitEditorScreen> {
  bool _saving = false;
  final _formKey = GlobalKey<FormState>();
  late final HabitsController _controller = JustDi.get<HabitsController>();

  late final TextEditingController _name;
  late final TextEditingController _anchor;
  late final TextEditingController _ifThen;

  late HabitCategory _category;
  late int _targetMinutes;
  TimeOfDay? _reminder;

  late _ScheduleKind _scheduleKind;
  late int _timesPerWeek;
  late Set<int> _weekdays;

  bool get _isEditing => widget.existing != null;
  int get _level => widget.existing?.level ?? 1;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _anchor = TextEditingController(text: existing?.anchor ?? '');
    _ifThen = TextEditingController(text: existing?.ifThenFallback ?? '');
    _category = existing?.category ?? HabitCategory.fitness;
    _targetMinutes =
        existing?.targetMinutes ?? HabitFramework.forLevel(1).suggestedMinutes;
    _reminder = existing != null && existing.hasReminder
        ? TimeOfDay(
            hour: existing.reminderHour,
            minute: existing.reminderMinute,
          )
        : null;

    final schedule = existing?.schedule ?? HabitSchedule.daily;
    _timesPerWeek = 3;
    _weekdays = {DateTime.monday, DateTime.wednesday, DateTime.friday};
    switch (schedule) {
      case DailySchedule():
        _scheduleKind = _ScheduleKind.daily;
      case TimesPerWeekSchedule(:final times):
        _scheduleKind = _ScheduleKind.timesPerWeek;
        _timesPerWeek = times;
      case WeekdaysSchedule(:final days):
        _scheduleKind = _ScheduleKind.weekdays;
        _weekdays = {...days};
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _anchor.dispose();
    _ifThen.dispose();
    super.dispose();
  }

  HabitSchedule get _schedule => switch (_scheduleKind) {
    _ScheduleKind.daily => HabitSchedule.daily,
    _ScheduleKind.timesPerWeek => TimesPerWeekSchedule(_timesPerWeek),
    _ScheduleKind.weekdays => WeekdaysSchedule(_weekdays),
  };

  Future<void> _pickReminder() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminder ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() => _reminder = picked);
    // The reminder is kept either way; it starts firing once allowed.
    await ensureNotificationPermission(context);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _submit();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final reminderMinutes = _reminder == null
        ? null
        : _reminder!.hour * 60 + _reminder!.minute;

    final existing = widget.existing;
    if (existing != null) {
      await _controller.editHabit(
        existing.copyWith(
          name: _name.text.trim(),
          category: _category,
          schedule: _schedule,
          anchor: _anchor.text.trim(),
          targetMinutes: _targetMinutes,
          ifThenFallback: _ifThen.text.trim(),
          reminderMinutes: reminderMinutes,
          clearReminder: reminderMinutes == null,
        ),
      );
    } else {
      await _controller.addHabit(
        name: _name.text.trim(),
        category: _category,
        schedule: _schedule,
        anchor: _anchor.text.trim(),
        targetMinutes: _targetMinutes,
        ifThenFallback: _ifThen.text.trim(),
        reminderMinutes: reminderMinutes,
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final levelInfo = HabitFramework.forLevel(_level);
    return Scaffold(
      appBar: CustomAppBar(
        title: _isEditing
            ? l10n.habitsEditorTitleEdit
            : l10n.habitsEditorTitleNew,
      ),
      body: Form(
        key: _formKey,
        child: ReadableListView(
          maxWidth: AppLayout.form,
          padding: const EdgeInsets.fromLTRB(20, AppSpacing.sm, 20, 32),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.habitsNameLabel,
                hintText: l10n.habitsNameHint,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.habitsNameRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.xl),
            FieldLabel(l10n.habitsCategoryLabel),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final c in HabitCategory.values)
                  _CategoryChip(
                    category: c,
                    selected: _category == c,
                    onSelected: () => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            FieldLabel(l10n.habitsScheduleLabel),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<_ScheduleKind>(
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              segments: [
                ButtonSegment(
                  value: _ScheduleKind.daily,
                  label: _SegmentLabel(l10n.habitsScheduleDaily),
                ),
                ButtonSegment(
                  value: _ScheduleKind.timesPerWeek,
                  label: _SegmentLabel(l10n.habitsSchedulePerWeek),
                ),
                ButtonSegment(
                  value: _ScheduleKind.weekdays,
                  label: _SegmentLabel(l10n.habitsScheduleWeekdays),
                ),
              ],
              selected: {_scheduleKind},
              onSelectionChanged: (s) =>
                  setState(() => _scheduleKind = s.first),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_scheduleKind == _ScheduleKind.timesPerWeek)
              Row(
                children: [
                  IconButton(
                    tooltip: l10n.habitsFewerTimesPerWeek,
                    onPressed: _timesPerWeek > 1
                        ? () => setState(() => _timesPerWeek--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Flexible(
                    child: Text(
                      l10n.habitsTimesPerWeek(_timesPerWeek),
                      style: context.textStyles.stat,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.habitsMoreTimesPerWeek,
                    onPressed: _timesPerWeek < 6
                        ? () => setState(() => _timesPerWeek++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
            if (_scheduleKind == _ScheduleKind.weekdays) ...[
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final weekday in isoWeekdays)
                    AppChoiceChip(
                      label: weekdayShortName(weekday),
                      selected: _weekdays.contains(weekday),
                      onSelected: () => setState(() {
                        if (!_weekdays.contains(weekday)) {
                          _weekdays.add(weekday);
                        } else if (_weekdays.length > 1) {
                          _weekdays.remove(weekday);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              levelUpRequirement(
                _schedule,
                HabitRules.periodsRequired(_schedule, _level),
              ),
              style: text.bodySmall!.copyWith(fontSize: 12, color: t.muted),
            ),
            const SizedBox(height: AppSpacing.xl),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.habitsLevelWithTitle(_level, levelInfo.title),
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    levelInfo.goal,
                    style: text.bodySmall!.copyWith(color: t.text2),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    levelInfo.activity,
                    style: text.bodySmall!.copyWith(color: t.text2),
                  ),
                  if (!_isEditing) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.habitsStartsAtLevelOne,
                      style: text.bodySmall!.copyWith(
                        fontSize: 12,
                        color: t.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            TargetSlider(
              label: l10n.habitsTargetMinutesLabel,
              value: _targetMinutes.toDouble(),
              min: 1,
              max: 60,
              step: 1,
              format: (v) => l10n.commonMinutes(v.round()),
              color: t.mana,
              onChanged: (v) => setState(() => _targetMinutes = v.round()),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _anchor,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.habitsAnchorLabel,
                hintText: l10n.habitsAnchorHint,
              ),
            ),
            if (_level >= HabitFramework.maxLevel) ...[
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _ifThen,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.habitsIfThenLabel,
                  hintText: l10n.habitsIfThenHint,
                ),
                maxLines: 2,
              ),
            ],
            // Reminders are local notifications, which the web cannot show.
            if (!kIsWeb) ...[
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                onTap: _pickReminder,
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.lg,
                  end: AppSpacing.xs,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Row(
                    children: [
                      Icon(Icons.notifications_active_rounded, color: t.mana),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          _reminder == null
                              ? l10n.habitsAddReminder
                              : l10n.habitsReminderAt(
                                  _reminder!.format(context),
                                ),
                          style: text.bodyMedium,
                        ),
                      ),
                      if (_reminder != null)
                        IconButton(
                          tooltip: l10n.habitsRemoveReminder,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() => _reminder = null),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _isEditing ? l10n.habitsSaveChanges : l10n.habitsCreateHabit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A segment label that ellipsizes instead of overflowing at large text
/// sizes.
class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false);
}

/// A category choice: its pixel icon and name. Selected, it takes the
/// category colour (tinted fill, a coloured edge and a tick) and bold text.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onSelected,
  });

  final HabitCategory category;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = category.colorIn(t);
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? color : t.raised, width: 1.5),
    );
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        button: true,
        inMutuallyExclusiveGroup: true,
        child: Material(
          color: selected
              ? Color.alphaBlend(
                  color.withValues(alpha: t.isNight ? 0.16 : 0.12),
                  t.surface,
                )
              : t.raised,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onSelected,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, end: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PixelIcon(category.glyph, color: color),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        category.title,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected ? t.text : t.text2,
                        ),
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.check_rounded, size: 16, color: color),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
