import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/area_buttons.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/pixel_stars.dart';
import '../../../shared/widgets/split_columns.dart';
import '../../../shared/widgets/undo_snackbar.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../data/habit.dart';
import '../state/habits_controller.dart';
import 'habit_actions.dart';
import 'widgets/habit_card.dart';

/// The Habits tab: today's progress and every active habit, with the ones
/// resting today (off their schedule or weekly target met) at the end.
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  static const double _gutter = 20;

  @override
  Widget build(BuildContext context) {
    final controller = JustDi.get<HabitsController>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        // Stats are recomputed whenever habits or completions change.
        child: SignalBuilder<Map<String, HabitStats>>(
          signal: controller.stats,
          builder: (context, _, _) => LayoutBuilder(
            builder: (context, box) {
              final habits = controller.habits.value;
              final active = controller.activeToday;
              final resting = [
                for (final habit in habits)
                  if (controller.isRestingToday(habit)) habit,
              ];
              // The next habit to do: the first one still open today.
              final next = active
                  .where((h) => !controller.statsFor(h).doneToday)
                  .firstOrNull;
              const padding = EdgeInsets.fromLTRB(
                _gutter,
                AppSpacing.sm,
                _gutter,
                AppSpacing.xl,
              );
              // Wide windows: the habits two to a row.
              final wide = box.fitsTwoColumns(padding);
              Widget card(Habit habit) => HabitCard(
                habit: habit,
                stats: controller.statsFor(habit),
                resting: controller.isRestingToday(habit),
                isNext: habit.uid == next?.uid,
                onComplete: () => _complete(context, habit),
                onTap: () => context.push(Routes.habit(habit.uid)),
              );
              return ListView(
                padding: box.centred(
                  padding,
                  wide ? AppLayout.wide : AppLayout.readable,
                ),
                children: [
                  const PixelStars(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: _Header(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (habits.isEmpty)
                    const _EmptyState()
                  else ...[
                    _TodayProgress(
                      done: active
                          .where((h) => controller.statsFor(h).doneToday)
                          .length,
                      total: active.length,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (wide) ...[
                      CardGrid(
                        children: [
                          for (final habit in [...active, ...resting])
                            KeyedSubtree(
                              key: ValueKey(habit.uid),
                              child: card(habit),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ] else
                      for (final habit in [...active, ...resting])
                        Padding(
                          key: ValueKey(habit.uid),
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: card(habit),
                        ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _complete(BuildContext context, Habit habit) async {
    final message = context.l10n.habitsCompletedSnack(habit.name);
    await completeHabitToday(habit);
    if (!context.mounted) return;
    showUndoSnackBar(
      context,
      message: message,
      onUndo: () => undoHabitToday(habit),
    );
  }
}

/// "DISCIPLINE / Habits" with the "+ New habit" pill.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HudLabel(
                  l10n.habitsDisciplineLabel,
                  color: context.tokens.areaHabits,
                ),
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.habitsScreenTitle,
                    style: text.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Flush right at its natural width; long translations shrink it
          // (up to 60% of the row) instead of overflowing.
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
            child: OutlinedButton.icon(
              onPressed: () => context.push(Routes.habitNew),
              style: AreaButtons.outlined(context, context.tokens.areaHabits)
                  .copyWith(
                    minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 16),
                    ),
                    textStyle: WidgetStatePropertyAll(text.labelLarge),
                  ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                l10n.habitsNewHabitButton,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "TODAY · 3 of 5 done" over a segmented bar in the Habits colour.
class _TodayProgress extends StatelessWidget {
  const _TodayProgress({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              Expanded(child: HudLabel(l10n.commonToday, color: t.areaHabits)),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.habitsTodayDone(done, total),
                style: context.textStyles.stat.copyWith(
                  fontSize: 12,
                  color: t.text2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        XpBar(
          fraction: total == 0 ? 0 : done / total,
          color: t.areaHabits,
          height: 7,
          // One block per habit (up to ten), like a game HUD.
          segments: total == 0 ? null : math.max(2, math.min(total, 10)),
          semanticsLabel: l10n.habitsDueTodayProgress(done, total),
        ),
      ],
    );
  }
}

/// No habits yet: a dashed invite tile to create the first one.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: GameTile(
            state: GameTileState.invite,
            accent: t.areaHabits,
            onTap: () => context.push(Routes.habitNew),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 14, 12, 14),
            child: Row(
              children: [
                AreaIconTile(glyph: PixelGlyph.bolt, color: t.areaHabits),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.habitsEmptyTitle,
                        style: text.titleMedium!.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.habitsEmptyBody,
                        style: text.bodySmall!.copyWith(
                          fontSize: 12,
                          color: t.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(Icons.chevron_right_rounded, color: t.areaHabits),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
