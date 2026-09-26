import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/game/game_host.dart';
import '../../../core/game/game_surface.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/rank_badge.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../scene/celebration_scene.dart';
import '../state/celebration_moment.dart';
import 'celebrate_labels.dart';
import 'celebration_pip.dart';

/// Opens the rank-up moment as a see-through page over the app.
Route<void> rankUpRoute({
  required RankUpMoment moment,
  required int totalXp,
  CelebrationPipStyle style = const CelebrationPipStyle(),
  bool cutscene = false,
  GameHost? host,
}) => PageRouteBuilder<void>(
  opaque: false,
  transitionDuration: const Duration(milliseconds: 300),
  reverseTransitionDuration: const Duration(milliseconds: 250),
  pageBuilder: (context, animation, secondaryAnimation) => RankUpOverlay(
    moment: moment,
    totalXp: totalXp,
    style: style,
    cutscene: cutscene,
    host: host,
  ),
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
);

/// The rank-up moment: the screen dims, a short engine cutscene plays
/// (Pip glows, spins, evolves; confetti) and the rank card appears
/// (design: Moments storyboard and LevelUp).
///
/// Without [cutscene] (reduced motion, no engine) the card shows at once.
/// Skip jumps to the card; Continue or back closes the page.
class RankUpOverlay extends StatefulWidget {
  const RankUpOverlay({
    super.key,
    required this.moment,
    required this.totalXp,
    this.style = const CelebrationPipStyle(),
    this.cutscene = false,
    this.host,
  });

  final RankUpMoment moment;
  final int totalXp;
  final CelebrationPipStyle style;
  final bool cutscene;

  /// Defaults to the registered [GameHost].
  final GameHost? host;

  /// The card comes in anyway if the cutscene has not started by then (the
  /// engine was taken or failed) or not reached the card by [cardDeadline].
  static const Duration startDeadline = Duration(milliseconds: 900);
  static const Duration cardDeadline = Duration(milliseconds: 4500);

  @override
  State<RankUpOverlay> createState() => _RankUpOverlayState();
}

class _RankUpOverlayState extends State<RankUpOverlay> {
  CelebrationScene? _scene;
  late bool _showCard = !widget.cutscene;
  final List<Timer> _timers = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.cutscene || _scene != null) return;
    final t = context.tokens;
    final scene = CelebrationScene.rankUp(
      fromLevel: widget.moment.fromLevel,
      toLevel: widget.moment.toLevel,
      pipKey: widget.style.keys(night: t.isNight),
      colors: CelebrationColors.of(
        t,
        from: widget.moment.fromRank,
        to: widget.moment.toRank,
      ),
    );
    _scene = scene;
    scene.beat.addListener(_onBeat);
    _timers
      ..add(
        Timer(RankUpOverlay.startDeadline, () {
          if (scene.beat.value == CelebrationBeat.waiting) _revealCard();
        }),
      )
      ..add(Timer(RankUpOverlay.cardDeadline, _revealCard));
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _scene?.beat.removeListener(_onBeat);
    super.dispose();
  }

  void _onBeat() {
    final beat = _scene?.beat.value;
    if (beat == CelebrationBeat.card || beat == CelebrationBeat.done) {
      _revealCard();
    }
  }

  void _revealCard() {
    if (!mounted || _showCard) return;
    setState(() => _showCard = true);
  }

  void _skip() {
    _scene?.skip();
    _revealCard();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final scene = _scene;
    final animate = !MediaQuery.disableAnimationsOf(context);
    final card = RankUpCard(
      moment: widget.moment,
      totalXp: widget.totalXp,
      style: widget.style,
      onContinue: () => Navigator.of(context).maybePop(),
    );
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: t.bg.withValues(alpha: 0.94)),
          if (scene != null)
            GameSurface(
              scene: scene,
              host: widget.host,
              interactive: false,
              fallback: const SizedBox.shrink(),
            ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AnimatedOpacity(
                    opacity: _showCard ? 1 : 0,
                    duration: animate
                        ? const Duration(milliseconds: 400)
                        : Duration.zero,
                    curve: Curves.easeOut,
                    child: AnimatedScale(
                      scale: _showCard ? 1 : 0.94,
                      duration: animate
                          ? const Duration(milliseconds: 400)
                          : Duration.zero,
                      curve: Curves.easeOutCubic,
                      child: _showCard
                          ? card
                          : ExcludeSemantics(child: IgnorePointer(child: card)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!_showCard)
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextButton(
                    onPressed: _skip,
                    child: Text(context.l10n.celebrateSkip),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The rank card: SYSTEM NOTICE, the new rank gem, the rank title, what
/// changed for Pip, total XP, the next rank (with a bar of one block per
/// rank) and Continue.
class RankUpCard extends StatelessWidget {
  const RankUpCard({
    super.key,
    required this.moment,
    required this.totalXp,
    required this.onContinue,
    this.style = const CelebrationPipStyle(),
  });

  final RankUpMoment moment;
  final int totalXp;
  final CelebrationPipStyle style;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final theme = Theme.of(context).textTheme;
    final styles = context.textStyles;
    final rank = moment.toRank;
    final gem = t.gem(rank);
    final accent = gem.stroke;
    // The gem's accent as text: lifted toward its letter colour in Night,
    // the darker letter colour in Day, so it reads at every size.
    final accentText = t.isNight
        ? Color.lerp(gem.stroke, gem.letter, 0.4)!
        : gem.letter;
    final form = PipForm.forRank(rank);
    final next = rank.next;
    final body = theme.bodyMedium?.copyWith(color: t.text2);
    final rankLabel = l10n.rankBadgeLabel(rank.letter, rank.title);
    final rankPart = l10n.appRankGemLabel(rank.letter);

    return StatusPanel(
      accent: accent,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HudLabel(l10n.celebrateSystemNotice),
          const SizedBox(height: 18),
          SizedBox.square(
            dimension: 150,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 120,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withValues(alpha: 0.28),
                          accent.withValues(alpha: 0),
                        ],
                        stops: const [0, 0.7],
                      ),
                    ),
                  ),
                ),
                RankGem(rank: rank, size: 112),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.celebrateRankUp.toUpperCase(),
            semanticsLabel: l10n.celebrateRankUp,
            style: styles.hud.copyWith(
              color: accentText,
              fontSize: 12,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: rankLabel.startsWith(rankPart)
                  ? [
                      TextSpan(
                        text: rankPart,
                        style: TextStyle(color: accentText),
                      ),
                      TextSpan(text: rankLabel.substring(rankPart.length)),
                    ]
                  : [TextSpan(text: rankLabel)],
            ),
            textAlign: TextAlign.center,
            style: theme.headlineSmall?.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: t.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.celebrateRankReached(moment.toLevel),
            textAlign: TextAlign.center,
            style: body?.copyWith(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 18),
          DecoratedBox(
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.25)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
              child: Row(
                children: [
                  style.avatar(
                    moment.toLevel,
                    expression: PipExpression.cheer,
                    size: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          form.grewLine(pipName()),
                          style: theme.titleSmall?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: t.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.celebrateGrowthRule,
                          style: body?.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                children: [
                  _StatRow(
                    label: l10n.celebrateTotalXp,
                    value: NumberFormat.decimalPattern().format(totalXp),
                  ),
                  const SizedBox(height: 10),
                  _StatRow(
                    label: l10n.celebrateNextRank,
                    value: next == null
                        ? l10n.celebrateTopRank
                        : l10n.rankNextAt(next.letter, next.minLevel),
                  ),
                  const SizedBox(height: 10),
                  // The rank ladder, E to S: one block per rank. The rows
                  // above already say where the player stands.
                  ExcludeSemantics(
                    child: XpBar(
                      fraction: (rank.index + 1) / PlayerRank.values.length,
                      segments: PlayerRank.values.length,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onContinue,
              child: Text(l10n.celebrateContinue),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final theme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(label, style: theme.bodyMedium?.copyWith(color: t.muted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.textStyles.stat.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
