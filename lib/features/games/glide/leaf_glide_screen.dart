import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart' show PipExpression;

import '../../../app/router/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/game/game_surface.dart';
import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../pip/ui/pip_avatar.dart';
import '../../rewards/data/game_session.dart';
import '../../rewards/state/rewards_controller.dart';
import '../widgets/game_widgets.dart';
import '../widgets/my_pip.dart';
import 'glide_fallback.dart';
import 'glide_game.dart';
import 'glide_painter.dart';
import 'glide_scene.dart';
import 'glide_sim.dart';

/// Leaf Glide: Pip rides a falling leaf through a dusk sky. Each tap is a
/// soft gust that lifts the leaf through the gaps between the branches. A
/// run lasts 60 seconds or three hearts.
///
/// One ticker advances the game whether the engine scene or the Flutter
/// fallback draws it. A finished run is recorded as a play (it pays motes
/// while a rewarded play is unlocked, never XP), and the best score stays
/// on this device.
class LeafGlideScreen extends StatefulWidget {
  const LeafGlideScreen({super.key, this.seed});

  /// Fixed seed for the first run (tests); random by default.
  final int? seed;

  @override
  State<LeafGlideScreen> createState() => _LeafGlideScreenState();
}

class _LeafGlideScreenState extends State<LeafGlideScreen>
    with SingleTickerProviderStateMixin {
  late final RewardsController _rewards = JustDi.get<RewardsController>();
  late final LeafGlideGame _game = LeafGlideGame(
    seed: widget.seed,
    sfx: JustDi.getOrNull<SfxService>(),
    haptics: JustDi.getOrNull<HapticsService>(),
  );
  late final LeafGlideScene _scene = LeafGlideScene(
    game: _game,
    pip: myPipKey(night: true),
    pointsLabel: _points,
    devicePixelRatio:
        WidgetsBinding
            .instance
            .platformDispatcher
            .implicitView
            ?.devicePixelRatio ??
        1,
  );
  late final Ticker _ticker = createTicker(_tick);
  late final AppLifecycleListener _lifecycle;
  AppLocalizations? _l10n;
  Duration _last = Duration.zero;
  int? _best;
  bool _finishing = false;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: _autoPause,
      onHide: _autoPause,
    );
    unawaited(_loadBest());
    _startTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = context.l10n;
    _game.slowScroll = MediaQuery.disableAnimationsOf(context);
    final padding = MediaQuery.paddingOf(context);
    _scene.setInsets(top: padding.top, bottom: padding.bottom);
  }

  /// Points as the scene writes them ("+1").
  String _points(int points) => _l10n?.fireflyPoints(points) ?? '+$points';

  Future<void> _loadBest() async {
    final best = await JustDi.getOrNull<KvService>()?.readInt(
      StorageKeys.glideBest,
    );
    if (mounted) setState(() => _best = best ?? 0);
  }

  void _startTicker() {
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt =
        (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = elapsed;
    _game.advance(dt);
    if (_game.sim.isOver && !_finishing) unawaited(_finish());
  }

  bool get _playing =>
      _game.sim.phase == GlidePhase.ready ||
      _game.sim.phase == GlidePhase.running;

  void _setPaused(bool paused) {
    _game.paused = paused;
    _scene.paused = paused;
    if (paused) {
      _ticker.stop();
    } else {
      _startTicker();
    }
  }

  void _autoPause() {
    if (_game.sim.running && !_game.paused && !_sheetOpen) {
      unawaited(_pause());
    }
  }

  Future<void> _pause() async {
    if (!_playing || _sheetOpen) return;
    _setPaused(true);
    _sheetOpen = true;
    final choice = await showGamePauseSheet(context);
    _sheetOpen = false;
    if (!mounted) return;
    switch (choice) {
      case GamePauseChoice.restart:
        _restart();
      case GamePauseChoice.quit:
        _backToGrove();
      case GamePauseChoice.resume:
      case null:
        _setPaused(false);
    }
  }

  void _restart() {
    _finishing = false;
    _game.restart();
    _setPaused(false);
  }

  void _backToGrove() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.grove);
    }
  }

  Future<void> _finish() async {
    _finishing = true;
    _ticker.stop();
    final l10n = context.l10n;
    final sim = _game.sim;
    final score = sim.score;
    final endReason = sim.endReason ?? GlideEndReason.time;
    final previousBest = _best ?? 0;
    final newBest = score > previousBest;
    if (newBest) {
      _best = score;
      final kv = JustDi.getOrNull<KvService>();
      if (kv != null) unawaited(kv.writeInt(StorageKeys.glideBest, score));
    }
    final result = _rewards.recordPlay(
      game: GameSession.glide,
      score: score,
      durationSeconds: sim.durationSeconds,
    )..ignore();
    final view = View.maybeOf(context);
    if (view != null) {
      unawaited(
        SemanticsService.sendAnnouncement(
          view,
          endReason == GlideEndReason.hearts
              ? l10n.glideOutOfHeartsAnnounce(score)
              : l10n.fireflyResultAnnounce(score),
          Directionality.of(context),
        ),
      );
    }
    // Let the last frame (the bump, or the leaf on its pile) show before
    // the sheet slides up.
    await Future<void>.delayed(
      Duration(milliseconds: endReason == GlideEndReason.hearts ? 450 : 250),
    );
    if (!mounted) return;
    _sheetOpen = true;
    final again = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ResultsSheet(
        endReason: endReason,
        score: score,
        gaps: sim.gapsPassed,
        dew: sim.dewCollected,
        best: _best ?? score,
        newBest: newBest && previousBest > 0,
        result: result,
        rewards: _rewards,
      ),
    );
    _sheetOpen = false;
    if (!mounted) return;
    if (again ?? false) {
      _restart();
    } else {
      _backToGrove();
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (event is KeyDownEvent) unawaited(_pause());
      return KeyEventResult.handled;
    }
    if (key != LogicalKeyboardKey.space && key != LogicalKeyboardKey.arrowUp) {
      return KeyEventResult.ignored;
    }
    // One gust per press; holding the key does not repeat it.
    if (event is KeyDownEvent) _game.tap();
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _lifecycle.dispose();
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Theme(
      data: AppTheme.night(),
      child: Scaffold(
        backgroundColor: GlidePalette.sky,
        body: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: Semantics(
            container: true,
            label: l10n.glideGameLabel,
            onTap: _game.tap,
            child: GameSurface(
              scene: _scene,
              fallback: LeafGlideFallback(game: _game, pointsLabel: _points),
              overlay: ListenableBuilder(
                listenable: _game,
                builder: (context, _) =>
                    _Hud(game: _game, onPause: () => unawaited(_pause())),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pause, the score, the timer and hearts on top; the hint at the bottom
/// until the first gap.
class _Hud extends StatelessWidget {
  const _Hud({required this.game, required this.onPause});

  final LeafGlideGame game;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final sim = game.sim;
    final seconds = game.secondsLeft;
    final timer =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    final playing =
        sim.phase == GlidePhase.ready || sim.phase == GlidePhase.running;
    final showHint = playing && !game.passedAny;
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                GameCircleButton(
                  icon: Icons.pause_rounded,
                  tooltip: l10n.grovePause,
                  background: GlidePalette.pill,
                  foreground: t.text,
                  onPressed: playing ? onPause : null,
                ),
                const SizedBox(width: 10),
                IgnorePointer(child: _ScorePill(score: sim.score)),
                const SizedBox(width: 10),
                Expanded(
                  child: IgnorePointer(
                    child: Semantics(
                      container: true,
                      label: l10n.hopTimeLeft(seconds),
                      excludeSemantics: true,
                      child: Text(
                        timer,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: context.textStyles.stat.copyWith(fontSize: 20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IgnorePointer(
                  child: Semantics(
                    container: true,
                    label: l10n.hopHearts(sim.hearts, sim.config.hearts),
                    excludeSemantics: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < sim.config.hearts; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          PixelHeart(full: i < sim.hearts),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showHint)
            Positioned(
              left: 16,
              right: 16,
              bottom: 44,
              child: IgnorePointer(
                child: Semantics(
                  container: true,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: GlidePalette.pill,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: t.line),
                      ),
                      child: Text(
                        l10n.glideHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: t.text2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The score counter: a small pixel leaf and the run's points.
class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.l10n.glideScoreLabel(score),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 12, 4),
        decoration: BoxDecoration(
          color: GlidePalette.pill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: GlidePalette.leaf.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CustomPaint(size: Size(14, 10), painter: _LeafIconPainter()),
            const SizedBox(width: 6),
            Text(
              '$score',
              style: context.textStyles.stat.copyWith(
                fontSize: 15,
                color: GlidePalette.score,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The HUD's leaf: 7×5 pixels.
class _LeafIconPainter extends CustomPainter {
  const _LeafIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = size.width / 7;
    final paint = Paint()..isAntiAlias = false;
    void rect(double x, double y, double w, double h, Color color) {
      paint.color = color;
      canvas.drawRect(Rect.fromLTWH(x * p, y * p, w * p, h * p), paint);
    }

    rect(1, 1, 5, 3, GlidePalette.leaf);
    rect(2, 0, 3, 1, GlidePalette.leaf);
    rect(0, 2, 7, 1, GlidePalette.leafShade);
  }

  @override
  bool shouldRepaint(_LeafIconPainter oldDelegate) => false;
}

class _ResultsSheet extends StatelessWidget {
  const _ResultsSheet({
    required this.endReason,
    required this.score,
    required this.gaps,
    required this.dew,
    required this.best,
    required this.newBest,
    required this.result,
    required this.rewards,
  });

  final GlideEndReason endReason;
  final int score;
  final int gaps;
  final int dew;
  final int best;
  final bool newBest;
  final Future<PlayResult> result;
  final RewardsController rewards;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final outOfHearts = endReason == GlideEndReason.hearts;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    outOfHearts ? l10n.hopOutOfHearts : l10n.hopTimeUp,
                    style: text.titleLarge,
                  ),
                ),
                PipAvatar.me(
                  expression: outOfHearts
                      ? PipExpression.sleepy
                      : PipExpression.cheer,
                  size: 48,
                  excludeFromSemantics: true,
                ),
              ],
            ),
            const SizedBox(height: 12),
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HudLabel(l10n.hopScore),
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Text('$score', style: context.textStyles.statLarge),
                      if (newBest)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: t.manaTint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            l10n.hopNewBest,
                            style: text.labelMedium?.copyWith(color: t.mana),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _Stat(label: l10n.glideGaps, value: gaps),
                ),
                Expanded(
                  child: _Stat(label: l10n.glideDew, value: dew),
                ),
                Expanded(
                  child: _Stat(label: l10n.hopBest, value: best),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PlayRewardText(result: result, policy: rewards.policy),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.hopPlayAgain),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.groveBackToGrove),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HudLabel(label),
          const SizedBox(height: 4),
          Text('$value', style: context.textStyles.stat),
        ],
      ),
    );
  }
}
