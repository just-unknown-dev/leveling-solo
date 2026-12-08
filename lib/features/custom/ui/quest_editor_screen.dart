import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../data/quest.dart';
import '../state/custom_controller.dart';
import 'quest_templates.dart';

/// Create a new quest (optionally from a [QuestTemplate]) or edit the title
/// and description of an existing one. A new quest gets its level-1
/// milestones here; later levels add theirs on the quest's page.
class QuestEditorScreen extends StatefulWidget {
  const QuestEditorScreen({super.key, this.existing, this.template});

  final Quest? existing;

  /// Prefills a new quest. When null, the route's `template` query parameter
  /// (see [QuestTemplate.editorLocation]) is used, if any.
  final QuestTemplate? template;

  @override
  State<QuestEditorScreen> createState() => _QuestEditorScreenState();
}

class _QuestEditorScreenState extends State<QuestEditorScreen> {
  static const int _initialMilestones = 3;

  bool _saving = false;
  bool _prefilled = false;
  final CustomController _controller = JustDi.get<CustomController>();
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _description = TextEditingController();
  final List<_MilestoneField> _milestones = [
    for (var i = 0; i < _initialMilestones; i++) _MilestoneField(),
  ];

  bool get _isEditing => widget.existing != null;

  bool get _canAddMilestone =>
      _milestones.length < CustomController.maxMilestonesPerLevel;

  @override
  void initState() {
    super.initState();
    final quest = widget.existing;
    if (quest != null) {
      _title.text = quest.title;
      _description.text = quest.description;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    if (_isEditing) return;
    final template =
        widget.template ??
        QuestTemplate.byId(
          GoRouter.maybeOf(context)?.state.uri.queryParameters['template'],
        );
    if (template == null) return;
    final l10n = context.l10n;
    _title.text = template.title(l10n);
    final steps = template.milestones(l10n);
    while (_milestones.length < steps.length) {
      _milestones.add(_MilestoneField());
    }
    for (var i = 0; i < steps.length; i++) {
      _milestones[i].controller.text = steps[i];
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    for (final field in _milestones) {
      field.dispose();
    }
    super.dispose();
  }

  void _addMilestone() {
    if (!_canAddMilestone) return;
    final field = _MilestoneField();
    setState(() => _milestones.add(field));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) field.focus.requestFocus();
    });
  }

  void _removeMilestone(_MilestoneField field) {
    if (_milestones.length <= 1) return;
    setState(() => _milestones.remove(field));
    // The field still uses them until the next frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) => field.dispose());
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
    if (_isEditing) {
      await _controller.updateQuest(
        widget.existing!.copyWith(
          title: _title.text.trim(),
          description: _description.text.trim(),
        ),
      );
    } else {
      await _controller.addQuest(
        title: _title.text,
        description: _description.text,
        milestones: [for (final field in _milestones) field.controller.text],
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? l10n.questsEditorEditTitle : l10n.questsEditorNewTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ReadableListView(
          maxWidth: AppLayout.form,
          padding: const EdgeInsets.fromLTRB(20, AppSpacing.sm, 20, 40),
          children: [
            TextFormField(
              controller: _title,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              // Fields grow instead of scrolling inside the page.
              maxLines: null,
              decoration: InputDecoration(
                labelText: l10n.questsTitleLabel,
                hintText: l10n.questsTitleHint,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.questsTitleRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _description,
              minLines: 2,
              maxLines: null,
              decoration: InputDecoration(
                labelText: l10n.questsDescriptionLabel,
                hintText: l10n.questsDescriptionHint,
              ),
            ),
            if (!_isEditing) ...[
              const SizedBox(height: AppSpacing.xl),
              HudLabel(l10n.questsLevelMilestonesHeader(1)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.questsEditorMilestonesHelp,
                style: Theme.of(context).textTheme.bodySmall!
                    .copyWith(color: t.muted),
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < _milestones.length; i++)
                Padding(
                  key: _milestones[i].key,
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _milestoneRow(i),
                ),
              if (_canAddMilestone)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _addMilestone,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.questsAddMilestoneLabel),
                  ),
                )
              else
                MutedHint(
                  l10n.questsMilestoneLimitHint(
                    CustomController.maxMilestonesPerLevel,
                  ),
                ),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _isEditing
                    ? l10n.questsSaveChangesButton
                    : l10n.questsCreateQuestButton,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _milestoneRow(int index) {
    final l10n = context.l10n;
    final field = _milestones[index];
    final last = index == _milestones.length - 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            controller: field.controller,
            focusNode: field.focus,
            keyboardType: TextInputType.text,
            textInputAction: last ? TextInputAction.done : TextInputAction.next,
            maxLines: null,
            decoration: InputDecoration(
              labelText: l10n.questsMilestoneNumberLabel(index + 1),
            ),
            validator: (_) =>
                index == 0 &&
                    _milestones.every((m) => m.controller.text.trim().isEmpty)
                ? l10n.questsMilestoneRequired
                : null,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: IconButton(
            tooltip: l10n.questsRemoveMilestoneTooltip(index + 1),
            onPressed: _milestones.length > 1
                ? () => _removeMilestone(field)
                : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
        ),
      ],
    );
  }
}

/// One milestone input of a new quest.
class _MilestoneField {
  final TextEditingController controller = TextEditingController();
  final FocusNode focus = FocusNode();
  final Key key = UniqueKey();

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}
