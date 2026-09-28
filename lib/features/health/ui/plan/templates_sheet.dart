import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../state/meal_plan_controller.dart';
import '../food/food_widgets.dart';

/// Saved week templates: apply one to the weekly plan, rename or delete it
/// (with Undo), or save [week] as a new one.
///
/// Resolves to a message for the page's snack bar ("Applied “Busy
/// week”") once a template was applied, or null.
Future<String?> showTemplatesSheet(
  BuildContext context, {
  required IsoWeek week,
}) =>
    showFoodSheet<String>(context, builder: (_) => _TemplatesSheet(week: week));

enum _TemplateCommand { rename, delete }

class _TemplatesSheet extends StatefulWidget {
  const _TemplatesSheet({required this.week});

  final IsoWeek week;

  @override
  State<_TemplatesSheet> createState() => _TemplatesSheetState();
}

class _TemplatesSheetState extends State<_TemplatesSheet> {
  final MealPlanController _plan = JustDi.get<MealPlanController>();

  /// Templates deleted while the sheet is open, where they were (for Undo).
  final List<({int index, PlanTemplate template})> _deleted = [];
  String? _error;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_plan.templates.value.length >= MealPlanLimits.maxTemplates) {
      setState(
        () => _error = l10n.planTemplateLimit(MealPlanLimits.maxTemplates),
      );
      return;
    }
    final name = await showPlanNameDialog(
      context,
      title: l10n.planTemplateSaveWeek,
      initial: l10n.planTemplateDefaultName(
        DateFormat.MMMd().format(widget.week.monday.toDateTime()),
      ),
      confirmLabel: l10n.commonSave,
    );
    if (name == null || !mounted) return;
    await _run(() async {
      try {
        await _plan.saveWeekAsTemplate(name, widget.week);
      } on ArgumentError {
        _error = l10n.planTemplateLimit(MealPlanLimits.maxTemplates);
      }
    });
  }

  Future<void> _apply(PlanTemplate template) async {
    final l10n = context.l10n;
    final reset = await showDialog<bool>(
      context: context,
      builder: (_) => _ApplyDialog(name: template.name),
    );
    if (reset == null || !mounted) return;
    await _run(() async {
      await _plan.applyTemplate(template.uid, resetChangedDays: reset);
      if (mounted) {
        Navigator.of(context).pop(l10n.planTemplateApplied(template.name));
      }
    });
  }

  Future<void> _rename(PlanTemplate template) async {
    final l10n = context.l10n;
    final name = await showPlanNameDialog(
      context,
      title: l10n.planTemplateRename,
      initial: template.name,
      confirmLabel: l10n.commonSave,
    );
    if (name == null || !mounted) return;
    await _run(() => _plan.renameTemplate(template.uid, name));
  }

  Future<void> _delete(PlanTemplate template, int index) => _run(() async {
    await _plan.deleteTemplate(template.uid);
    _deleted.add((index: index, template: template));
  });

  Future<void> _undo(PlanTemplate template) => _run(() async {
    try {
      await _plan.restoreTemplate(template.uid);
      _deleted.removeWhere((d) => d.template.uid == template.uid);
    } on ArgumentError {
      if (mounted) {
        _error = context.l10n.planTemplateLimit(MealPlanLimits.maxTemplates);
      }
    }
  });

  @override
  Widget build(BuildContext context) {
    return SignalConsumer(
      signals: [_plan.templates, _plan.revision],
      builder: (context, _) {
        final t = context.tokens;
        final l10n = context.l10n;
        final text = Theme.of(context).textTheme;
        final live = _plan.templates.value;
        final liveIds = {for (final p in live) p.uid};
        // Deleted rows stay where they were, with their Undo.
        final rows = <Widget>[
          for (final (i, template) in live.indexed)
            _TemplateRow(
              key: ValueKey(template.uid),
              template: template,
              busy: _busy,
              onApply: () => _apply(template),
              onCommand: (command) => switch (command) {
                _TemplateCommand.rename => _rename(template),
                _TemplateCommand.delete => _delete(template, i),
              },
            ),
        ];
        for (final d in _deleted) {
          if (liveIds.contains(d.template.uid)) continue;
          rows.insert(
            d.index.clamp(0, rows.length),
            _DeletedRow(
              key: ValueKey('deleted-${d.template.uid}'),
              name: d.template.name,
              onUndo: () => _undo(d.template),
            ),
          );
        }
        final full = live.length >= MealPlanLimits.maxTemplates;
        final weekEmpty = _plan
            .weekPlan(widget.week)
            .every((day) => day.isEmpty);
        final error = _error;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.planTemplates,
                style: text.titleLarge!.copyWith(color: t.text),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (rows.isEmpty)
              Text(
                l10n.planTemplatesEmpty,
                style: text.bodyMedium!.copyWith(color: t.text2),
              )
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.line),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < rows.length; i++) ...[
                      if (i > 0)
                        Divider(height: 1, thickness: 1, color: t.line),
                      rows[i],
                    ],
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              style: AreaButtons.outlined(context, t.areaHealth),
              onPressed: full || weekEmpty || _busy ? null : _save,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(l10n.planTemplateSaveWeek),
            ),
            if (full || weekEmpty || error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                error ??
                    (full
                        ? l10n.planTemplateLimit(MealPlanLimits.maxTemplates)
                        : l10n.planTemplateEmptyWeek),
                textAlign: TextAlign.center,
                style: text.bodySmall!.copyWith(color: t.muted),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TemplateRow extends StatelessWidget {
  const _TemplateRow({
    super.key,
    required this.template,
    required this.busy,
    required this.onApply,
    required this.onCommand,
  });

  final PlanTemplate template;
  final bool busy;
  final VoidCallback onApply;
  final ValueChanged<_TemplateCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 0, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium!.copyWith(
                    color: t.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l10n.planTemplateMeals(template.mealCount),
                  style: text.bodySmall!.copyWith(color: t.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          TextButton(
            onPressed: busy ? null : onApply,
            style: TextButton.styleFrom(
              foregroundColor: healthNumberColor(t),
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: Text(l10n.planTemplateApply),
          ),
          PopupMenuButton<_TemplateCommand>(
            tooltip: l10n.foodOptionsFor(template.name),
            enabled: !busy,
            icon: Icon(Icons.more_vert_rounded, size: 20, color: t.muted),
            style: IconButton.styleFrom(minimumSize: const Size.square(44)),
            onSelected: onCommand,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _TemplateCommand.rename,
                child: Text(l10n.planTemplateRename),
              ),
              PopupMenuItem(
                value: _TemplateCommand.delete,
                child: Text(l10n.commonDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A template just deleted: a quiet line with Undo.
class _DeletedRow extends StatelessWidget {
  const _DeletedRow({super.key, required this.name, required this.onUndo});

  final String name;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 6, 4),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.planTemplateDeleted(name),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(color: t.text2),
              ),
            ),
          ),
          TextButton(
            onPressed: onUndo,
            style: TextButton.styleFrom(
              foregroundColor: healthNumberColor(t),
              minimumSize: const Size(0, 44),
            ),
            child: Text(l10n.undoAction),
          ),
        ],
      ),
    );
  }
}

/// Before applying a template: it replaces the weekly plan; one-day changes
/// are reset too unless switched off. Pops with that choice.
class _ApplyDialog extends StatefulWidget {
  const _ApplyDialog({required this.name});

  final String name;

  @override
  State<_ApplyDialog> createState() => _ApplyDialogState();
}

class _ApplyDialogState extends State<_ApplyDialog> {
  bool _reset = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    return AlertDialog(
      title: Text(l10n.planTemplateApplyTitle(widget.name)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.planTemplateApplyBody),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _reset,
            activeTrackColor: t.areaHealth,
            onChanged: (on) => setState(() => _reset = on),
            title: Text(l10n.planTemplateResetChanged),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_reset),
          child: Text(l10n.planTemplateApply),
        ),
      ],
    );
  }
}

/// Asks for a template name (at most [MealPlanLimits.maxNameLength]
/// characters), starting from [initial]. Null when cancelled.
Future<String?> showPlanNameDialog(
  BuildContext context, {
  required String title,
  required String initial,
  required String confirmLabel,
}) => showDialog<String>(
  context: context,
  builder: (_) =>
      _NameDialog(title: title, initial: initial, confirmLabel: confirmLabel),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.initial,
    required this.confirmLabel,
  });

  final String title;
  final String initial;
  final String confirmLabel;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial,
  );
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.l10n.planTemplateNameRequired);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          LengthLimitingTextInputFormatter(MealPlanLimits.maxNameLength),
        ],
        decoration: InputDecoration(
          labelText: l10n.planTemplateName,
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
