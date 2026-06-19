import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/quest_milestone.dart';
import '../state/custom_controller.dart';

/// Detail screen for one custom quest and its milestones.
class QuestDetailScreen extends StatefulWidget {
  const QuestDetailScreen({super.key, required this.questId});

  final int questId;

  @override
  State<QuestDetailScreen> createState() => _QuestDetailScreenState();
}

class _QuestDetailScreenState extends State<QuestDetailScreen> {
  final CustomController _controller = JustDi.get<CustomController>();
  final TextEditingController _newMilestone = TextEditingController();

  Future<void> _showRenameMilestoneDialog(QuestMilestone milestone) async {
    final controller = TextEditingController(text: milestone.title);
    final renamed = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename milestone'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Milestone title'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (renamed == null) return;
    await _controller.renameMilestone(milestone, renamed);
  }

  Future<void> _confirmDeleteQuest(int questId) async {
    final quest = _controller.questById(questId);
    if (quest == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete quest?'),
        content: Text(
          'This will permanently remove "${quest.title}" and all of its milestones.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await _controller.deleteQuest(quest);
    if (!mounted) return;
    context.pop();
  }

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _newMilestone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quest details')),
      body: SignalConsumer(
        signals: [
          _controller.activeQuests,
          _controller.archivedQuests,
          _controller.milestonesByQuest,
        ],
        builder: (context, _) {
          final quest = _controller.questById(widget.questId);
          if (quest == null) {
            return const Center(child: Text('Quest not found'));
          }
          final milestones = _controller.milestonesForQuest(widget.questId);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              GlassCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quest.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Level ${quest.level}',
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
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: quest.archived
                                ? null
                                : () async {
                                    await _controller.levelUpQuest(quest);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Quest level up! Now Level ${quest.level + 1}.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                            icon: const Icon(Icons.arrow_upward_rounded),
                            label: const Text('Level up'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                context.push('/custom/edit', extra: quest),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: () => quest.archived
                          ? _controller.restoreQuest(quest)
                          : _controller.archiveQuest(quest),
                      icon: Icon(
                        quest.archived
                            ? Icons.unarchive_outlined
                            : Icons.archive_outlined,
                      ),
                      label: Text(
                        quest.archived ? 'Restore quest' : 'Archive quest',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: () => _confirmDeleteQuest(widget.questId),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Delete quest'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _newMilestone,
                decoration: InputDecoration(
                  labelText: 'Add milestone',
                  suffixIcon: IconButton(
                    onPressed: quest.archived
                        ? null
                        : () async {
                            await _controller.addMilestone(
                              widget.questId,
                              _newMilestone.text,
                            );
                            _newMilestone.clear();
                          },
                    icon: const Icon(Icons.add_rounded),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (milestones.isEmpty)
                const Text(
                  'No milestones yet. Add one above.',
                  style: TextStyle(color: AppColors.textMuted),
                )
              else
                ...milestones.map(
                  (milestone) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _MilestoneTile(
                      milestone: milestone,
                      onToggle: quest.archived
                          ? null
                          : () => _controller.toggleMilestone(milestone),
                      onEdit: quest.archived
                          ? null
                          : () => _showRenameMilestoneDialog(milestone),
                      onDelete: quest.archived
                          ? null
                          : () => _controller.deleteMilestone(milestone),
                    ),
                  ),
                ),
            ],
          );
        },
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
