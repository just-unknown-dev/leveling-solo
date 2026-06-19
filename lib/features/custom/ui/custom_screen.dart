import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
import '../state/custom_controller.dart';

/// Custom home: user-defined quests with progress through milestones.
class CustomScreen extends StatefulWidget {
  const CustomScreen({super.key});

  @override
  State<CustomScreen> createState() => _CustomScreenState();
}

class _CustomScreenState extends State<CustomScreen> {
  final CustomController _controller = JustDi.get<CustomController>();

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom')),
      body: SignalConsumer(
        signals: [
          _controller.activeQuests,
          _controller.archivedQuests,
          _controller.milestonesByQuest,
        ],
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _SummaryCard(controller: _controller),
            const SizedBox(height: AppSpacing.lg),
            if (_controller.activeQuests.value.isEmpty)
              const _MutedHint(
                'No custom quests yet. Create one to start earning XP.',
              )
            else
              ..._controller.activeQuests.value.map(
                (quest) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _QuestCard(
                    controller: _controller,
                    questId: quest.id ?? 0,
                  ),
                ),
              ),
            if (_controller.archivedQuests.value.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              const Text(
                'Archived',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ..._controller.archivedQuests.value.map(
                (quest) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _QuestCard(
                    controller: _controller,
                    questId: quest.id ?? 0,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/custom/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New quest'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.controller});
  final CustomController controller;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: LinearGradient(
        colors: [AppColors.custom.withValues(alpha: 0.22), Colors.transparent],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.custom),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Design your own questline',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Create a personal objective, break it into small milestones, and level it up as you progress.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _SummaryStat(
                  label: 'Active quests',
                  value: '${controller.activeQuestCount}',
                  color: AppColors.custom,
                ),
              ),
              Expanded(
                child: _SummaryStat(
                  label: 'Completed milestones',
                  value: '${controller.completedMilestoneCount}',
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.controller, required this.questId});

  final CustomController controller;
  final int questId;

  @override
  Widget build(BuildContext context) {
    final quest = controller.questById(questId);
    if (quest == null) return const SizedBox.shrink();
    final milestones = controller.milestonesForQuest(questId);
    final completed = controller.completedForQuest(questId);
    final fraction = controller.completionFraction(questId);

    return GlassCard(
      onTap: () => context.push('/custom/$questId'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.custom.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: const Icon(
                  Icons.flag_rounded,
                  color: AppColors.custom,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quest.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Level ${quest.level} · $completed/${milestones.length} milestones',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
          if (quest.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              quest.description,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 9,
              backgroundColor: AppColors.surfaceHigh,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.custom),
            ),
          ),
        ],
      ),
    );
  }
}

class _MutedHint extends StatelessWidget {
  const _MutedHint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
    );
  }
}
