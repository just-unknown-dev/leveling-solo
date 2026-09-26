import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/hud_label.dart';
import '../../data/habit.dart';
import '../habit_glyphs.dart';
import '../habit_labels.dart';
import 'level_segments.dart';

/// A habit on the Habits list, as a character-card tile: the category's
/// pixel icon, name, level and schedule, level progress as segments in the
/// category colour, the streak and a round check to tick it off today.
///
/// Done today it turns quieter; [isNext] lifts it as the next habit to do.
/// With [resting] it is a dashed "rest day" tile instead: a weekday habit
/// off its schedule, or a weekly habit whose target is already met.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.stats,
    required this.onComplete,
    required this.onTap,
    this.resting = false,
    this.isNext = false,
  });

  final Habit habit;
  final HabitStats stats;
  final VoidCallback onComplete;
  final VoidCallback onTap;
  final bool resting;

  /// The first open habit of the day, drawn as the active tile.
  final bool isNext;

  static const EdgeInsetsGeometry _padding = EdgeInsetsDirectional.fromSTEB(
    12,
    12,
    4,
    12,
  );

  @override
  Widget build(BuildContext context) =>
      resting ? _buildResting(context) : _buildOpen(context);

  Widget _buildOpen(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final color = habit.category.colorIn(t);
    final done = stats.doneToday;
    final streak = stats.currentStreak;

    return GameTile(
      state: done
          ? GameTileState.done
          : (isNext ? GameTileState.active : GameTileState.plain),
      accent: color,
      onTap: onTap,
      padding: _padding,
      child: Row(
        children: [
          AreaIconTile(glyph: habit.category.glyph, color: color, dim: done),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Title(
                  name: habit.name,
                  meta: l10n.habitsCardSubtitle(
                    habit.level,
                    habit.levelInfo.title,
                    scheduleLabel(habit.schedule),
                  ),
                  nameColor: done ? t.text2 : t.text,
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) => Row(
                    children: [
                      Expanded(
                        child: LevelSegments(stats: stats, color: color),
                      ),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth * 0.55,
                        ),
                        child: Text(
                          streakLabel(stats),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.stat.copyWith(
                            fontSize: 12,
                            color: streak > 0 ? t.reward : t.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (stats.canLevelUp)
                  _Note(
                    icon: Icons.arrow_upward_rounded,
                    color: t.reward,
                    text: l10n.habitsReadyToLevelUp,
                  ),
                if (stats.shouldSuggestDropLevel)
                  _Note(
                    icon: Icons.warning_amber_rounded,
                    color: t.danger,
                    text: l10n.habitsNudgeMissedTwice,
                  )
                else if (stats.shouldNudge)
                  _Note(
                    icon: Icons.warning_amber_rounded,
                    color: t.danger,
                    text: l10n.habitsNudgeMissedOnce,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          HabitCompleteButton(
            name: habit.name,
            done: done,
            color: color,
            onPressed: done ? null : onComplete,
          ),
        ],
      ),
    );
  }

  Widget _buildResting(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final detail = stats.unit == PeriodUnit.week
        ? l10n.habitsDoneThisWeek(stats.completionsThisWeek)
        : streakLabel(stats);

    // One node for screen readers: name, schedule and "rest day".
    return MergeSemantics(
      child: GameTile(
        state: GameTileState.invite,
        accent: t.muted,
        onTap: onTap,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            AreaIconTile(
              glyph: habit.category.glyph,
              color: habit.category.colorIn(t),
              dim: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Title(
                name: habit.name,
                meta: l10n.habitsRestMeta(
                  scheduleLabel(habit.schedule),
                  detail,
                ),
                nameColor: t.text2,
              ),
            ),
            const SizedBox(width: 10),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: t.line),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: HudLabel(l10n.habitsLegendRestDay),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The round check-off of a habit, in its category [color]: a ring while
/// open, filled with a tick once done today. 44 px, labelled "Complete X"
/// or "X, done today" for screen readers.
class HabitCompleteButton extends StatelessWidget {
  const HabitCompleteButton({
    super.key,
    required this.name,
    required this.done,
    required this.color,
    this.onPressed,
  });

  /// The habit's name, for the accessible label.
  final String name;
  final bool done;
  final Color color;

  /// Null disables the button (e.g. once done).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GameCheckButton(
      done: done,
      color: color,
      semanticLabel: done
          ? l10n.habitsDoneTodayStatus(name)
          : l10n.habitsCompleteHabitAction(name),
      onPressed: onPressed,
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.name, required this.meta, this.nameColor});

  final String name;
  final String meta;
  final Color? nameColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: text.titleMedium!.copyWith(
            fontSize: 15,
            color: nameColor ?? t.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          meta,
          style: text.bodySmall!.copyWith(fontSize: 12, color: t.muted),
        ),
      ],
    );
  }
}

/// A one-line hint under the tile ("Ready to level up", a missed-day nudge).
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
