import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/game/game_host.dart';
import '../../../core/game/game_surface.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../../habits/state/habits_controller.dart';
import '../../pip/art/pip_image_cache.dart';
import '../../pip/ui/pip_avatar.dart';
import '../../rewards/state/boss_controller.dart';
import '../../rewards/state/rewards_controller.dart';
import '../art/boss_art.dart';
import '../art/boss_labels.dart';
import '../scene/boss_battle_scene.dart';

/// The weekly boss: this week's bad-habit monster, the hits the user's real
/// actions dealt it, and what beating it pays.
///
/// New hits are replayed on the battle stage (an engine scene; a static
/// Flutter stage when the engine is off) and then marked seen.
class BossScreen extends StatefulWidget {
  const BossScreen({super.key});

  /// Hits listed under "Last hits".
  static const int listedHits = 5;

  /// Height of the battle stage.
  static const double stageHeight = 232;

  @override
  State<BossScreen> createState() => _BossScreenState();
}

class _BossScreenState extends State<BossScreen> {
  final BossController _boss = JustDi.get<BossController>();
  final RewardsController _rewards = JustDi.get<RewardsController>();
  final HabitsController _habits = JustDi.get<HabitsController>();
  final XpEngine _xp = JustDi.get<XpEngine>();
  final GameHost? _host = JustDi.getOrNull<GameHost>();
  final Clock _clock = JustDi.get<Clock>();

  BossBattleScene? _scene;

  /// HP shown while the replay runs; null shows the real HP.
  final ValueNotifier<int?> _replayHp = ValueNotifier<int?>(null);
  bool _struck = false;
  bool _seen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scene != null) return;
    final t = context.tokens;
    final l10n = context.l10n;
    final state = _boss.state.value;
    final unseen = _boss.unseenHits.value;
    final dealt = unseen.fold(0, (sum, hit) => sum + hit.damage);
    final hpBefore = math.min(state.boss.maxHp, state.hp + dealt);
    _scene = BossBattleScene(
      boss: state.boss.id,
      pip: PipSpriteKey(
        level: _xp.progress.value.level,
        expression: PipExpression.cheer,
        sashArea: _sashArea(),
        accessories: _rewards.equipped.value,
        night: t.isNight,
      ),
      colors: BossBattleColors(
        background: _stageColor(t),
        ground: t.line,
        damage: t.reward,
        spark: t.gem(PlayerRank.s).stroke,
      ),
      damageText: (damage) => l10n.bossDamage(damage),
      onReplayStart: (hp) => _replayHp.value = hp,
      onHit: (hp) {
        _struck = true;
        _replayHp.value = hp;
      },
      onDone: _replayDone,
    )..replay(unseen, hpBefore: hpBefore);

    if (unseen.isEmpty) return;
    if (_engineWillRun) {
      _host?.status.addListener(_onHostStatus);
    } else {
      // The static stage shows the result right away.
      WidgetsBinding.instance.addPostFrameCallback((_) => _markSeen());
    }
  }

  bool get _engineWillRun {
    final status = _host?.status.value;
    return status != null &&
        status != GameHostStatus.disabled &&
        status != GameHostStatus.unavailable;
  }

  void _onHostStatus() {
    if (_engineWillRun) return;
    _host?.status.removeListener(_onHostStatus);
    _replayHp.value = null;
    _markSeen();
  }

  void _replayDone() {
    _replayHp.value = null;
    _markSeen();
  }

  void _markSeen() {
    if (_seen || !mounted) return;
    _seen = true;
    unawaited(_boss.markSeen());
  }

  @override
  void dispose() {
    _host?.status.removeListener(_onHostStatus);
    // Leaving mid-replay: what was shown counts as seen.
    if (_struck && !_seen) {
      _seen = true;
      unawaited(_boss.markSeen());
    }
    _replayHp.dispose();
    super.dispose();
  }

  XpCategory? _sashArea() => PipLook.topArea({
    for (final entry in _xp.categoryXp.value.entries)
      ?XpCategory.tryParse(entry.key): entry.value,
  });

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.grove);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: SignalConsumer(
          signals: [_boss.state, _boss.lastWeek, _habits.habits],
          builder: (context, _) {
            final state = _boss.state.value;
            final last = _boss.lastWeek.value;
            return ReadableListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                _Header(state: state, today: _clock.today(), onBack: _back),
                const SizedBox(height: 14),
                _Stage(state: state, scene: _scene!),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  bossFlavour(context.l10n, state.boss.id),
                  style: Theme.of(context).textTheme.bodySmall!
                      .copyWith(color: t.muted),
                ),
                const SizedBox(height: 14),
                ValueListenableBuilder<int?>(
                  valueListenable: _replayHp,
                  builder: (context, replayHp, _) =>
                      _HpBar(hp: replayHp ?? state.hp, maxHp: state.boss.maxHp),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.bossRule(_boss.policy.dailyCap),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 18),
                _RewardCard(state: state, motes: _rewards.policy.bossDefeat),
                const SizedBox(height: 18),
                HudLabel(context.l10n.bossLastHits),
                const SizedBox(height: AppSpacing.sm),
                _HitList(
                  hits: state.hits.reversed
                      .take(BossScreen.listedHits)
                      .toList(),
                  habitName: (uid) => _habits.habitByUid(uid)?.name,
                ),
                if (last.defeated || last.hits.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  HudLabel(context.l10n.bossLastWeekLabel),
                  const SizedBox(height: AppSpacing.sm),
                  _LastWeek(state: last),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The stage's fill: between the page background and a card.
Color _stageColor(AppTokens t) =>
    Color.alphaBlend(t.surface.withValues(alpha: 0.6), t.bg);

class _Header extends StatelessWidget {
  const _Header({
    required this.state,
    required this.today,
    required this.onBack,
  });

  final BossState state;
  final LocalDate today;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final daysLeft = math.max(1, today.daysUntil(state.week.sunday) + 1);
    return Row(
      children: [
        _RoundButton(
          icon: Icons.chevron_left_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HudLabel(l10n.bossScreenLabel, color: t.danger),
              const SizedBox(height: 2),
              Text(
                bossName(l10n, state.boss.id),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _Pill(
          text: state.defeated
              ? l10n.bossDefeatedBadge
              : l10n.bossDaysLeft(daysLeft),
          color: state.defeated ? t.positive : t.text2,
        ),
      ],
    );
  }
}

/// A 44 px round icon button with a tooltip.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      color: t.text2,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        backgroundColor: t.surface,
        shape: CircleBorder(side: BorderSide(color: t.line)),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 32, maxWidth: 140),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.line),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            text,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium!
                .copyWith(color: color),
          ),
        ),
      ),
    );
  }
}

/// The battle stage: the engine scene, or a still Flutter version of it.
class _Stage extends StatelessWidget {
  const _Stage({required this.state, required this.scene});

  final BossState state;
  final BossBattleScene scene;

  static const double radius = 18;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final borderRadius = BorderRadius.circular(radius);
    return SizedBox(
      height: BossScreen.stageHeight,
      child: CustomPaint(
        foregroundPainter: BracketFramePainter(color: t.danger, radius: radius),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _stageColor(t),
            borderRadius: borderRadius,
            border: Border.all(color: t.line),
          ),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: GameSurface(
              scene: scene,
              interactive: false,
              fallback: _StillStage(state: state),
            ),
          ),
        ),
      ),
    );
  }
}

/// The stage without the engine: Pip and the boss standing still, with the
/// latest hit's damage floating once above the boss.
class _StillStage extends StatelessWidget {
  const _StillStage({required this.state});

  final BossState state;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final lastHit = state.hits.isEmpty ? null : state.hits.last;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final layout = BossStageLayout(size);
        final cx = size.width / 2;
        final cy = size.height / 2;
        final bossId = state.boss.id;
        final bossLeft = cx + layout.bossX - layout.bossSize / 2;
        final bossTop = cy + layout.bossY(bossId) - layout.bossSize / 2;
        final spark = t.gem(PlayerRank.s).stroke;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: cy + layout.groundY,
              height: 2,
              child: ColoredBox(color: t.line),
            ),
            Positioned(
              left: cx + layout.pipX - layout.pipSize / 2,
              top: cy + layout.pipY - layout.pipSize / 2,
              child: PipAvatar.me(
                expression: state.defeated
                    ? PipExpression.happy
                    : PipExpression.cheer,
                size: layout.pipSize,
              ),
            ),
            Positioned(
              left: bossLeft,
              top: bossTop,
              child: BossSprite(
                id: bossId,
                size: layout.bossSize,
                opacity: state.defeated ? 0.35 : 1,
              ),
            ),
            if (lastHit != null && !state.defeated) ...[
              for (final (dx, dy, side, alpha) in const [
                (-0.08, 0.26, 6.0, 1.0),
                (-0.14, 0.37, 4.0, 1.0),
                (-0.03, 0.46, 4.0, 0.7),
              ])
                Positioned(
                  left: bossLeft + layout.bossSize * dx,
                  top: bossTop + layout.bossSize * dy,
                  child: ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: side,
                      child: ColoredBox(color: spark.withValues(alpha: alpha)),
                    ),
                  ),
                ),
              Positioned(
                left: bossLeft + layout.bossSize * 0.45,
                top: math.max(4, bossTop - 18),
                child: ExcludeSemantics(
                  child: _FloatingDamage(
                    text: context.l10n.bossDamage(lastHit.damage),
                    color: t.reward,
                    animate: !reduceMotion,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _FloatingDamage extends StatelessWidget {
  const _FloatingDamage({
    required this.text,
    required this.color,
    required this.animate,
  });

  final String text;
  final Color color;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      textScaler: TextScaler.noScaling,
      style: context.textStyles.statLarge.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: color,
        shadows: [Shadow(color: color.withValues(alpha: 0.35), blurRadius: 12)],
      ),
    );
    if (!animate) return label;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, p, child) => Opacity(
        opacity: p,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - p)),
          child: child,
        ),
      ),
      child: label,
    );
  }
}

class _HpBar extends StatelessWidget {
  const _HpBar({required this.hp, required this.maxHp});

  final int hp;
  final int maxHp;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Semantics(
      label: l10n.bossHpSemantics(hp, maxHp),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: HudLabel(l10n.bossHpLabel, color: t.text2)),
              Text(
                l10n.bossHpValue(hp, maxHp),
                style: context.textStyles.stat.copyWith(
                  fontSize: 12,
                  color: t.text2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          XpBar(
            fraction: maxHp == 0 ? 0 : hp / maxHp,
            height: 8,
            color: t.danger,
            segments: 10,
          ),
        ],
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.state, required this.motes});

  final BossState state;
  final int motes;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final defeatedOn = state.defeatedOn;
    final accent = defeatedOn != null ? t.positive : t.reward;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              defeatedOn != null
                  ? Icons.verified_outlined
                  : Icons.emoji_events_outlined,
              size: 22,
              color: accent,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    defeatedOn != null
                        ? l10n.bossDefeatedTitle(defeatedOn.toDateTime())
                        : l10n.bossRewardTitle,
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    defeatedOn != null
                        ? l10n.bossDefeatedBody(motes)
                        : l10n.bossRewardBody(motes),
                    style: text.bodySmall!.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HitList extends StatelessWidget {
  const _HitList({required this.hits, required this.habitName});

  /// Newest first.
  final List<BossHit> hits;
  final String? Function(String habitUid) habitName;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.line),
      ),
      child: hits.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(14),
              child: Text(l10n.bossNoHits, style: text.bodySmall),
            )
          : Column(
              children: [
                for (var i = 0; i < hits.length; i++) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                  _HitRow(
                    label: bossHitLabel(l10n, hits[i], habitName: habitName),
                    damage: hits[i].damage,
                  ),
                ],
              ],
            ),
    );
  }
}

class _HitRow extends StatelessWidget {
  const _HitRow({required this.label, required this.damage});

  final String label;
  final int damage;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Semantics(
      label: l10n.bossHitSemantics(label, damage),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(fontSize: 14),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.bossDamage(damage),
                style: context.textStyles.stat.copyWith(
                  fontSize: 13,
                  color: t.reward,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LastWeek extends StatelessWidget {
  const _LastWeek({required this.state});

  final BossState state;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final name = bossName(l10n, state.boss.id);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            BossSprite(
              id: state.boss.id,
              size: 32,
              opacity: state.defeated ? 0.45 : 1,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                state.defeated
                    ? l10n.bossLastWeekBeaten(name)
                    : l10n.bossLastWeekEscaped(name, state.hp),
                style: Theme.of(context).textTheme.bodySmall!
                    .copyWith(color: t.text2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
