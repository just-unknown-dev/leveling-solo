import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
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
import 'lantern_fallback.dart';
import 'lantern_game.dart';
import 'lantern_painter.dart';
import 'lantern_scene.dart';
import 'lantern_sim.dart';

/// Lantern Echo: a calm memory game under the grove's night sky. Four
/// lanterns hang from two branches; they light up in a sequence, then the
/// player taps them back in the same order. Each round adds one lantern. A
/// mistake costs one of three hearts and plays the same sequence again.
///
/// One ticker advances the game whether the engine scene or the Flutter
/// fallback draws it; the lanterns are real buttons over either. A finished
/// run is recorded as a play (it pays motes while a rewarded play is
/// unlocked, never XP), and the best score (rounds) stays on this device.
class LanternEchoScreen extends StatefulWidget {
  const LanternEchoScreen({super.key, this.seed});

  /// Fixed seed for the first run (tests); random by default.
  final int? seed;

  @override
  State<LanternEchoScreen> createState() => _LanternEchoScreenState();
}

class _LanternEchoScreenState extends State<LanternEchoScreen>
    with SingleTickerProviderStateMixin {
  late final RewardsController _rewards = JustDi.get<RewardsController>();

  /// What TalkBack reads next (Android): a live region, because Android
  /// no longer supports direct announcements.
  final ValueNotifier<String> _spoken = ValueNotifier<String>('');
  bool _spokenFlip = false;
  late final LanternEchoGame _game = LanternEchoGame(
    seed: widget.seed,
    sfx: JustDi.getOrNull<SfxService>(),
    haptics: JustDi.getOrNull<HapticsService>(),
  );
  late final LanternEchoScene _scene = LanternEchoScene(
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
    _game.eventListeners.add(_announceEvent);
    unawaited(_loadBest());
    _startTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l10n = context.l10n;
    _game.slowPlayback = MediaQuery.disableAnimationsOf(context);
    final padding = MediaQuery.paddingOf(context);
    _scene.setInsets(top: padding.top, bottom: padding.bottom);
  }

  /// Points as the scene writes them ("+1").
  String _points(int points) => _l10n?.fireflyPoints(points) ?? '+$points';

  Future<void> _loadBest() async {
    final best = await JustDi.getOrNull<KvService>()?.readInt(
      StorageKeys.lanternBest,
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

  /// Screen readers hear each lantern as it lights, when it is their turn,
  /// and a mistake, so the game can be played by ear.
  void _announceEvent(LanternEvent event) {
    final l10n = _l10n;
    if (l10n == null || !mounted) return;
    final lantern = event.lantern;
    final message = switch (event.type) {
      LanternEventType.show when lantern != null => lanternName(l10n, lantern),
      LanternEventType.yourTurn => l10n.lanternYourTurn,
      LanternEventType.mistake when _game.sim.hearts > 0 =>
        l10n.lanternMistakeAnnounce,
      _ => null,
    };
    if (message != null) _announce(message);
  }

  void _announce(String message) {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // A live region is read when its text changes; the invisible
      // alternating character makes the same lantern twice in a row a
      // change too.
      _spokenFlip = !_spokenFlip;
      _spoken.value = _spokenFlip ? message : '$message​';
      return;
    }
    final view = View.maybeOf(context);
    if (view == null) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        view,
        message,
        Directionality.of(context),
      ),
    );
  }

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
    if (_game.playing && !_game.paused && !_sheetOpen) unawaited(_pause());
  }

  Future<void> _pause() async {
    if (!_game.playing || _sheetOpen) return;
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
    final perfect = sim.endReason == LanternEndReason.perfect;
    final previousBest = _best ?? 0;
    final newBest = score > previousBest;
    if (newBest) {
      _best = score;
      final kv = JustDi.getOrNull<KvService>();
      if (kv != null) unawaited(kv.writeInt(StorageKeys.lanternBest, score));
    }
    final result = _rewards.recordPlay(
      game: GameSession.lantern,
      score: score,
      durationSeconds: sim.durationSeconds,
    )..ignore();
    _announce(
      perfect
          ? l10n.lanternPerfectAnnounce(score)
          : l10n.lanternOutOfHeartsAnnounce(score),
    );
    // The lanterns have glowed together; a breath before the sheet.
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
        perfect: perfect,
        score: score,
        lanterns: sim.echoed,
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

  /// Keys 1–4 and the Left, Up, Right and Down arrows pick the lanterns in
  /// order.
  static Lantern? _lanternFor(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.digit1 ||
        key == LogicalKeyboardKey.numpad1 ||
        key == LogicalKeyboardKey.arrowLeft) {
      return Lantern.leaf;
    }
    if (key == LogicalKeyboardKey.digit2 ||
        key == LogicalKeyboardKey.numpad2 ||
        key == LogicalKeyboardKey.arrowUp) {
      return Lantern.moon;
    }
    if (key == LogicalKeyboardKey.digit3 ||
        key == LogicalKeyboardKey.numpad3 ||
        key == LogicalKeyboardKey.arrowRight) {
      return Lantern.star;
    }
    if (key == LogicalKeyboardKey.digit4 ||
        key == LogicalKeyboardKey.numpad4 ||
        key == LogicalKeyboardKey.arrowDown) {
      return Lantern.drop;
    }
    return null;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (event is KeyDownEvent) unawaited(_pause());
      return KeyEventResult.handled;
    }
    final lantern = _lanternFor(key);
    if (lantern == null) return KeyEventResult.ignored;
    // One tap per press; holding the key does not repeat it.
    if (event is KeyDownEvent) _game.tap(lantern);
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _spoken.dispose();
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
        backgroundColor: LanternPalette.sky,
        body: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: Semantics(
            container: true,
            label: l10n.lanternGameLabel,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GameSurface(
                  scene: _scene,
                  fallback: LanternEchoFallback(
                    game: _game,
                    pointsLabel: _points,
                  ),
                  overlay: ListenableBuilder(
                    listenable: _game,
                    builder: (context, _) => _Overlay(
                      game: _game,
                      onPause: () => unawaited(_pause()),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: ValueListenableBuilder<String>(
                    valueListenable: _spoken,
                    builder: (context, text, _) => Semantics(
                      liveRegion: true,
                      label: text,
                      child: const SizedBox.square(dimension: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The lantern's name ("Moon").
String lanternName(AppLocalizations l10n, Lantern lantern) => switch (lantern) {
  Lantern.leaf => l10n.lanternLeaf,
  Lantern.moon => l10n.lanternMoon,
  Lantern.star => l10n.lanternStar,
  Lantern.drop => l10n.lanternDrop,
};

/// Everything over the scene: the lanterns' buttons, the hint and the
/// HUD, placed with the same [LanternView] as the painted scene.
class _Overlay extends StatelessWidget {
  const _Overlay({required this.game, required this.onPause});

  final LanternEchoGame game;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final padding = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final view = LanternView(
          constraints.biggest,
          devicePixelRatio: dpr,
          topInset: padding.top,
          bottomInset: padding.bottom,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            _LanternButtons(game: game, view: view),
            if (game.playing && !game.completedAny)
              CustomSingleChildLayout(
                delegate: _HintLayout(
                  grassY: view.grassY,
                  bottomInset: padding.bottom,
                ),
                child: const _Hint(),
              ),
            _Hud(game: game, onPause: onPause),
          ],
        );
      },
    );
  }
}

/// The four lanterns as real buttons over the painted ones (at least 96 px
/// each), telling screen readers which lantern is lit.
class _LanternButtons extends StatelessWidget {
  const _LanternButtons({required this.game, required this.view});

  final LanternEchoGame game;
  final LanternView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      children: [
        for (final lantern in Lantern.values)
          Positioned.fromRect(
            rect: view.target(lantern),
            child: Semantics(
              key: ValueKey('lantern_${lantern.name}'),
              container: true,
              button: true,
              label: game.sim.isLit(lantern)
                  ? l10n.lanternButtonLit(lanternName(l10n, lantern))
                  : l10n.lanternButton(lanternName(l10n, lantern)),
              onTap: () => game.tap(lantern),
              excludeSemantics: true,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                // On touch down, so quick sequences feel immediate.
                onPointerDown: (_) => game.tap(lantern),
                child: const SizedBox.expand(),
              ),
            ),
          ),
      ],
    );
  }
}

/// How to play, until the first round is echoed back.
class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IgnorePointer(
      child: Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: LanternPalette.pill,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: t.line),
          ),
          child: Text(
            context.l10n.lanternHint,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: t.text2),
          ),
        ),
      ),
    );
  }
}

/// Puts the hint 44 px above the bottom (the mockup) when there is room,
/// and otherwise lower, under Pip's feet, so it never covers Pip.
class _HintLayout extends SingleChildLayoutDelegate {
  const _HintLayout({required this.grassY, required this.bottomInset});

  /// Screen y of the grass Pip sits on.
  final double grassY;
  final double bottomInset;

  static const double _side = 16;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        Size(
          math.max(0, constraints.maxWidth - 2 * _side),
          constraints.maxHeight,
        ),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final bottom = size.height - bottomInset;
    var y = math.max(bottom - 44 - childSize.height, grassY + 10);
    // Always on screen, even if that means over Pip.
    y = math.min(y, bottom - 8 - childSize.height);
    return Offset((size.width - childSize.width) / 2, y);
  }

  @override
  bool shouldRelayout(_HintLayout oldDelegate) =>
      oldDelegate.grassY != grassY || oldDelegate.bottomInset != bottomInset;
}

/// Pause, the round and hearts on top, and the status pill (WATCH or YOUR
/// TURN, with progress dots) under them.
class _Hud extends StatelessWidget {
  const _Hud({required this.game, required this.onPause});

  final LanternEchoGame game;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final sim = game.sim;
    final playing = game.playing;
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
                      background: LanternPalette.pill,
                      foreground: t.text,
                      onPressed: playing ? onPause : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: IgnorePointer(
                          child: _RoundPill(round: sim.round),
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
                if (playing) ...[
                  const SizedBox(height: 10),
                  IgnorePointer(
                    child: _StatusPill(
                      watching: sim.phase == LanternPhase.watch,
                      progress: sim.progress,
                      total: sim.round,
                      nudged: game.waiting,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ROUND and the round's number.
class _RoundPill extends StatelessWidget {
  const _RoundPill({required this.round});

  final int round;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      container: true,
      label: context.l10n.lanternRoundLabel(round),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: LanternPalette.pill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: LanternPalette.round.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: HudLabel(context.l10n.lanternRound, color: t.text2),
            ),
            const SizedBox(width: 6),
            Text(
              '$round',
              style: context.textStyles.stat.copyWith(
                fontSize: 15,
                color: LanternPalette.round,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// WATCH or YOUR TURN with a dot per step of the sequence (filled: shown
/// or tapped so far), or "7/15" for long sequences. A tap while the
/// lanterns play lights up its border for a moment.
class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.watching,
    required this.progress,
    required this.total,
    required this.nudged,
  });

  final bool watching;
  final int progress;
  final int total;
  final bool nudged;

  /// Longer sequences show "7/15" instead of dots.
  static const int maxDots = 12;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = watching ? LanternPalette.watch : LanternPalette.yourTurn;
    final label = watching ? l10n.lanternWatch : l10n.lanternYourTurn;
    return Semantics(
      container: true,
      label: watching
          ? l10n.lanternWatchStatus(progress, total)
          : l10n.lanternTurnStatus(progress, total),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: LanternPalette.pillSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: nudged
                ? color.withValues(alpha: 0.8)
                : LanternPalette.pillLine,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.hud.copyWith(
                  fontSize: 12,
                  letterSpacing: 1.6,
                  color: color,
                ),
              ),
            ),
            const SizedBox(width: 10),
            if (total > maxDots)
              Text(
                l10n.lanternProgress(progress, total),
                style: context.textStyles.stat.copyWith(
                  fontSize: 12,
                  color: color,
                ),
              )
            else
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i < progress ? color : LanternPalette.dotEmpty,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _ResultsSheet extends StatelessWidget {
  const _ResultsSheet({
    required this.perfect,
    required this.score,
    required this.lanterns,
    required this.best,
    required this.newBest,
    required this.result,
    required this.rewards,
  });

  final bool perfect;
  final int score;
  final int lanterns;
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
                    perfect ? l10n.lanternPerfect : l10n.hopOutOfHearts,
                    style: text.titleLarge,
                  ),
                ),
                PipAvatar.me(
                  expression: perfect
                      ? PipExpression.cheer
                      : PipExpression.sleepy,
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
                  child: _Stat(label: l10n.lanternLanterns, value: lanterns),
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
