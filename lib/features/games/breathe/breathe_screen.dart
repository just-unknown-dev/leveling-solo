import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart' show PipExpression;

import '../../../app/router/routes.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/game/game_surface.dart';
import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../habits/data/habit.dart';
import '../../habits/domain/habit_framework.dart';
import '../../habits/state/habits_controller.dart';
import '../../pip/ui/pip_avatar.dart';
import '../../rewards/data/game_session.dart';
import '../../rewards/state/rewards_controller.dart';
import '../widgets/game_widgets.dart';
import '../widgets/my_pip.dart';
import 'breathe_scene.dart';
import 'breathe_session.dart';
import 'breathe_sim.dart';

/// Breathe with Pip: six rounds of box breathing (4-4-4-4) around a ring.
///
/// Holding the screen while breathing in is optional guidance; the pattern
/// goes on regardless and nothing can fail. Finishing records a play and,
/// when a mindfulness habit is due today, offers to mark it done.
class BreatheScreen extends StatefulWidget {
  const BreatheScreen({super.key});

  @override
  State<BreatheScreen> createState() => _BreatheScreenState();
}

class _BreatheScreenState extends State<BreatheScreen>
    with SingleTickerProviderStateMixin {
  late final RewardsController _rewards = JustDi.get<RewardsController>();
  late final HabitsController? _habits = JustDi.getOrNull<HabitsController>();
  late final BreatheSession _session = BreatheSession(
    sfx: JustDi.getOrNull<SfxService>(),
    haptics: JustDi.getOrNull<HapticsService>(),
  );
  BreatheScene? _scene;
  bool? _night;
  late final Ticker _ticker = createTicker(_tick);
  late final AppLifecycleListener _lifecycle;
  Duration _last = Duration.zero;
  bool _finishing = false;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: _autoPause,
      onHide: _autoPause,
    );
    _startTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final night = Theme.of(context).brightness == Brightness.dark;
    if (night != _night) {
      _night = night;
      final t = context.tokens;
      _scene = BreatheScene(
        session: _session,
        pip: myPipKey(night: night),
        moteColor: t.mana,
        accentColor: t.reward,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
    }
  }

  void _startTicker() {
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt =
        (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = elapsed;
    _session.advance(math.min(dt, 0.25));
    if (_session.sim.isDone && !_finishing) unawaited(_finish());
  }

  /// The first mindfulness habit due today and not done yet.
  Habit? get _mindfulHabit {
    final habits = _habits;
    if (habits == null) return null;
    for (final habit in habits.dueToday) {
      if (habit.category == HabitCategory.mindfulness &&
          !habits.statsFor(habit).doneToday) {
        return habit;
      }
    }
    return null;
  }

  void _setPaused(bool paused) {
    _session.paused = paused;
    _scene?.paused = paused;
    if (paused) {
      _session.release();
      _ticker.stop();
    } else {
      _startTicker();
    }
  }

  void _autoPause() {
    if (!_session.paused && !_session.sim.isDone && !_sheetOpen) {
      unawaited(_pause());
    }
  }

  Future<void> _pause() async {
    if (_session.sim.isDone || _sheetOpen) return;
    _setPaused(true);
    _sheetOpen = true;
    final choice = await showGamePauseSheet(context);
    _sheetOpen = false;
    if (!mounted) return;
    switch (choice) {
      case GamePauseChoice.restart:
        _restart();
      case GamePauseChoice.quit:
        _leave();
      case GamePauseChoice.resume:
      case null:
        _setPaused(false);
    }
  }

  void _restart() {
    _finishing = false;
    _session.restart();
    _setPaused(false);
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.grove);
    }
  }

  Future<void> _finish() async {
    _finishing = true;
    _ticker.stop();
    _session.release();
    final sim = _session.sim;
    final result = _rewards.recordPlay(
      game: GameSession.breathe,
      score: sim.cycles,
      durationSeconds: sim.durationSeconds,
    )..ignore();
    final habit = _mindfulHabit;
    _sheetOpen = true;
    final again = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FinishSheet(
        breaths: sim.cycles,
        result: result,
        rewards: _rewards,
        habit: habit,
        habits: _habits,
      ),
    );
    _sheetOpen = false;
    if (!mounted) return;
    if (again ?? false) {
      _restart();
    } else {
      _leave();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _lifecycle.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final habits = _habits;
    return Scaffold(
      backgroundColor: t.bg,
      body: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _session.press(),
        onPointerUp: (_) => _session.release(),
        onPointerCancel: (_) => _session.release(),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _AmbientMotes()),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    _header(context),
                    Expanded(child: _guide(context)),
                    Text(
                      l10n.breatheHint,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: t.text2),
                    ),
                    if (habits != null)
                      SignalConsumer(
                        signals: [habits.habits, habits.stats],
                        builder: (context, _) {
                          final habit = _mindfulHabit;
                          if (habit == null) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: _HabitChip(name: habit.name),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Row(
      children: [
        GameCircleButton(
          icon: Icons.close_rounded,
          tooltip: l10n.commonClose,
          onPressed: _leave,
        ),
        const SizedBox(width: 10),
        Expanded(child: Center(child: HudLabel(l10n.breatheHud))),
        const SizedBox(width: 10),
        Semantics(
          label: l10n.breathePatternLabel,
          excludeSemantics: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.line),
            ),
            child: Text(
              l10n.breathePattern,
              style: context.textStyles.stat.copyWith(
                fontSize: 12,
                color: t.text2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _guide(BuildContext context) {
    final scene = _scene!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 12),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300, maxHeight: 300),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _RingPainter(
                      session: _session,
                      tokens: context.tokens,
                    ),
                  ),
                  ExcludeSemantics(
                    child: GameSurface(
                      scene: scene,
                      interactive: false,
                      fallback: _BreatheFallback(session: _session),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        ListenableBuilder(
          listenable: _session,
          builder: (context, _) =>
              _PhaseText(session: _session, onPause: () => unawaited(_pause())),
        ),
      ],
    );
  }
}

/// "Breathe in", the count and "Breath 3 of 6", with the pause button.
class _PhaseText extends StatelessWidget {
  const _PhaseText({required this.session, required this.onPause});

  final BreatheSession session;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final sim = session.sim;
    final phase = switch (sim.phase) {
      BreathPhase.ready => l10n.breatheGetReady,
      BreathPhase.inhale => l10n.breatheIn,
      BreathPhase.holdIn || BreathPhase.holdOut => l10n.breatheHold,
      BreathPhase.exhale => l10n.breatheOut,
      BreathPhase.done => l10n.breatheFinishedTitle,
    };
    final count = sim.count;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          label: count > 0 ? '$phase, $count' : phase,
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                phase,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 4),
              Text(
                count > 0 ? '$count' : '',
                style: context.textStyles.statLarge.copyWith(
                  fontSize: 44,
                  color: t.mana,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        HudLabel(l10n.breatheCycle(math.max(1, sim.cycle), sim.cycles)),
        const SizedBox(height: 8),
        GameCircleButton(
          icon: Icons.pause_rounded,
          tooltip: l10n.grovePause,
          onPressed: sim.isDone ? null : onPause,
        ),
      ],
    );
  }
}

/// Pip growing and shrinking with the breath, with rising motes (Flutter).
class _BreatheFallback extends StatelessWidget {
  const _BreatheFallback({required this.session});

  final BreatheSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        final size = BreatheMotion.pipSize(side, dpr);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (!reduceMotion)
              CustomPaint(
                painter: _MotesPainter(
                  session: session,
                  color: t.mana,
                  accent: t.reward,
                ),
              ),
            Center(
              child: ValueListenableBuilder<int>(
                valueListenable: session.frame,
                builder: (context, _, child) => Transform.scale(
                  scale: BreatheMotion.pipScale(
                    session.sim.fullness,
                    reduceMotion: reduceMotion,
                  ),
                  child: child,
                ),
                child: PipAvatar.me(
                  expression: PipExpression.happy,
                  size: size,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MotesPainter extends CustomPainter {
  _MotesPainter({
    required this.session,
    required this.color,
    required this.accent,
  }) : super(repaint: session.frame);

  final BreatheSession session;
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final sim = session.sim;
    // Motes show while breathing in and fade through the hold.
    final strength = switch (sim.phase) {
      BreathPhase.inhale => math.min(1.0, sim.phaseProgress * 3),
      BreathPhase.holdIn => 1 - sim.phaseProgress,
      _ => 0.0,
    };
    BreatheMotion.paintMotes(
      canvas,
      size.center(Offset.zero),
      math.min(size.width, size.height) / 2,
      sim.elapsed,
      strength,
      color,
      accent,
    );
  }

  @override
  bool shouldRepaint(_MotesPainter oldDelegate) =>
      oldDelegate.session != session ||
      oldDelegate.color != color ||
      oldDelegate.accent != accent;
}

/// Track, breath progress arc, quarter ticks and the soft inner disc.
class _RingPainter extends CustomPainter {
  _RingPainter({required this.session, required this.tokens})
    : super(repaint: session.frame);

  final BreatheSession session;
  final AppTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final k = side / 300;
    final centre = size.center(Offset.zero);
    final radius = 140 * k;
    final stroke = 6 * k;
    final sim = session.sim;

    final inSync = sim.holding && sim.holdExpected;
    canvas.drawCircle(
      centre,
      104 * k,
      Paint()..color = tokens.mana.withValues(alpha: inSync ? 0.12 : 0.07),
    );
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..color = tokens.raised
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    final progress = sim.cycleProgress;
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = tokens.mana
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }
    final tick = Paint()..color = tokens.muted.withValues(alpha: 0.55);
    for (var i = 0; i < 4; i++) {
      final angle = -math.pi / 2 + i * math.pi / 2;
      final at = centre + Offset(math.cos(angle), math.sin(angle)) * (radius);
      final vertical = i.isEven;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: at,
            width: (vertical ? 6 : 12) * k,
            height: (vertical ? 12 : 6) * k,
          ),
          Radius.circular(3 * k),
        ),
        tick,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.session != session || oldDelegate.tokens != tokens;
}

/// A few still motes scattered over the page (the mockup's background).
class _AmbientMotes extends CustomPainter {
  const _AmbientMotes();

  static const List<(double, double, double, bool, double)> _motes = [
    (0.12, 0.73, 4, true, 0.35),
    (0.23, 0.64, 3, true, 0.25),
    (0.80, 0.71, 4, true, 0.30),
    (0.72, 0.59, 3, false, 0.35),
    (0.15, 0.50, 3, false, 0.25),
    (0.85, 0.45, 4, true, 0.20),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const mana = Color(0xFF7FC8C0);
    const gold = Color(0xFFE2C46E);
    final paint = Paint()..isAntiAlias = false;
    for (final (x, y, s, isMana, alpha) in _motes) {
      paint.color = (isMana ? mana : gold).withValues(alpha: alpha);
      canvas.drawRect(
        Rect.fromLTWH(x * size.width, y * size.height, s, s),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_AmbientMotes oldDelegate) => false;
}

class _HabitChip extends StatelessWidget {
  const _HabitChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: t.mana.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.mana.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 16, color: t.mana),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              context.l10n.breatheCountsToward(name),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: t.text2),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishSheet extends StatefulWidget {
  const _FinishSheet({
    required this.breaths,
    required this.result,
    required this.rewards,
    required this.habit,
    required this.habits,
  });

  final int breaths;
  final Future<PlayResult> result;
  final RewardsController rewards;
  final Habit? habit;
  final HabitsController? habits;

  @override
  State<_FinishSheet> createState() => _FinishSheetState();
}

class _FinishSheetState extends State<_FinishSheet> {
  bool _marking = false;
  bool _marked = false;

  Future<void> _markDone() async {
    final habit = widget.habit;
    final habits = widget.habits;
    if (habit == null || habits == null || _marking) return;
    setState(() => _marking = true);
    await habits.completeToday(habit);
    if (!mounted) return;
    setState(() {
      _marking = false;
      _marked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final habit = widget.habit;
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.breatheFinishedTitle, style: text.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        l10n.breatheFinishedBody(widget.breaths),
                        style: text.bodyMedium?.copyWith(color: t.text2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const PipAvatar.me(
                  expression: PipExpression.happy,
                  size: 48,
                  excludeFromSemantics: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            PlayRewardText(
              result: widget.result,
              policy: widget.rewards.policy,
            ),
            if (habit != null) ...[
              const SizedBox(height: 16),
              if (_marked)
                Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: t.positive),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.breatheMarkedDone(habit.name),
                          style: text.bodyMedium?.copyWith(color: t.positive),
                        ),
                      ),
                    ],
                  ),
                )
              else
                FilledButton.tonalIcon(
                  onPressed: _marking ? null : () => unawaited(_markDone()),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    l10n.breatheMarkDone(habit.name),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.groveBackToGrove),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.breatheAgain),
            ),
          ],
        ),
      ),
    );
  }
}
