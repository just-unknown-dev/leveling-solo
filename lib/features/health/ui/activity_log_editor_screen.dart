import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/form_widgets.dart';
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
  bool _saving = false;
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
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _submit();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _submit() async {
    await _controller.logActivity(
      type: _type,
      title: _title.text.trim(),
      durationMinutes: _minutes,
      intensity: _intensity,
      notes: _notes.text.trim(),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final qualifies = HealthActivityFramework.isQualifyingSession(_minutes);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthLogActivity)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          96,
        ),
        children: [
          FieldLabel(l10n.healthActivity),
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
            decoration: InputDecoration(
              labelText: l10n.healthActivityLabelOptional,
              hintText: l10n.healthActivityLabelHint,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FieldLabel(l10n.healthDuration),
              Text(
                l10n.commonMinutes(_minutes),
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
            label: l10n.commonMinutes(_minutes),
            onChanged: (v) => setState(() => _minutes = v.round()),
          ),
          Text(
            qualifies
                ? l10n.healthSessionQualifies
                : l10n.healthSessionTip(
                    HealthActivityFramework.minQualifyingMinutes,
                  ),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: AppSpacing.lg),
          FieldLabel(l10n.healthIntensity),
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
            decoration: InputDecoration(labelText: l10n.healthNotesOptional),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.healthLogSession),
          ),
        ],
      ),
    );
  }
}
