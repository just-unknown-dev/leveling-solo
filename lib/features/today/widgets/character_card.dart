import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/leveling/life_category.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/settings/app_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/attribute_row.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/rank_badge.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../../custom/state/custom_controller.dart';
import '../../finances/state/finances_controller.dart';
import '../../games/widgets/game_widgets.dart' show MotesPill;
import '../../habits/state/habits_controller.dart';
import '../../health/state/health_controller.dart';
import '../../pip/ui/character_portrait.dart';
import '../../pip/ui/pip_mood.dart';
import '../../rewards/state/rewards_controller.dart';
import '../state/daily_quests_controller.dart';
import '../state/today_pip_line.dart';

/// The Today character card: Pip in a lit portrait, the rank gem, level and
/// XP, a line from Pip and one attribute per life area. Every number
/// appears once.
class CharacterCard extends StatelessWidget {
  const CharacterCard({
    super.key,
    required this.xpBarKey,
    required this.quests,
    required this.mood,
    required this.onOpen,
  });

  /// Key of the XP bar, where completed quests send their XP orb.
  final GlobalKey xpBarKey;

  /// Today's checklist: Pip's line and the Habits number come from it.
  final DailyQuestsController quests;

  /// Lets the screen flash Pip's expression (a cheer after a quest).
  final PipMood mood;

  /// Opens an area's tab or editor.
  final void Function(String route) onOpen;

  @override
  Widget build(BuildContext context) {
    return StatusPanel(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 14),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TopRow(),
            const SizedBox(height: 1),
            _Hero(xpBarKey: xpBarKey, quests: quests, mood: mood),
            _SpeechBubble(quests: quests),
            const SizedBox(height: 12),
            _Attributes(quests: quests, onOpen: onOpen),
          ],
        ),
      ),
    );
  }
}

/// "STATUS" and the motes pill (hidden when rewards aren't wired up).
class _TopRow extends StatelessWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context) {
    final rewards = JustDi.getOrNull<RewardsController>();
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Expanded(
            child: HudLabel(
              context.l10n.todayStatusLabel,
              color: context.tokens.mana,
            ),
          ),
          if (rewards != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _MotesPill(rewards: rewards),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The motes balance as a small gold pill; opens Pip's grove, where motes
/// are spent. The tap target is 44 px tall around the pill.
class _MotesPill extends StatelessWidget {
  const _MotesPill({required this.rewards});

  final RewardsController rewards;

  @override
  Widget build(BuildContext context) {
    final settings = JustDi.getOrNull<AppSettings>();
    return SignalConsumer(
      signals: [rewards.balance, ?settings?.pipName],
      builder: (context, _) => MotesPill(
        count: rewards.motes,
        onTap: () => unawaited(context.push(Routes.grove)),
        hint: context.l10n.pipNoticeHint(
          settings?.pipName.value ?? AppSettings.defaultPipName,
        ),
      ),
    );
  }
}

/// Pip's portrait beside the rank gem, level, XP bar and XP numbers.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.xpBarKey,
    required this.quests,
    required this.mood,
  });

  final GlobalKey xpBarKey;
  final DailyQuestsController quests;
  final PipMood mood;

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.get<XpEngine>();
    return SignalConsumer(
      signals: todayPipSignals(quests),
      builder: (context, _) {
        final t = context.tokens;
        final l10n = context.l10n;
        final progress = xp.progress.value;
        final level = progress.level;
        final rank = PlayerRank.forLevel(level);
        final line = todayPipLine(quests, l10n);
        final numbers = TextStyle(
          fontFamily: AppTypography.display,
          fontWeight: FontWeight.w500,
          fontSize: 12,
          height: 1.3,
          color: t.muted,
          fontFeatures: AppTypography.tabular,
        );
        final current = NumberFormat.decimalPattern(
          l10n.localeName,
        ).format(progress.xpIntoLevel);

        return Row(
          children: [
            ValueListenableBuilder<PipExpression?>(
              valueListenable: mood,
              builder: (context, _, _) =>
                  CharacterPortrait(expression: mood.resolve(line.expression)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MergeSemantics(
                    child: Row(
                      children: [
                        RankGem(rank: rank, size: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Flexible(
                                    child: HudLabel(l10n.todayLevelLabel),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '$level',
                                    maxLines: 1,
                                    style: context.textStyles.statLarge
                                        .copyWith(fontSize: 32),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              _RankLine(rank: rank),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  XpBar(
                    key: xpBarKey,
                    fraction: progress.fraction,
                    height: 7,
                    segments: 10,
                    semanticsLabel: l10n.todayXpBarLabel(level + 1),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 10,
                    runSpacing: 2,
                    children: [
                      _highlighted(
                        l10n.todayXpProgress(
                          progress.xpIntoLevel,
                          progress.xpForNextLevel,
                        ),
                        current,
                        numbers,
                        numbers.copyWith(color: t.mana),
                      ),
                      Text(
                        l10n.todayXpToNext(progress.xpRemaining, level + 1),
                        style: numbers,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "E-rank · Awakened": the rank in its gem's colour, the title quieter.
class _RankLine extends StatelessWidget {
  const _RankLine({required this.rank});

  final PlayerRank rank;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final gem = t.gem(rank);
    // Lifted toward the letter colour so it reads at 13 px in Night.
    final accent = t.isNight
        ? Color.lerp(gem.stroke, gem.letter, 0.4)!
        : gem.stroke;
    final style = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(color: t.text2);
    return _highlighted(
      l10n.rankBadgeLabel(rank.letter, rank.title),
      l10n.appRankGemLabel(rank.letter),
      style,
      style.copyWith(color: accent, fontWeight: FontWeight.w600),
      maxLines: 2,
    );
  }
}

/// [text] with the first [part] in [partStyle] (all of it in [style] when
/// the translation doesn't contain [part]).
Widget _highlighted(
  String text,
  String part,
  TextStyle style,
  TextStyle partStyle, {
  int? maxLines,
}) {
  final i = part.isEmpty ? -1 : text.indexOf(part);
  return Text.rich(
    TextSpan(
      children: i < 0
          ? [TextSpan(text: text)]
          : [
              if (i > 0) TextSpan(text: text.substring(0, i)),
              TextSpan(text: part, style: partStyle),
              if (i + part.length < text.length)
                TextSpan(text: text.substring(i + part.length)),
            ],
    ),
    style: style,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
  );
}

/// Pip's line as a speech bubble pointing up at the portrait; opens the
/// grove. Hidden while the companion is turned off.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.quests});

  final DailyQuestsController quests;

  /// Where the tail sits, from the card's start edge: under Pip.
  static const double _tailStart = 41;
  static const double _tail = 10;

  @override
  Widget build(BuildContext context) {
    final settings = JustDi.getOrNull<AppSettings>();
    return SignalConsumer(
      signals: [
        ...todayPipSignals(quests),
        ?settings?.companion,
        ?settings?.pipName,
      ],
      builder: (context, _) {
        if (settings != null && !settings.companion.value) {
          return const SizedBox.shrink();
        }
        final t = context.tokens;
        final l10n = context.l10n;
        final line = todayPipLine(quests, l10n);
        final name = settings?.pipName.value ?? AppSettings.defaultPipName;
        void open() => unawaited(context.push(Routes.grove));

        final fill = t.raised;
        final edge = BorderSide(color: Color.lerp(t.line, t.muted, 0.12)!);
        // The accent mixed toward the text colour: readable on the bubble.
        final textColor = t.isNight
            ? Color.lerp(t.mana, Colors.white, 0.65)!
            : Color.lerp(t.mana, t.text, 0.3)!;
        final radius = BorderRadius.circular(12);

        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Semantics(
            button: true,
            label: line.text,
            hint: l10n.pipNoticeHint(name),
            onTap: open,
            excludeSemantics: true,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Material(
                  color: fill,
                  shape: RoundedRectangleBorder(
                    borderRadius: radius,
                    side: edge,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: open,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          9,
                          8,
                          9,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                line.text,
                                style: Theme.of(context).textTheme.bodySmall!
                                    .copyWith(color: textColor),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: t.mana,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // The tail: a square turned 45°, bordered on its upper edges,
                // covering the bubble's edge where they meet.
                PositionedDirectional(
                  start: _tailStart - _tail / 2,
                  top: -_tail / 2 - 1,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: math.pi / 4,
                      child: Container(
                        width: _tail,
                        height: _tail,
                        decoration: BoxDecoration(
                          color: fill,
                          border: Border(top: edge, left: edge),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Habits, Health, Money and Quests under a divider: two by two, or one
/// per row when a label and its value wouldn't fit in half the card (large
/// text, long translations).
class _Attributes extends StatelessWidget {
  const _Attributes({required this.quests, required this.onOpen});

  final DailyQuestsController quests;
  final void Function(String route) onOpen;

  static const double _gap = 16;

  @override
  Widget build(BuildContext context) {
    final habits = JustDi.get<HabitsController>();
    final health = JustDi.get<HealthController>();
    final finances = JustDi.get<FinancesController>();
    final custom = JustDi.get<CustomController>();
    return SignalConsumer(
      signals: [
        quests.quests,
        habits.habits,
        health.todayFood,
        health.calorieTarget,
        finances.monthTransactions,
        finances.recentTransactions,
        finances.currencyCode,
        finances.onboardingDone,
        finances.savingsGoal,
        custom.activeQuests,
        custom.milestonesByQuest,
      ],
      builder: (context, _) {
        final t = context.tokens;
        final attributes = [
          _habits(context, habits),
          _health(context, health),
          _money(context, finances),
          _quests(context, custom),
        ];
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final half = (constraints.maxWidth - _gap) / 2;
                final twoUp = attributes.every(
                  (a) => a.widthNeeded(context) <= half,
                );
                final rows = <Widget>[];
                final perRow = twoUp ? 2 : 1;
                for (var i = 0; i < attributes.length; i += perRow) {
                  if (rows.isNotEmpty) rows.add(const SizedBox(height: 6));
                  rows.add(
                    twoUp
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _row(context, attributes[i])),
                              const SizedBox(width: _gap),
                              Expanded(child: _row(context, attributes[i + 1])),
                            ],
                          )
                        : _row(context, attributes[i]),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rows,
                );
              },
            ),
          ),
        );
      },
    );
  }

  _Attribute _habits(BuildContext context, HabitsController habits) {
    final l10n = context.l10n;
    final label = l10n.navHabits;
    if (habits.habits.value.isEmpty) {
      return _Attribute(
        LifeCategory.habits,
        label,
        l10n.todayAttrStartOne,
        route: Routes.habitNew,
      );
    }
    final due = [
      for (final q in quests.quests.value)
        if (q.kind == DailyQuestKind.habit) q,
    ];
    if (due.isEmpty) {
      return _Attribute(
        LifeCategory.habits,
        label,
        l10n.todayStatNone,
        fraction: 0,
        semantics: l10n.todayStatNoneSemantics(label),
      );
    }
    final done = due.where((q) => q.done).length;
    return _Attribute(
      LifeCategory.habits,
      label,
      l10n.todayStatHabitsValue(done, due.length),
      fraction: done / due.length,
      semantics: l10n.todayStatHabitsSemantics(done, due.length),
    );
  }

  _Attribute _health(BuildContext context, HealthController health) {
    final l10n = context.l10n;
    final kcal = health.caloriesToday;
    return _Attribute(
      LifeCategory.health,
      l10n.navHealth,
      _grouped(l10n.commonKcal(kcal), kcal, l10n.localeName),
      fraction: health.calorieFraction,
      semantics: l10n.todayStatHealthSemantics(kcal),
    );
  }

  _Attribute _money(BuildContext context, FinancesController finances) {
    final l10n = context.l10n;
    final label = l10n.navMoney;
    final started =
        finances.onboardingDone.value ||
        finances.recentTransactions.value.isNotEmpty;
    if (!started) {
      return _Attribute(
        LifeCategory.finances,
        label,
        l10n.todayAttrSetUp,
        route: Routes.financeOnboarding,
      );
    }
    final net = finances.monthNet;
    final amount =
        '${net > 0 ? '+' : ''}${finances.format(net, compact: true)}';
    // The month's net, with the bar toward the savings goal.
    return _Attribute(
      LifeCategory.finances,
      label,
      amount,
      fraction: finances.savingsFraction,
      semantics: l10n.todayStatMoneySemantics(amount),
    );
  }

  _Attribute _quests(BuildContext context, CustomController custom) {
    final l10n = context.l10n;
    final label = l10n.navQuests;
    final open = custom.activeQuests.value
        .where((q) => !q.isCompleted && !q.archived)
        .toList();
    if (open.isEmpty) {
      return _Attribute(
        LifeCategory.custom,
        label,
        l10n.todayAttrStartOne,
        route: Routes.questNew,
      );
    }
    // How far along the open quests are, on average.
    final progress =
        open.map(custom.completionFraction).reduce((a, b) => a + b) /
        open.length;
    return _Attribute(
      LifeCategory.custom,
      label,
      NumberFormat.decimalPattern(l10n.localeName).format(open.length),
      fraction: progress,
      semantics: l10n.todayStatQuestsSemantics(open.length),
    );
  }

  Widget _row(BuildContext context, _Attribute a) {
    final target = a.route ?? a.area.route;
    void open() => onOpen(target);
    // AttributeRow replaces its content's semantics; this keeps the tap
    // reachable for screen readers.
    return Semantics(
      onTap: open,
      child: AttributeRow(
        glyph: a.area.glyph,
        color: context.tokens.area(a.area),
        label: a.label,
        value: a.value,
        fraction: a.fraction,
        onTap: open,
        semanticsLabel: a.semantics ?? '${a.label}: ${a.value}',
      ),
    );
  }
}

/// What one [AttributeRow] shows. With no [fraction] it invites setting the
/// area up; a tap opens [route] (the area's tab by default).
class _Attribute {
  const _Attribute(
    this.area,
    this.label,
    this.value, {
    this.fraction,
    this.semantics,
    this.route,
  });

  final LifeCategory area;
  final String label;
  final String value;
  final double? fraction;
  final String? semantics;
  final String? route;

  /// Width of the row with nothing cut short, measured with
  /// [AttributeRow]'s metrics: a 12 px glyph, two 6 px gaps, the label in
  /// HUD capitals and the value.
  double widthNeeded(BuildContext context) {
    final styles = context.textStyles;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double width(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    final valueStyle = fraction == null
        ? const TextStyle(
            fontFamily: AppTypography.sans,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          )
        : styles.stat.copyWith(fontSize: 13, fontWeight: FontWeight.w600);
    return 12 +
        6 +
        width(label.toUpperCase(), styles.hud.copyWith(fontSize: 11)) +
        6 +
        width(value, valueStyle) +
        2;
  }
}

/// [text] with [value] written with digit grouping ("1,240 kcal"), for
/// translations that take a plain number.
String _grouped(String text, int value, String locale) => text.replaceFirst(
  '$value',
  NumberFormat.decimalPattern(locale).format(value),
);
