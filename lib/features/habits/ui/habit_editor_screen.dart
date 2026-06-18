import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/habit.dart';
import '../domain/habit_framework.dart';
import '../state/habits_controller.dart';

/// Create or edit a habit, including category, level, stacking anchor, reminder
/// and an if-then fallback plan.
class HabitEditorScreen extends StatefulWidget {
  const HabitEditorScreen({super.key, this.existing});

  final Habit? existing;

  @override
  State<HabitEditorScreen> createState() => _HabitEditorScreenState();
}

class _HabitEditorScreenState extends State<HabitEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final HabitsController _controller = JustDi.get<HabitsController>();

  late final TextEditingController _name;
  late final TextEditingController _anchor;
  late final TextEditingController _ifThen;

  late HabitCategory _category;
  late int _level;
  late int _targetMinutes;
  TimeOfDay? _reminder;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _anchor = TextEditingController(text: existing?.anchor ?? '');
    _ifThen = TextEditingController(text: existing?.ifThenFallback ?? '');
    _category = existing?.category ?? HabitCategory.fitness;
    _level = existing?.level ?? 1;
    _targetMinutes =
        existing?.targetMinutes ?? HabitFramework.forLevel(1).suggestedMinutes;
    _reminder = existing != null && existing.hasReminder
        ? TimeOfDay(
            hour: existing.reminderHour,
            minute: existing.reminderMinute,
          )
        : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _anchor.dispose();
    _ifThen.dispose();
    super.dispose();
  }

  Future<void> _pickReminder() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminder ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) setState(() => _reminder = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final base = widget.existing ?? Habit(name: '', category: _category);
    final habit = base.copyWith(
      name: _name.text.trim(),
      category: _category,
      level: _level,
      anchor: _anchor.text.trim(),
      targetMinutes: _targetMinutes,
      ifThenFallback: _ifThen.text.trim(),
      reminderHour: _reminder?.hour ?? -1,
      reminderMinute: _reminder?.minute ?? -1,
    );

    if (_isEditing) {
      await _controller.editHabit(habit);
    } else {
      await _controller.addHabit(habit);
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final levelInfo = HabitFramework.forLevel(_level);
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit habit' : 'New habit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            96,
          ),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. 1 push-up after waking',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Give it a name' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            const _Label('Category'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final c in HabitCategory.values)
                  ChoiceChip(
                    label: Text(c.title),
                    avatar: Icon(
                      c.icon,
                      size: 18,
                      color: _category == c ? Colors.white : c.color,
                    ),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const _Label('Starting level'),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (var l = 1; l <= HabitFramework.maxLevel; l++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text('Lv$l'),
                        selected: _level == l,
                        onSelected: (_) => setState(() {
                          _level = l;
                          _targetMinutes = HabitFramework.forLevel(
                            l,
                          ).suggestedMinutes;
                        }),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    levelInfo.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    levelInfo.goal,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    levelInfo.activity,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _Label('Target minutes'),
            Slider(
              value: _targetMinutes.toDouble().clamp(1, 60),
              min: 1,
              max: 60,
              divisions: 59,
              label: '$_targetMinutes min',
              onChanged: (v) => setState(() => _targetMinutes = v.round()),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _anchor,
              decoration: const InputDecoration(
                labelText: 'Anchor (habit stacking)',
                hintText: 'After I pour my morning coffee…',
              ),
            ),
            if (_level >= 4) ...[
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _ifThen,
                decoration: const InputDecoration(
                  labelText: 'If-Then fallback plan',
                  hintText: 'If I am traveling, then I will do 10 air squats.',
                ),
                maxLines: 2,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            GlassCard(
              onTap: _pickReminder,
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: AppColors.primaryBright,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      _reminder == null
                          ? 'Add a daily reminder'
                          : 'Reminder at ${_reminder!.format(context)}',
                    ),
                  ),
                  if (_reminder != null)
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => _reminder = null),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Create habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
