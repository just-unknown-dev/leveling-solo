import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/game/game_host.dart';
import '../../../core/game/game_surface.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../scene/celebration_scene.dart';
import '../state/celebration_moment.dart';
import 'celebrate_labels.dart';
import 'celebration_pip.dart';

/// The everyday level-up moment: a bottom sheet with Pip before and after,
/// the growth mark Pip found, how far the next form is, XP toward the next
/// level and a "Nice" button (design: LevelUpMinor).
///
/// With [useEngine] the new Pip pops in inside a small transparent engine
/// surface with a sparkle burst; otherwise (reduced motion, no engine) a
/// Flutter pop plays, or nothing moves when animations are disabled.
class LevelUpSheet extends StatefulWidget {
  const LevelUpSheet({
    super.key,
    required this.moment,
    required this.progress,
    this.style = const CelebrationPipStyle(),
    this.useEngine = false,
    this.host,
  });

  final LevelUpMoment moment;

  /// XP toward the next level, shown under the text.
  final LevelProgress progress;
  final CelebrationPipStyle style;
  final bool useEngine;

  /// Defaults to the registered [GameHost].
  final GameHost? host;

  /// Size of the new Pip, and of the area around it.
  static const double pipSize = 96;
  static const double stageSize = 128;

  @override
  State<LevelUpSheet> createState() => _LevelUpSheetState();
}

class _LevelUpSheetState extends State<LevelUpSheet>
    with SingleTickerProviderStateMixin {
  /// The Flutter pop when there is no engine (null with reduced motion).
  AnimationController? _pop;
  CelebrationScene? _scene;

  static const double _sparkleRoom = 56;

  /// The Flutter storyboard: crouch, pop to 1.12 at 0.5 s, settle by 1.0 s.
  static final Animatable<double> _popScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 0.94,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 5,
    ),
    TweenSequenceItem(tween: ConstantTween<double>(1.12), weight: 0.01),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.12,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 5,
    ),
    TweenSequenceItem(tween: ConstantTween<double>(1), weight: 4),
  ]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.useEngine) {
      _scene ??= CelebrationScene.levelUp(
        fromLevel: widget.moment.fromLevel,
        toLevel: widget.moment.toLevel,
        pipSize: LevelUpSheet.pipSize,
        pipKey: widget.style.keys(night: context.tokens.isNight),
        colors: CelebrationColors.of(
          context.tokens,
          from: widget.moment.fromRank,
          to: widget.moment.toRank,
        ),
      );
    } else if (_pop == null && !MediaQuery.disableAnimationsOf(context)) {
      _pop = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..forward();
    }
  }

  @override
  void dispose() {
    _pop?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final theme = Theme.of(context).textTheme;
    final styles = context.textStyles;
    final moment = widget.moment;
    final progress = widget.progress;
    final change = moment.pipChange;
    final name = pipName();
    final growth = growthLine(moment.lookAfter, name: name);
    final newMark = change.newMarks.length == 1 ? change.newMarks.single : null;
    final small = styles.stat.copyWith(fontSize: 12, color: t.muted);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.celebrateLevelUp,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.celebrateLevelUp.toUpperCase(),
                semanticsLabel: l10n.celebrateLevelUp,
                style: styles.hud.copyWith(
                  color: t.mana,
                  fontSize: 12,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  HudLabel(l10n.celebrateLevel),
                  const SizedBox(width: 8),
                  Text(
                    '${moment.toLevel}',
                    style: styles.statLarge.copyWith(fontSize: 44),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Semantics(
                label: l10n.celebratePipGrewLabel(
                  name,
                  moment.fromLevel,
                  moment.toLevel,
                ),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: 0.55,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            widget.style.avatar(moment.fromLevel, size: 64),
                            const SizedBox(height: 6),
                            Text(
                              l10n.celebrateLevelShort(moment.fromLevel),
                              style: small.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: t.mana,
                        size: 28,
                      ),
                      const SizedBox(width: 18),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _stage(t),
                          if (newMark != null)
                            Text(
                              l10n.celebrateMarkGained(newMark.label),
                              style: small.copyWith(color: t.reward),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                foundLine(change, name: name),
                textAlign: TextAlign.center,
                style: theme.titleLarge?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: t.text,
                ),
              ),
              if (growth.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  growth,
                  textAlign: TextAlign.center,
                  style: theme.bodyMedium?.copyWith(
                    fontSize: 14,
                    height: 1.5,
                    color: t.text2,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              XpBar(
                fraction: progress.fraction,
                segments: 10,
                semanticsLabel: l10n.celebrateToLevel(progress.level + 1),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.celebrateXpProgress(
                        progress.xpIntoLevel,
                        progress.xpForNextLevel,
                      ),
                      style: small,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      l10n.celebrateToLevel(progress.level + 1),
                      textAlign: TextAlign.end,
                      style: small,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(l10n.celebrateNice),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The new Pip on a soft mana glow.
  Widget _stage(AppTokens t) {
    final moment = widget.moment;
    final still = widget.style.avatar(
      moment.toLevel,
      expression: PipExpression.happy,
      size: LevelUpSheet.pipSize,
    );
    final scene = _scene;
    final pop = _pop;
    return SizedBox.square(
      dimension: LevelUpSheet.stageSize,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  t.mana.withValues(alpha: 0.16),
                  t.mana.withValues(alpha: 0),
                ],
                stops: const [0, 0.7],
              ),
            ),
          ),
          if (scene != null)
            // Larger than the stage so sparkles can fly past its edge.
            Positioned(
              left: -_sparkleRoom,
              right: -_sparkleRoom,
              top: -_sparkleRoom,
              bottom: -_sparkleRoom,
              child: GameSurface(
                scene: scene,
                host: widget.host,
                interactive: false,
                fallback: Center(child: still),
              ),
            )
          else if (pop != null)
            Center(
              child: ScaleTransition(scale: pop.drive(_popScale), child: still),
            )
          else
            Center(child: still),
        ],
      ),
    );
  }
}
