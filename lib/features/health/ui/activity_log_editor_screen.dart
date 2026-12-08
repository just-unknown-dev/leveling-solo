import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_choice_chip.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../domain/health_framework.dart';
import '../state/health_controller.dart';
import 'widgets/health_widgets.dart';

/// Log a physical-activity session. Sessions of at least 10 minutes count
/// toward the activity-level progression.
class ActivityLogEditorScreen extends StatefulWidget {
  const ActivityLogEditorScreen({super.key});

  @override
  State<ActivityLogEditorScreen> createState() =>
      _ActivityLogEditorScreenState();
}

class _ActivityLogEditorScreenState extends State<ActivityLogEditorScreen> {
  static const int _minMinutes = 5;
  static const int _maxMinutes = 120;
  static const int _minuteStep = 5;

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
    JustDi.get<HapticsService>().light();
    unawaited(JustDi.get<SfxService>().play(Sfx.questDone));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final small = Theme.of(context).textTheme.bodySmall!;
    final qualifies = HealthActivityFramework.isQualifyingSession(_minutes);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthLogActivity)),
      body: Column(
        children: [
          Expanded(
            child: ReadableListView(
              maxWidth: AppLayout.form,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                FieldLabel(l10n.healthActivity),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final type in ActivityType.values)
                      AppChoiceChip(
                        label: type.title,
                        icon: type.icon,
                        selected: _type == type,
                        onSelected: () => setState(() => _type = type),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                TextField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.healthActivityLabelOptional,
                    hintText: l10n.healthActivityLabelHint,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                TargetStepper(
                  label: l10n.healthDuration,
                  value: _minutes,
                  min: _minMinutes,
                  max: _maxMinutes,
                  step: _minuteStep,
                  format: l10n.commonMinutes,
                  color: t.areaHealth,
                  glyph: PixelGlyph.heart,
                  valueColor: qualifies ? t.text : t.muted,
                  onChanged: (v) => setState(() => _minutes = v),
                ),
                Row(
                  children: [
                    if (qualifies)
                      PixelIcon(PixelGlyph.tick, color: t.areaHealth, size: 16)
                    else
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: t.muted,
                      ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        qualifies
                            ? l10n.healthSessionQualifies
                            : l10n.healthSessionTip(
                                HealthActivityFramework.minQualifyingMinutes,
                              ),
                        style: small.copyWith(
                          color: qualifies ? t.text2 : t.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                FieldLabel(l10n.healthIntensity),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final i in Intensity.values)
                      AppChoiceChip(
                        label: i.title,
                        selected: _intensity == i,
                        onSelected: () => setState(() => _intensity = i),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                TextField(
                  controller: _notes,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.healthNotesOptional,
                  ),
                ),
              ],
            ),
          ),
          HealthBottomBar(
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.healthLogSession),
            ),
          ),
        ],
      ),
    );
  }
}
