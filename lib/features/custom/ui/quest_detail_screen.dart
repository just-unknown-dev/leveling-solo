import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../../shared/widgets/undo_snackbar.dart';
import '../data/quest.dart';
import '../data/quest_milestone.dart';
import '../state/custom_controller.dart';
import 'quest_widgets.dart';

enum _QuestAction { archive, unarchive, delete }

enum _MilestoneAction { rename, delete }

/// One quest: its level and the level-up action, the current level's
/// milestones and the history of earlier levels.
class QuestDetailScreen extends StatefulWidget {
  const QuestDetailScreen({super.key, required this.questUid});

  final String questUid;

  @override
  State<QuestDetailScreen> createState() => _QuestDetailScreenState();
}

class _QuestDetailScreenState extends State<QuestDetailScreen> {
  final CustomController _controller = JustDi.get<CustomController>();
  final HapticsService _haptics = JustDi.get<HapticsService>();
  final SfxService _sfx = JustDi.get<SfxService>();
  final TextEditingController _newMilestone = TextEditingController();

  /// The quest being deleted: still shown while the page closes.
  Quest? _deleted;

  @override
  void dispose() {
    _newMilestone.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.quests);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggle(QuestMilestone milestone) async {
    if (milestone.completed) {
      _haptics.selection();
    } else {
      _haptics.light();
      unawaited(_sfx.play(Sfx.questDone));
    }
    await _controller.toggleMilestone(milestone);
  }

  Future<void> _levelUp(Quest quest) async {
    _haptics.medium();
    await _controller.levelUpQuest(quest);
    if (!mounted) return;
    _toast(context.l10n.questsLevelUpToast(quest.level + 1));
  }

  Future<void> _complete(Quest quest) async {
    _haptics.medium();
    unawaited(_sfx.play(Sfx.questDone));
    await _controller.completeQuest(quest);
    if (!mounted) return;
    _toast(context.l10n.questsCompleteToast);
  }

  Future<void> _onQuestAction(Quest quest, _QuestAction action) async {
    switch (action) {
      case _QuestAction.archive:
        await _controller.archiveQuest(quest);
        if (!mounted) return;
        showUndoSnackBar(
          context,
          message: context.l10n.questsArchivedToast,
          onUndo: () => _controller.unarchiveQuest(quest),
        );
        _close();
      case _QuestAction.unarchive:
        await _controller.unarchiveQuest(quest);
      case _QuestAction.delete:
        await _deleteQuest(quest);
    }
  }

  Future<void> _deleteQuest(Quest quest) async {
    final l10n = context.l10n;
    final confirmed = await confirmDialog(
      context,
      title: l10n.questsDeleteDialogTitle,
      body: l10n.questsDeleteDialogBody(quest.title),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _deleted = quest;
    await _controller.deleteQuest(quest);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: l10n.questsDeletedToast,
      onUndo: () => _controller.restoreQuest(quest.uid),
    );
    _close();
  }

  Future<void> _renameMilestone(QuestMilestone milestone) async {
    final renamed = await showDialog<String>(
      context: context,
      builder: (context) => _RenameMilestoneDialog(initial: milestone.title),
    );
    if (renamed == null) return;
    await _controller.renameMilestone(milestone, renamed);
  }

  Future<void> _deleteMilestone(QuestMilestone milestone) async {
    await _controller.deleteMilestone(milestone);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: context.l10n.questsMilestoneDeletedToast,
      onUndo: () => _controller.restoreMilestone(milestone),
    );
  }

  Future<void> _addMilestone(Quest quest) async {
    final title = _newMilestone.text;
    if (title.trim().isEmpty) return;
    await _controller.addMilestone(quest, title);
    _newMilestone.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SignalConsumer(
      signals: [
        _controller.activeQuests,
        _controller.archivedQuests,
        _controller.milestonesByQuest,
      ],
      builder: (context, _) {
        final quest = _controller.questByUid(widget.questUid) ?? _deleted;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.questsDetailTitle),
            actions: quest == null || _deleted != null
                ? null
                : [
                    IconButton(
                      tooltip: l10n.commonEdit,
                      onPressed: () =>
                          context.push(Routes.questEdit(quest.uid)),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    PopupMenuButton<_QuestAction>(
                      tooltip: l10n.questsQuestMenuTooltip,
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (action) => _onQuestAction(quest, action),
                      itemBuilder: (context) => [
                        if (quest.archived)
                          PopupMenuItem(
                            value: _QuestAction.unarchive,
                            child: _MenuRow(
                              icon: Icons.unarchive_outlined,
                              label: l10n.questsUnarchiveQuestButton,
                            ),
                          )
                        else
                          PopupMenuItem(
                            value: _QuestAction.archive,
                            child: _MenuRow(
                              icon: Icons.archive_outlined,
                              label: l10n.questsArchiveQuestButton,
                            ),
                          ),
                        PopupMenuItem(
                          value: _QuestAction.delete,
                          child: _MenuRow(
                            icon: Icons.delete_outline_rounded,
                            label: l10n.questsDeleteQuestButton,
                            color: context.tokens.danger,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
          ),
          body: quest == null
              ? Center(child: MutedHint(l10n.questsNotFound))
              : _body(context, quest),
        );
      },
    );
  }

  Widget _body(BuildContext context, Quest quest) {
    final l10n = context.l10n;
    final t = context.tokens;
    final milestones = _controller.currentMilestones(quest);
    final past = _controller.pastMilestones(quest);
    final editable = _deleted == null && _controller.isEditable(quest);
    final done = _controller.completedAtCurrentLevel(quest);
    final accent = quest.archived ? t.muted : t.areaQuests;
    // The next thing to do: the first open milestone.
    final next = editable
        ? milestones.where((m) => !m.completed).firstOrNull
        : null;

    return ReadableListView(
      padding: const EdgeInsets.fromLTRB(20, AppSpacing.sm, 20, 40),
      children: [
        _Header(
          quest: quest,
          controller: _controller,
          onLevelUp: () => _levelUp(quest),
          onComplete: () => _complete(quest),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: HudLabel(
                l10n.questsLevelMilestonesHeader(quest.level),
                color: accent,
              ),
            ),
            if (milestones.isNotEmpty)
              Text(
                l10n.questsCardMilestones(done, milestones.length),
                style: context.textStyles.stat.copyWith(
                  fontSize: 12,
                  color: t.muted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (milestones.isEmpty) MutedHint(l10n.questsNoMilestonesYet),
        for (final milestone in milestones)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _MilestoneTile(
              milestone: milestone,
              color: accent,
              isNext: milestone.uid == next?.uid,
              onToggle: editable ? () => _toggle(milestone) : null,
              onRename: editable ? () => _renameMilestone(milestone) : null,
              onDelete: editable ? () => _deleteMilestone(milestone) : null,
            ),
          ),
        if (editable) ...[
          const SizedBox(height: AppSpacing.xs),
          if (_controller.canAddMilestone(quest))
            TextField(
              controller: _newMilestone,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addMilestone(quest),
              decoration: InputDecoration(
                labelText: l10n.questsAddMilestoneLabel,
                suffixIcon: IconButton(
                  tooltip: l10n.questsAddMilestoneLabel,
                  onPressed: () => _addMilestone(quest),
                  icon: const Icon(Icons.add_rounded),
                ),
              ),
            )
          else
            MutedHint(
              l10n.questsMilestoneLimitHint(
                CustomController.maxMilestonesPerLevel,
              ),
            ),
        ],
        if (past.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          HudLabel(l10n.questsEarlierLevelsHeader),
          const SizedBox(height: 10),
          for (final milestone in past)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: PixelIcon(PixelGlyph.tick, color: t.muted),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.questsPastMilestone(
                        milestone.level,
                        milestone.title,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium!
                          .copyWith(color: t.muted),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.quest,
    required this.controller,
    required this.onLevelUp,
    required this.onComplete,
  });

  final Quest quest;
  final CustomController controller;
  final VoidCallback onLevelUp;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final styles = context.textStyles;
    const maxLevel = QuestRules.maxLevel;
    final atMax = quest.level >= maxLevel;
    final String requirement;
    if (quest.isCompleted) {
      requirement = l10n.questsCompletedOn(quest.completedOn!.toDateTime());
    } else if (quest.archived) {
      requirement = l10n.questsArchivedNote;
    } else if (atMax) {
      requirement = l10n.questsFinalLevelRequirement;
    } else {
      requirement = l10n.questsLevelRequirement(quest.level, quest.level + 1);
    }

    final Widget action;
    if (atMax) {
      action = FilledButton.icon(
        onPressed: controller.canComplete(quest) ? onComplete : null,
        icon: const Icon(Icons.emoji_events_outlined),
        label: Text(
          quest.isCompleted
              ? l10n.questsCompletedButton
              : l10n.questsCompleteQuestButton,
        ),
      );
    } else {
      action = FilledButton.icon(
        onPressed: controller.canLevelUp(quest) ? onLevelUp : null,
        icon: const Icon(Icons.arrow_upward_rounded),
        label: Text(l10n.questsLevelUpButton),
      );
    }

    final accent = quest.archived ? t.muted : t.areaQuests;
    return StatusPanel(
      accent: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AreaIconTile(
                glyph: quest.isCompleted ? PixelGlyph.star : PixelGlyph.flag,
                color: accent,
                size: 44,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(quest.title, style: text.headlineSmall),
                ),
              ),
            ],
          ),
          if (quest.description.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              quest.description,
              style: text.bodyMedium!.copyWith(color: t.text2),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Semantics(
                label: l10n.questsLevelOfMax(quest.level, maxLevel),
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HudLabel(l10n.questsLevelLabel, color: accent),
                    const SizedBox(height: AppSpacing.xs),
                    Text.rich(
                      TextSpan(
                        text: '${quest.level}',
                        style: styles.statLarge,
                        children: [
                          TextSpan(
                            text: '/$maxLevel',
                            style: styles.stat.copyWith(color: t.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: QuestSegments(
                    total: maxLevel,
                    done: quest.isCompleted ? maxLevel : quest.level,
                    color: accent,
                    height: 7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(requirement, style: text.bodySmall!.copyWith(color: t.muted)),
          const SizedBox(height: AppSpacing.lg),
          action,
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? context.tokens.text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: fg),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: fg),
          ),
        ),
      ],
    );
  }
}

/// One milestone as a tile: a round check in the Quests colour and its
/// title, with a menu to rename or delete it. Done it turns quieter;
/// [isNext] lifts the first open one.
class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({
    required this.milestone,
    required this.color,
    required this.isNext,
    required this.onToggle,
    required this.onRename,
    required this.onDelete,
  });

  final QuestMilestone milestone;
  final Color color;
  final bool isNext;
  final VoidCallback? onToggle;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final done = milestone.completed;
    final toggle = onToggle;

    return GameTile(
      state: done
          ? GameTileState.done
          : (isNext ? GameTileState.active : GameTileState.plain),
      accent: color,
      padding: const EdgeInsetsDirectional.fromSTEB(2, 2, 0, 2),
      child: Row(
        children: [
          Expanded(
            // One checkbox for screen readers: the title, checked or not.
            child: MergeSemantics(
              child: Semantics(
                checked: done,
                enabled: toggle != null,
                child: InkWell(
                  onTap: toggle,
                  borderRadius: BorderRadius.circular(GameTile.radius - 2),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: GameCheckButton(
                            done: done,
                            color: color,
                            semanticLabel: milestone.title,
                            onPressed: toggle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              milestone.title,
                              style: Theme.of(context).textTheme.bodyMedium!
                                  .copyWith(
                                    fontWeight: done
                                        ? FontWeight.w500
                                        : FontWeight.w600,
                                    color: done ? t.text2 : t.text,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (onRename != null || onDelete != null)
            PopupMenuButton<_MilestoneAction>(
              tooltip: l10n.questsMilestoneMenuTooltip,
              icon: Icon(Icons.more_vert_rounded, color: t.muted),
              onSelected: (action) {
                switch (action) {
                  case _MilestoneAction.rename:
                    onRename?.call();
                  case _MilestoneAction.delete:
                    onDelete?.call();
                }
              },
              itemBuilder: (context) => [
                if (onRename != null)
                  PopupMenuItem(
                    value: _MilestoneAction.rename,
                    child: _MenuRow(
                      icon: Icons.edit_outlined,
                      label: l10n.questsRenameMilestoneAction,
                    ),
                  ),
                if (onDelete != null)
                  PopupMenuItem(
                    value: _MilestoneAction.delete,
                    child: _MenuRow(
                      icon: Icons.delete_outline_rounded,
                      label: l10n.commonDelete,
                      color: t.danger,
                    ),
                  ),
              ],
            )
          else
            const SizedBox(width: AppSpacing.md),
        ],
      ),
    );
  }
}

/// Owns its [TextEditingController] so it is disposed only after the dialog's
/// exit animation has finished rebuilding the field.
class _RenameMilestoneDialog extends StatefulWidget {
  const _RenameMilestoneDialog({required this.initial});

  final String initial;

  @override
  State<_RenameMilestoneDialog> createState() => _RenameMilestoneDialogState();
}

class _RenameMilestoneDialogState extends State<_RenameMilestoneDialog> {
  late final TextEditingController _title = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.questsRenameMilestoneTitle),
      content: TextField(
        controller: _title,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (value) => Navigator.of(context).pop(value),
        decoration: InputDecoration(labelText: l10n.questsMilestoneTitleLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_title.text),
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
