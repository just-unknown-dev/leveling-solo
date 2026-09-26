import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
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
import 'hop_painter.dart';
import 'pip_hop_fallback.dart';
import 'pip_hop_game.dart';
import 'pip_hop_scene.dart';
import 'pip_hop_sim.dart';

/// Pip Hop: a 60-second hop across lily pads for motes.
///
/// One ticker advances the game whether the engine scene or the Flutter
/// fallback draws it. A finished run is recorded as a play (it pays motes
/// while a rewarded play is unlocked), and the best score stays on this
/// device.
class PipHopScreen extends StatefulWidget {
  const PipHopScreen({super.key, this.seed});

  /// Fixed seed for the first run (tests); random by default.
  final int? seed;

  @override
  State<PipHopScreen> createState() => _PipHopScreenState();
}

class _PipHopScreenState extends State<PipHopScreen>
    with SingleTickerProviderStateMixin {
  late final RewardsController _rewards = JustDi.get<RewardsController>();
  late final PipHopGame _game = PipHopGame(
    seed: widget.seed,
    sfx: JustDi.getOrNull<SfxService>(),
    haptics: JustDi.getOrNull<HapticsService>(),
  );
  late final PipHopScene _scene = PipHopScene(
    game: _game,
    pip: myPipKey(night: true),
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

  Future<void> _loadBest() async {
    final best = await JustDi.getOrNull<KvService>()?.readInt(
      StorageKeys.hopBest,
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

  bool get _running => _game.sim.started && !_game.sim.isOver && !_game.paused;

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
    if (_running && !_sheetOpen) unawaited(_pause());
  }

  Future<void> _pause() async {
    if (_game.sim.isOver || _sheetOpen) return;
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
    final sim = _game.sim;
    final score = sim.score;
    final previousBest = _best ?? 0;
    final newBest = score > previousBest;
    if (newBest) {
      _best = score;
      final kv = JustDi.getOrNull<KvService>();
      if (kv != null) unawaited(kv.writeInt(StorageKeys.hopBest, score));
    }
    final result = _rewards.recordPlay(
      game: GameSession.hop,
      score: score,
      durationSeconds: sim.durationSeconds,
    )..ignore();
    // Let the last frame (the splash) show before the sheet slides up.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    _sheetOpen = true;
    final again = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HopResultsSheet(
        endReason: sim.endReason ?? HopEndReason.time,
        score: score,
        motes: sim.motesCollected,
        pads: sim.padsLanded,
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
    if (key != LogicalKeyboardKey.space &&
        key != LogicalKeyboardKey.arrowUp &&
        key != LogicalKeyboardKey.enter) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      _game.press();
    } else if (event is KeyUpEvent) {
      _game.release();
    }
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
        backgroundColor: HopPalette.sky,
        body: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: Semantics(
            label: l10n.hopGameLabel,
            onTap: () {
              _game.press();
              _game.release();
            },
            child: GameSurface(
              scene: _scene,
              fallback: PipHopFallback(game: _game),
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

/// Pause, motes, the timer and hearts on top; the hint at the bottom.
class _Hud extends StatelessWidget {
  const _Hud({required this.game, required this.onPause});

  final PipHopGame game;
  final VoidCallback onPause;

  static const Color _pill = Color(0xCC0E1216);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final sim = game.sim;
    final seconds = game.secondsLeft;
    final timer =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    final showHint = !sim.isOver && (!sim.started || game.hops < 3);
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
                  background: _pill,
                  foreground: t.text,
                  onPressed: sim.isOver ? null : onPause,
                ),
                const SizedBox(width: 10),
                IgnorePointer(
                  child: MotesChip(
                    count: sim.motesCollected,
                    showUnit: false,
                    background: _pill,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: IgnorePointer(
                    child: Semantics(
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
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _pill,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: t.line),
                    ),
                    child: Text(
                      l10n.hopHint,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: t.text2),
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

class _HopResultsSheet extends StatelessWidget {
  const _HopResultsSheet({
    required this.endReason,
    required this.score,
    required this.motes,
    required this.pads,
    required this.best,
    required this.newBest,
    required this.result,
    required this.rewards,
  });

  final HopEndReason endReason;
  final int score;
  final int motes;
  final int pads;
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
                Expanded(
                  child: Text(
                    endReason == HopEndReason.hearts
                        ? l10n.hopOutOfHearts
                        : l10n.hopTimeUp,
                    style: text.titleLarge,
                  ),
                ),
                _SheetPip(
                  expression: endReason == HopEndReason.hearts
                      ? PipExpression.sleepy
                      : PipExpression.cheer,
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
                  child: _Stat(label: l10n.hopMotes, value: motes),
                ),
                Expanded(
                  child: _Stat(label: l10n.hopPads, value: pads),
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

class _SheetPip extends StatelessWidget {
  const _SheetPip({required this.expression});

  final PipExpression expression;

  @override
  Widget build(BuildContext context) => PipAvatar.me(
    expression: expression,
    size: 48,
    excludeFromSemantics: true,
  );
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
