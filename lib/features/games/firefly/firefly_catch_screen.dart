import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart'
    show MoteBalance, PipExpression;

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
import 'firefly_fallback.dart';
import 'firefly_game.dart';
import 'firefly_painter.dart';
import 'firefly_scene.dart';
import 'firefly_sim.dart';

/// Firefly Catch: night in the meadow under the grove's tree. Fireflies
/// drift down from the canopy and Pip catches them in a glass jar. A run
/// lasts 60 seconds, is played with one thumb and cannot be lost.
///
/// One ticker advances the game whether the engine scene or the Flutter
/// fallback draws it. A finished run is recorded as a play (it pays motes
/// while a rewarded play is unlocked, never XP), and the best score stays
/// on this device.
class FireflyCatchScreen extends StatefulWidget {
  const FireflyCatchScreen({super.key, this.seed});

  /// Fixed seed for the first run (tests); random by default.
  final int? seed;

  @override
  State<FireflyCatchScreen> createState() => _FireflyCatchScreenState();
}

class _FireflyCatchScreenState extends State<FireflyCatchScreen>
    with SingleTickerProviderStateMixin {
  late final RewardsController _rewards = JustDi.get<RewardsController>();
  late final FireflyGame _game = FireflyGame(
    seed: widget.seed,
    sfx: JustDi.getOrNull<SfxService>(),
    haptics: JustDi.getOrNull<HapticsService>(),
  );
  late final FireflyScene _scene = FireflyScene(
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
  final Set<LogicalKeyboardKey> _heldKeys = {};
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
    _game.slowFalls = MediaQuery.disableAnimationsOf(context);
    _scene.topInset = MediaQuery.paddingOf(context).top;
  }

  /// A catch's points as the scene writes them ("+1").
  String _points(int points) => _l10n?.fireflyPoints(points) ?? '+$points';

  Future<void> _loadBest() async {
    final best = await JustDi.getOrNull<KvService>()?.readInt(
      StorageKeys.fireflyBest,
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
      _game.sim.phase == FireflyPhase.ready ||
      _game.sim.phase == FireflyPhase.running;

  void _setPaused(bool paused) {
    _game.paused = paused;
    _scene.paused = paused;
    if (paused) {
      _heldKeys.clear();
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
    _heldKeys.clear();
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
    final previousBest = _best ?? 0;
    final newBest = score > previousBest;
    if (newBest) {
      _best = score;
      final kv = JustDi.getOrNull<KvService>();
      if (kv != null) unawaited(kv.writeInt(StorageKeys.fireflyBest, score));
    }
    final result = _rewards.recordPlay(
      game: GameSession.firefly,
      score: score,
      durationSeconds: sim.durationSeconds,
    )..ignore();
    final view = View.maybeOf(context);
    if (view != null) {
      unawaited(
        SemanticsService.sendAnnouncement(
          view,
          l10n.fireflyResultAnnounce(score),
          Directionality.of(context),
        ),
      );
    }
    // The fireflies have flown home; a breath before the sheet slides up.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    _sheetOpen = true;
    final again = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ResultsSheet(
        score: score,
        fireflies: sim.firefliesCaught,
        golden: sim.goldenCaught,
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
    if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter) {
      if (event is KeyDownEvent) _game.start();
      return KeyEventResult.handled;
    }
    if (key != LogicalKeyboardKey.arrowLeft &&
        key != LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _heldKeys.add(key);
    } else if (event is KeyUpEvent) {
      _heldKeys.remove(key);
    }
    final right = _heldKeys.contains(LogicalKeyboardKey.arrowRight) ? 1 : 0;
    final left = _heldKeys.contains(LogicalKeyboardKey.arrowLeft) ? 1 : 0;
    _game.keyDirection(right - left);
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
        backgroundColor: FireflyPalette.sky,
        body: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: Semantics(
            container: true,
            label: l10n.fireflyGameLabel,
            onTap: _game.start,
            child: GameSurface(
              scene: _scene,
              fallback: FireflyFallback(game: _game, pointsLabel: _points),
              overlay: ListenableBuilder(
                listenable: _game,
                builder: (context, _) => _Hud(
                  game: _game,
                  rewards: _rewards,
                  onPause: () => unawaited(_pause()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pause, motes, the timer and the jar on top, the glow meter under them,
/// and the hint at the bottom until the first catch.
class _Hud extends StatelessWidget {
  const _Hud({
    required this.game,
    required this.rewards,
    required this.onPause,
  });

  final FireflyGame game;
  final RewardsController rewards;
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
        sim.phase == FireflyPhase.ready || sim.phase == FireflyPhase.running;
    final showHint = playing && !game.caughtAny;
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    GameCircleButton(
                      icon: Icons.pause_rounded,
                      tooltip: l10n.grovePause,
                      background: FireflyPalette.pill,
                      foreground: t.text,
                      onPressed: playing ? onPause : null,
                    ),
                    const SizedBox(width: 10),
                    IgnorePointer(
                      child: Semantics(
                        container: true,
                        child: SignalBuilder<MoteBalance>(
                          signal: rewards.balance,
                          builder: (context, balance, _) => MotesChip(
                            count: balance.balance,
                            showUnit: false,
                            background: FireflyPalette.pill,
                          ),
                        ),
                      ),
                    ),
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
                            style: context.textStyles.stat.copyWith(
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IgnorePointer(child: _JarPill(count: sim.score)),
                  ],
                ),
                const SizedBox(height: 10),
                IgnorePointer(
                  child: _GlowPill(
                    streak: sim.streak,
                    glowLeft: sim.glowLeft,
                    total: sim.config.glowStreak,
                    doubles: sim.config.glowCatches,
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
                        color: FireflyPalette.pill,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: t.line),
                      ),
                      child: Text(
                        l10n.fireflyHint,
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

/// The jar counter: a small pixel jar and the run's points.
class _JarPill extends StatelessWidget {
  const _JarPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.l10n.fireflyJarLabel(count),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 12, 4),
        decoration: BoxDecoration(
          color: FireflyPalette.pill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: FireflyPalette.glow.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CustomPaint(size: Size(12, 14), painter: _JarIconPainter()),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: context.textStyles.stat.copyWith(
                fontSize: 15,
                color: FireflyPalette.glow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JarIconPainter extends CustomPainter {
  const _JarIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = size.width / 6;
    final paint = Paint()..isAntiAlias = false;
    void rect(double x, double y, double w, double h, Color color) {
      paint.color = color;
      canvas.drawRect(Rect.fromLTWH(x * p, y * p, w * p, h * p), paint);
    }

    rect(1, 0, 4, 1, FireflyPalette.jarLid);
    rect(0, 1, 6, 6, FireflyPalette.glass.withValues(alpha: 0.35));
    rect(1, 3, 4, 3, FireflyPalette.glow);
  }

  @override
  bool shouldRepaint(_JarIconPainter oldDelegate) => false;
}

/// The streak meter: GLOW, five bars and "×2 at 5" (or "×2" while the jar
/// glows, the bars then showing the double catches left).
class _GlowPill extends StatelessWidget {
  const _GlowPill({
    required this.streak,
    required this.glowLeft,
    required this.total,
    required this.doubles,
  });

  final int streak;
  final int glowLeft;
  final int total;
  final int doubles;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final glowing = glowLeft > 0;
    final bars = glowing ? doubles : total;
    final filled = glowing ? glowLeft : streak;
    return Semantics(
      container: true,
      label: glowing
          ? l10n.fireflyGlowActive(glowLeft)
          : l10n.fireflyGlowStreak(streak, total),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: FireflyPalette.pillSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: FireflyPalette.glow.withValues(alpha: glowing ? 0.6 : 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: HudLabel(l10n.fireflyGlow, color: t.text2)),
            const SizedBox(width: 8),
            for (var i = 0; i < bars; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              Container(
                width: 10,
                height: 6,
                decoration: BoxDecoration(
                  color: i < filled
                      ? FireflyPalette.glow
                      : FireflyPalette.barEmpty,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                glowing ? l10n.fireflyDouble : l10n.fireflyGlowAt(total),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.stat.copyWith(
                  fontSize: 12,
                  color: glowing ? FireflyPalette.glow : t.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsSheet extends StatelessWidget {
  const _ResultsSheet({
    required this.score,
    required this.fireflies,
    required this.golden,
    required this.best,
    required this.newBest,
    required this.result,
    required this.rewards,
  });

  final int score;
  final int fireflies;
  final int golden;
  final int best;
  final bool newBest;
  final Future<PlayResult> result;
  final RewardsController rewards;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.hopTimeUp, style: text.titleLarge)),
                const PipAvatar.me(
                  expression: PipExpression.cheer,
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
                  child: _Stat(label: l10n.fireflyFireflies, value: fireflies),
                ),
                Expanded(
                  child: _Stat(label: l10n.fireflyGolden, value: golden),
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
