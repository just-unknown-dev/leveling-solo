import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/leveling/life_category.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';

/// One daily quest as a game tile: the area's icon, the title and a line
/// under it, the XP it pays and a round check in the area's colour.
///
/// Done tiles go quiet; the [active] one (the next thing to do) is lifted.
class DailyQuestTile extends StatelessWidget {
  const DailyQuestTile({
    super.key,
    required this.area,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.checkLabel,
    required this.onOpen,
    this.active = false,
    this.checkTooltip,
    this.onTick,
    this.rewardLabel,
  });

  final LifeCategory area;
  final String title;

  /// The line under the title; empty hides it.
  final String subtitle;
  final bool done;

  /// The next quest to do: lifted, with an edge in the area's colour.
  final bool active;

  /// What a screen reader says for the check ("Complete: Read").
  final String checkLabel;

  /// The check's tooltip; defaults to [checkLabel].
  final String? checkTooltip;

  /// The check was pressed; receives the check's context (where the XP orb
  /// starts). Null disables the check.
  final void Function(BuildContext tickContext)? onTick;

  /// Opens the quest's page or editor.
  final VoidCallback onOpen;

  /// The XP it pays, e.g. "+10 XP" (null: none).
  final String? rewardLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final color = t.area(area);
    final onTick = this.onTick;
    final rewardLabel = this.rewardLabel;
    return GameTile(
      state: done
          ? GameTileState.done
          : (active ? GameTileState.active : GameTileState.plain),
      accent: color,
      onTap: onOpen,
      child: Row(
        children: [
          AreaIconTile(glyph: area.glyph, color: color, dim: done),
          const SizedBox(width: 10),
          Expanded(
            child: _TitleBlock(
              title: title,
              subtitle: subtitle,
              titleStyle: text.bodyMedium!.copyWith(
                height: 1.3,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: done ? t.text2 : t.text,
              ),
            ),
          ),
          if (rewardLabel != null) ...[
            const SizedBox(width: 8),
            _Reward(label: rewardLabel, done: done),
          ],
          const SizedBox(width: 2),
          Builder(
            builder: (tickContext) => GameCheckButton(
              done: done,
              color: color,
              semanticLabel: checkLabel,
              tooltip: checkTooltip,
              onPressed: onTick == null ? null : () => onTick(tickContext),
            ),
          ),
        ],
      ),
    );
  }
}

/// A prompt to start an area (first habit, first quest, money): a dashed
/// invitation with a chevron, never something to tick off.
class DailyQuestInviteTile extends StatelessWidget {
  const DailyQuestInviteTile({
    super.key,
    required this.area,
    required this.title,
    required this.subtitle,
    required this.onOpen,
  });

  final LifeCategory area;
  final String title;
  final String subtitle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final color = t.area(area);
    return Semantics(
      button: true,
      label: title,
      hint: subtitle,
      onTap: onOpen,
      excludeSemantics: true,
      child: GameTile(
        state: GameTileState.invite,
        accent: color,
        onTap: onOpen,
        padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 12, 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              AreaIconTile(glyph: area.glyph, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: _TitleBlock(
                  title: title,
                  subtitle: subtitle,
                  titleStyle: text.bodyMedium!.copyWith(
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, size: 20, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

/// "+10 XP": a gold chip while open, soft gold text once earned.
class _Reward extends StatelessWidget {
  const _Reward({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = TextStyle(
      fontFamily: AppTypography.display,
      fontSize: 12,
      height: 1.3,
      fontWeight: done ? FontWeight.w500 : FontWeight.w600,
      fontFeatures: AppTypography.tabular,
    );
    if (done) {
      // Between muted and gold: at least 4.5:1 on the done tile.
      return Text(
        label,
        maxLines: 1,
        style: style.copyWith(color: Color.lerp(t.muted, t.reward, 0.6)),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.reward.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: t.reward.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          // Day gold is nudged darker to stay 4.5:1 on the gold tint.
          style: style.copyWith(
            color: t.isNight ? t.reward : Color.lerp(t.reward, t.text, 0.15),
          ),
        ),
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.title,
    required this.subtitle,
    required this.titleStyle,
  });

  final String title;
  final String subtitle;
  final TextStyle titleStyle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: titleStyle,
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
              fontWeight: FontWeight.w400,
              color: t.muted,
            ),
          ),
        ],
      ],
    );
  }
}

/// "DAILY QUESTS", a row of small progress pips and "2 of 3 done".
class DailyQuestsHeader extends StatelessWidget {
  const DailyQuestsHeader({
    super.key,
    required this.label,
    required this.done,
    required this.total,
    required this.progressLabel,
  });

  final String label;
  final int done;
  final int total;

  /// "2 of 3 done"; shown with the pips when [total] is above 0.
  final String progressLabel;

  /// Longer lists scale onto this many pips.
  static const int maxPips = 8;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final pips = total > maxPips ? maxPips : total;
    // Full only when everything is done.
    final filled = done >= total ? pips : (done * pips / total).floor();
    // Day's hairline colour is too faint for an empty pip on the page.
    final empty = t.isNight ? t.line : Color.lerp(t.line, t.muted, 0.2)!;
    // The count moves under the label when both don't fit on one line.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        HudLabel(label, color: t.text2),
        if (total > 0)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < pips; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i < filled ? t.mana : empty,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  progressLabel,
                  style: Theme.of(context).textTheme.labelMedium!.copyWith(
                    color: t.text2,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
