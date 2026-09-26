import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/quest.dart';
import '../data/quest_milestone.dart';
import '../state/custom_controller.dart';

/// Detail screen for one custom quest: the current level's milestones, the
/// level-up / completion action and the history of earlier levels.
class QuestDetailScreen extends StatefulWidget {
  const QuestDetailScreen({super.key, required this.questUid});

  final String questUid;

  @override
  State<QuestDetailScreen> createState() => _QuestDetailScreenState();
}

class _QuestDetailScreenState extends State<QuestDetailScreen> {
  final CustomController _controller = JustDi.get<CustomController>();
  final TextEditingController _newMilestone = TextEditingController();

  @override
  void dispose() {
    _newMilestone.dispose();
    super.dispose();
  }

  Future<void> _showRenameMilestoneDialog(QuestMilestone milestone) async {
    final renamed = await showDialog<String>(
      context: context,
      builder: (context) => _RenameMilestoneDialog(initial: milestone.title),
    );
    if (renamed == null) return;
    await _controller.renameMilestone(milestone, renamed);
  }

  Future<void> _confirmDeleteQuest(Quest quest) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.questsDeleteDialogTitle),
        content: Text(context.l10n.questsDeleteDialogBody(quest.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _controller.deleteQuest(quest);
    if (!mounted) return;
    context.pop();
  }

  Future<void> _addMilestone(Quest quest) async {
    final title = _newMilestone.text;
    if (title.trim().isEmpty) return;
    await _controller.addMilestone(quest, title);
    _newMilestone.clear();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.questsDetailTitle)),
      body: SignalConsumer(
        signals: [
          _controller.activeQuests,
          _controller.archivedQuests,
          _controller.milestonesByQuest,
        ],
        builder: (context, _) {
          final quest = _controller.questByUid(widget.questUid);
          if (quest == null) {
            return Center(child: Text(l10n.questsNotFound));
          }
          final milestones = _controller.currentMilestones(quest);
          final past = _controller.pastMilestones(quest);
          final editable = _controller.isEditable(quest);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _HeaderCard(
                quest: quest,
                controller: _controller,
                onLevelUp: () async {
                  await _controller.levelUpQuest(quest);
                  _toast(l10n.questsLevelUpToast(quest.level + 1));
                },
                onComplete: () async {
                  await _controller.completeQuest(quest);
                  _toast(l10n.questsCompleteToast);
                },
                onDelete: () => _confirmDeleteQuest(quest),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.questsLevelMilestonesHeader(quest.level),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (editable) ...[
                TextField(
                  controller: _newMilestone,
                  onSubmitted: (_) => _addMilestone(quest),
                  decoration: InputDecoration(
                    labelText: l10n.questsAddMilestoneLabel,
                    suffixIcon: IconButton(
                      onPressed: () => _addMilestone(quest),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (milestones.isEmpty)
                Text(
                  l10n.questsNoMilestonesHint,
                  style: const TextStyle(color: AppColors.textMuted),
                )
              else
                ...milestones.map(
                  (milestone) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _MilestoneTile(
                      milestone: milestone,
                      onToggle: editable
                          ? () => _controller.toggleMilestone(milestone)
                          : null,
                      onEdit: editable
                          ? () => _showRenameMilestoneDialog(milestone)
                          : null,
                      onDelete: editable
                          ? () => _controller.deleteMilestone(milestone)
                          : null,
                    ),
                  ),
                ),
              if (past.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.questsEarlierLevelsHeader,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final milestone in past)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.questsPastMilestone(
                              milestone.level,
                              milestone.title,
                            ),
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.quest,
    required this.controller,
    required this.onLevelUp,
    required this.onComplete,
    required this.onDelete,
  });

  final Quest quest;
  final CustomController controller;
  final VoidCallback onLevelUp;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final atMax = quest.level >= QuestRules.maxLevel;
    final String requirement;
    if (quest.isCompleted) {
      requirement = l10n.questsCompletedOn(quest.completedOn!.toDateTime());
    } else if (atMax) {
      requirement = l10n.questsFinalLevelRequirement;
    } else {
      requirement = l10n.questsLevelRequirement(quest.level, quest.level + 1);
    }

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            quest.title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.questsLevelOfMax(quest.level, QuestRules.maxLevel),
            style: const TextStyle(
              color: AppColors.custom,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (quest.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              quest.description,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            requirement,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: atMax
                    ? FilledButton.icon(
                        onPressed: controller.canComplete(quest)
                            ? onComplete
                            : null,
                        icon: const Icon(Icons.emoji_events_rounded),
                        label: Text(
                          quest.isCompleted
                              ? l10n.questsCompletedButton
                              : l10n.questsCompleteQuestButton,
                        ),
                      )
                    : FilledButton.icon(
                        onPressed: controller.canLevelUp(quest)
                            ? onLevelUp
                            : null,
                        icon: const Icon(Icons.arrow_upward_rounded),
                        label: Text(l10n.questsLevelUpButton),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/custom/${quest.uid}/edit'),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.commonEdit),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => quest.archived
                ? controller.restoreQuest(quest)
                : controller.archiveQuest(quest),
            icon: Icon(
              quest.archived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined,
            ),
            label: Text(
              quest.archived
                  ? l10n.questsRestoreQuestButton
                  : l10n.questsArchiveQuestButton,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l10n.questsDeleteQuestButton),
          ),
        ],
      ),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({
    required this.milestone,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final QuestMilestone milestone;
  final VoidCallback? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Checkbox(
            value: milestone.completed,
            activeColor: AppColors.custom,
            onChanged: onToggle == null ? null : (_) => onToggle!(),
          ),
          Expanded(
            child: Text(
              milestone.title,
              style: TextStyle(
                color: milestone.completed
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
                decoration: milestone.completed
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, color: AppColors.textMuted),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.textMuted,
            ),
          ),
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
