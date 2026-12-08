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
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../../shared/widgets/undo_snackbar.dart';
import '../data/habit.dart';
import '../domain/habit_framework.dart';
import '../state/habits_controller.dart';
import 'habit_actions.dart';
import 'habit_glyphs.dart';
import 'habit_labels.dart';
import 'widgets/habit_heatmap.dart';
import 'widgets/level_segments.dart';

enum _MenuAction { archive }

/// One habit: today's check-off first, then streaks, level progress (and
/// level actions), the completion history and the level path.
class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({super.key, required this.habitUid});

  final String habitUid;

  @override
  Widget build(BuildContext context) {
    final controller = JustDi.get<HabitsController>();
    return SignalBuilder<Map<String, HabitStats>>(
      signal: controller.stats,
      builder: (context, _, _) {
        final l10n = context.l10n;
        final habit = controller.habitByUid(habitUid);
        return Scaffold(
          appBar: CustomAppBar(
            title: l10n.habitsDetailTitle,
            actions: habit == null
                ? null
                : [
                    IconButton(
                      tooltip: l10n.commonEdit,
                      icon: const Icon(Icons.edit_rounded),
                      onPressed: () => context.push(Routes.habitEdit(habitUid)),
                    ),
                    PopupMenuButton<_MenuAction>(
                      tooltip: l10n.habitsMoreOptions,
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (action) => switch (action) {
                        _MenuAction.archive => _archive(
                          context,
                          controller,
                          habit,
                        ),
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: _MenuAction.archive,
                          child: Row(
                            children: [
                              Icon(
                                Icons.archive_outlined,
                                color: context.tokens.text2,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Text(l10n.habitsArchiveHabit),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
          ),
          body: habit == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      l10n.habitsNotFound,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge!
                          .copyWith(color: context.tokens.text2),
                    ),
                  ),
                )
              : _Body(
                  habit: habit,
                  stats: controller.statsFor(habit),
                  controller: controller,
                ),
        );
      },
    );
  }

  Future<void> _archive(
    BuildContext context,
    HabitsController controller,
    Habit habit,
  ) async {
    final message = context.l10n.habitsArchivedSnack(habit.name);
    await controller.archiveHabit(habit);
    if (!context.mounted) return;
    showUndoSnackBar(
      context,
      message: message,
      onUndo: () => controller.unarchive(habit.uid),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.habits);
    }
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.habit,
    required this.stats,
    required this.controller,
  });

  final Habit habit;
  final HabitStats stats;
  final HabitsController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final unit = stats.unit.name;
    final accent = habit.category.colorIn(t);
    return ReadableListView(
      padding: const EdgeInsets.fromLTRB(20, AppSpacing.sm, 20, 32),
      children: [
        _Header(habit: habit, stats: stats),
        const SizedBox(height: AppSpacing.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatTile(
                  glyph: PixelGlyph.spark,
                  color: t.reward,
                  value: stats.currentStreak,
                  label: l10n.habitsCurrentStreakLabel(unit),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatTile(
                  glyph: PixelGlyph.star,
                  color: accent,
                  value: stats.longestStreak,
                  label: l10n.habitsLongestStreakLabel(unit),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _LevelCard(habit: habit, stats: stats, controller: controller),
        const SizedBox(height: AppSpacing.lg),
        HabitHeatmap(
          habit: habit,
          completions: controller.completionsFor(habit.uid),
          today: controller.today,
        ),
        const SizedBox(height: AppSpacing.lg),
        _LevelPath(habit: habit),
        if (habit.ifThenFallback.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _IfThenCard(text: habit.ifThenFallback),
        ],
      ],
    );
  }
}

/// The habit's card: category icon, name and schedule, the level with its
/// progress in the category colour, and today's check-off.
class _Header extends StatelessWidget {
  const _Header({required this.habit, required this.stats});

  final Habit habit;
  final HabitStats stats;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final accent = habit.category.colorIn(t);
    return StatusPanel(
      accent: accent,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AreaIconTile(
                glyph: habit.category.glyph,
                color: accent,
                size: 48,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HudLabel(habit.category.title, color: accent),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text(habit.name, style: text.headlineSmall),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      scheduleLabel(habit.schedule),
                      style: text.bodySmall!.copyWith(
                        fontSize: 12,
                        color: t.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  l10n.habitsLevelWithTitle(habit.level, habit.levelInfo.title),
                  style: text.titleSmall,
                ),
              ),
              if (!stats.isMaxLevel) ...[
                const SizedBox(width: AppSpacing.sm),
                Text(
                  levelProgressLabel(stats),
                  style: context.textStyles.stat.copyWith(
                    fontSize: 13,
                    color: t.text2,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LevelSegments(stats: stats, height: 7, color: accent),
          const SizedBox(height: AppSpacing.lg),
          _TodayAction(habit: habit, done: stats.doneToday, color: accent),
        ],
      ),
    );
  }
}

/// The primary action: "Complete today", or "Done today" with Undo.
class _TodayAction extends StatelessWidget {
  const _TodayAction({
    required this.habit,
    required this.done,
    required this.color,
  });

  final Habit habit;
  final bool done;

  /// The habit's category colour.
  final Color color;

  static const double _height = 56;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    if (!done) {
      return FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(_height),
        ),
        onPressed: () => completeHabitToday(habit),
        icon: const Icon(Icons.check_rounded),
        label: Text(l10n.habitsCompleteForToday),
      );
    }
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            color.withValues(alpha: t.isNight ? 0.14 : 0.10),
            t.surface,
          ),
          borderRadius: BorderRadius.circular(_height / 2),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _height),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 6),
            child: Row(
              children: [
                // The same filled check as on the Habits list.
                ExcludeSemantics(
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check_rounded, size: 16, color: t.onMana),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.habitsCompletedToday,
                    style: Theme.of(context).textTheme.titleSmall!
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => undoHabitToday(habit),
                  child: Text(l10n.undoAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A streak number as a small tile with its pixel icon.
class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.glyph,
    required this.color,
    required this.value,
    required this.label,
  });

  final PixelGlyph glyph;
  final Color color;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GameTile(
      padding: const EdgeInsets.all(12),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AreaIconTile(glyph: glyph, color: color, size: 32),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    '$value',
                    maxLines: 1,
                    style: context.textStyles.statLarge.copyWith(fontSize: 26),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall!
                  .copyWith(fontSize: 12, color: t.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// How the next level is earned, and level up / drop.
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.habit,
    required this.stats,
    required this.controller,
  });

  final Habit habit;
  final HabitStats stats;
  final HabitsController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return GameTile(
      // Lifted, in the reward colour, once the next level is earned.
      state: stats.canLevelUp ? GameTileState.active : GameTileState.plain,
      accent: t.reward,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.habitsLevelProgressTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            stats.isMaxLevel
                ? l10n.habitsMaxLevelNote
                : levelUpRequirement(habit.schedule, stats.periodsRequired),
            style: text.bodySmall!.copyWith(color: t.text2),
          ),
          if (stats.canLevelUp) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () => _levelUp(context),
              icon: const Icon(Icons.arrow_upward_rounded),
              label: Text(l10n.habitsLevelUpButton(habit.level + 1)),
            ),
          ],
          if (stats.canDropLevel) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _confirmDropLevel(context),
                icon: const Icon(Icons.arrow_downward_rounded),
                label: Text(
                  stats.shouldSuggestDropLevel
                      ? l10n.habitsDropLevelSuggested(habit.level - 1)
                      : l10n.habitsDropLevelButton(habit.level - 1),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _levelUp(BuildContext context) async {
    final message = context.l10n.habitsLeveledUpSnack;
    await controller.levelUp(habit);
    JustDi.get<HapticsService>().medium();
    unawaited(JustDi.get<SfxService>().play(Sfx.levelUp));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDropLevel(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await confirmDialog(
      context,
      title: l10n.habitsDropLevelDialogTitle(habit.level - 1),
      body: l10n.habitsDropLevelDialogBody,
      confirmLabel: l10n.habitsDropLevelConfirm,
    );
    if (confirmed) await controller.dropLevel(habit);
  }
}

/// The four framework levels, with the habit's current one highlighted.
class _LevelPath extends StatelessWidget {
  const _LevelPath({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final accent = habit.category.colorIn(t);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.habitsLevelPathTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.md),
          for (final info in HabitFramework.levels)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: MergeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LevelDot(
                      level: info.level,
                      current: habit.level,
                      color: accent,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            info.title,
                            style: text.titleSmall!.copyWith(
                              color: info.level == habit.level
                                  ? t.text
                                  : t.text2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            info.activity,
                            style: text.bodySmall!.copyWith(
                              fontSize: 12,
                              color: t.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A level number as a small square badge: filled with the category
/// [color] for the current level, tinted for passed levels, plain for the
/// ones ahead.
class _LevelDot extends StatelessWidget {
  const _LevelDot({
    required this.level,
    required this.current,
    required this.color,
  });

  final int level;
  final int current;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (Color fill, Color ink) = switch (level.compareTo(current)) {
      0 => (color, t.onMana),
      < 0 => (
        Color.alphaBlend(color.withValues(alpha: 0.16), t.surface),
        t.text,
      ),
      _ => (t.raised, t.text2),
    };
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$level',
        textScaler: TextScaler.noScaling,
        style: context.textStyles.stat.copyWith(fontSize: 13, color: ink),
      ),
    );
  }
}

class _IfThenCard extends StatelessWidget {
  const _IfThenCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.habitsIfThenTitle, style: styles.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            text,
            style: styles.bodyMedium!.copyWith(color: context.tokens.text2),
          ),
        ],
      ),
    );
  }
}
