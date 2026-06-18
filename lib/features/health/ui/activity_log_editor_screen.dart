import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../data/activity_log.dart';
import '../domain/health_framework.dart';
import '../state/health_controller.dart';

/// Log a physical-activity session. Sessions of at least 10 minutes count
/// toward the activity-level progression.
class ActivityLogEditorScreen extends StatefulWidget {
  const ActivityLogEditorScreen({super.key});

  @override
  State<ActivityLogEditorScreen> createState() =>
      _ActivityLogEditorScreenState();
}

class _ActivityLogEditorScreenState extends State<ActivityLogEditorScreen> {
  final HealthController _controller = JustDi.get<HealthController>();
  final _title = TextEditingController();
  final _notes = TextEditingController();

  ActivityType _type = ActivityType.walking;
  Intensity _intensity = Intensity.moderate;
  int _minutes = 20;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final log = ActivityLog(
      type: _type,
      title: _title.text.trim(),
      durationMinutes: _minutes,
      intensity: _intensity,
      notes: _notes.text.trim(),
    );
    await _controller.logActivity(log);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final qualifies = HealthActivityFramework.isQualifyingSession(_minutes);
    return Scaffold(
      appBar: AppBar(title: const Text('Log activity')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          96,
        ),
        children: [
          const _Label('Activity'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final t in ActivityType.values)
                ChoiceChip(
                  label: Text(t.title),
                  avatar: Icon(t.icon, size: 16),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Label (optional)',
              hintText: 'e.g. Morning park loop',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _Label('Duration'),
              Text(
                '$_minutes min',
                style: TextStyle(
                  color: qualifies ? AppColors.health : AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider(
            value: _minutes.toDouble().clamp(5, 120),
            min: 5,
            max: 120,
            divisions: 23,
            label: '$_minutes min',
            onChanged: (v) => setState(() => _minutes = v.round()),
          ),
          Text(
            qualifies
                ? 'Counts toward your activity level progress.'
                : 'Tip: 10+ minutes counts toward level progress.',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Label('Intensity'),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final i in Intensity.values)
                ChoiceChip(
                  label: Text(i.title),
                  selected: _intensity == i,
                  onSelected: (_) => setState(() => _intensity = i),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _notes,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(onPressed: _save, child: const Text('Log session')),
        ],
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
