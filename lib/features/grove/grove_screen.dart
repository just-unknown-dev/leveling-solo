import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_layout.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/game/game_surface.dart';
import '../../core/game/haptics_service.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/hud_label.dart';
import '../games/widgets/game_widgets.dart';
import '../games/widgets/my_pip.dart';
import '../pip/ui/pip_card.dart';
import '../rewards/state/rewards_controller.dart';
import '../today/state/daily_quests_controller.dart';
import 'art/grove_art.dart';
import 'pip/grove_lines.dart';
import 'pip/grove_pip.dart';
import 'pip/grove_pip_bubble.dart';
import 'pip/grove_pip_layer.dart';
import 'scene/grove_scene.dart';
import 'widgets/grove_fallback.dart';
import 'widgets/grove_hotspots.dart';
import 'widgets/rewarded_plays_panel.dart';

/// Pip's Grove: the calm game hub. A pixel night scene (dawn in the Day
/// theme) with Pip, the decorations bought in the shop, and hotspots for
/// Pip Hop, Breathe, Firefly Catch, Leaf Glide, Lantern Echo and the Weekly
/// Boss; below it, today's rewarded plays. The Shop button sits in the
/// header, next to the motes it spends.
///
/// Pip is interactive: tap it to talk, stroke it to pet it, long-press it
/// for its card, or tap the meadow to send it strolling. Left alone it
/// wanders and, after a while, dozes. One [GrovePip] drives both the engine
/// scene and the fallback; it runs only while this route is the current one
/// (and the app is in front).
class GroveScreen extends StatefulWidget {
  const GroveScreen({super.key});

  @override
  State<GroveScreen> createState() => _GroveScreenState();
}

class _GroveScreenState extends State<GroveScreen>
    with SingleTickerProviderStateMixin {
  late final RewardsController _rewards = JustDi.get<RewardsController>();
  late final Clock _clock = JustDi.getOrNull<Clock>() ?? const SystemClock();
  late final Listenable _pipLook = Listenable.merge(myPipListenables());
  late final Listenable _decorations = Listenable.merge([
    _rewards.balance,
    _rewards.hiddenDecorations,
  ]);
  late final GrovePip _pip = GrovePip(
    seed: _clock.now().millisecondsSinceEpoch,
    facts: _talkFacts,
    onSay: _announce,
  );
  late final Ticker _ticker = createTicker(_tick);
  Duration _lastTick = Duration.zero;
  GroveScene? _scene;
  bool? _night;

  @override
  void initState() {
    super.initState();
    unawaited(_rewards.load());
    _decorations.addListener(_syncDecorations);
    _pipLook.addListener(_syncPip);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final night = Theme.of(context).brightness == Brightness.dark;
    if (night != _night) {
      _night = night;
      _scene = GroveScene(
        pip: myPipKey(night: night),
        decorations: _rewards.visibleDecorations,
        night: night,
        walker: _pip.walker,
      );
    }
    _pip.reduceMotion = MediaQuery.disableAnimationsOf(context);
    // Pip rests while another route (a game, the shop, Pip's card) is on
    // top. In the background no frames come, so the ticker waits too.
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (current && !_ticker.isActive) {
      _lastTick = Duration.zero;
      unawaited(_ticker.start());
    } else if (!current && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    // A long gap (a pause) is not time Pip spent walking.
    _pip.tick(dt.clamp(0.0, 0.1));
  }

  GroveTalkFacts _talkFacts() => GroveTalkFacts(
    hour: _clock.now().hour,
    night: _night ?? true,
    playsLeft: _rewards.playsLeftToday,
    motes: _rewards.motes,
    name: JustDi.getOrNull<DailyQuestsController>()?.profileName.value,
  );

  /// Screen readers hear each new line: the bubble is a live region on
  /// Android; elsewhere it is announced.
  void _announce(GroveLine line) {
    if (!mounted) return;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return;
    final view = View.maybeOf(context);
    if (view == null) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        view,
        groveLineText(context.l10n, line),
        Directionality.of(context),
      ),
    );
  }

  void _openCard() {
    JustDi.getOrNull<HapticsService>()?.selection();
    unawaited(showPipCard(context));
  }

  void _syncDecorations() {
    final scene = _scene;
    if (scene != null) {
      unawaited(scene.setDecorations(_rewards.visibleDecorations));
    }
  }

  void _syncPip() {
    final scene = _scene;
    final night = _night;
    if (scene != null && night != null) {
      unawaited(scene.setPip(myPipKey(night: night)));
    }
  }

  @override
  void dispose() {
    _decorations.removeListener(_syncDecorations);
    _pipLook.removeListener(_syncPip);
    _ticker.dispose();
    _pip.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final header = _Header(
              onBack: _back,
              onShop: () => context.push(Routes.shop),
              rewards: _rewards,
            );
            final plays = SignalConsumer(
              signals: [
                _rewards.sessionsToday,
                _rewards.playsUsedToday,
                _rewards.playsAllowedToday,
              ],
              builder: (context, _) => RewardedPlaysPanel(
                left: _rewards.playsLeftToday,
                used: _rewards.playsUsedToday.value,
                max: _rewards.policy.maxRewardedPlaysPerDay,
              ),
            );
            return constraints.maxWidth < AppLayout.medium
                ? _phone(constraints, header, plays)
                : _large(constraints, header, plays);
          },
        ),
      ),
    );
  }

  /// Phones: the header, the scene and the plays panel in one column.
  Widget _phone(BoxConstraints constraints, Widget header, Widget plays) {
    // The scene card is exactly as wide as the header and the panel (the
    // art scales to fit; nearest-neighbour keeps it sharp). On tall
    // windows it is capped so the panel stays in view.
    final width = math.min(constraints.maxWidth, 560.0) - 40;
    final byWidth = width / GroveArt.width;
    final byHeight = constraints.maxHeight * 0.66 / GroveArt.height;
    final scale = math.max(math.min(byWidth, byHeight), _minScale);
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              children: [
                header,
                const SizedBox(height: 16),
                _sceneCard(GroveArt.size * scale),
                const SizedBox(height: 16),
                plays,
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Smallest scale of the art, where the hotspots still fit around Pip.
  static const double _minScale = 1.4;

  /// Largest scale of the art: past it the hotspots look lost.
  static const double _maxScale = 4;

  /// Width of the column beside the scene on wide windows.
  static const double _sideWidth = 340;

  /// Gap between that column and the scene.
  static const double _sideGap = 24;

  /// About what the header and the plays panel take above and below the
  /// scene in one column; a little more just scrolls.
  static const double _stackedChrome = 200;

  /// Larger windows: the scene as large as fits. Wide ones put the header,
  /// the plays panel and a list of the games in a column beside it; tall
  /// ones keep the phone's column, as wide as the scene.
  Widget _large(BoxConstraints constraints, Widget header, Widget plays) {
    const padding = EdgeInsets.fromLTRB(24, 16, 24, 24);
    // Less the scene card's border.
    final width = constraints.maxWidth - padding.horizontal - 2;
    final height = constraints.maxHeight - padding.vertical - 2;
    double fit(double byWidth, double byHeight) =>
        math.min(math.min(byWidth, byHeight), _maxScale);
    final beside = fit(
      (width - _sideWidth - _sideGap) / GroveArt.width,
      height / GroveArt.height,
    );
    final stacked = fit(
      width / GroveArt.width,
      (height - _stackedChrome) / GroveArt.height,
    );

    if (beside >= stacked) {
      final scene = GroveArt.size * math.max(beside, _minScale);
      return SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: padding,
            child: SizedBox(
              height: scene.height + 2,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Scrolls on its own when short windows can't fit it; the
                  // scene stays put.
                  SizedBox(
                    width: _sideWidth,
                    // A column, not a list: its parts stay apart for
                    // screen readers, as on phones.
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          const SizedBox(height: 16),
                          plays,
                          const SizedBox(height: 24),
                          GroveGameList(
                            onHop: () => context.push(Routes.groveHop),
                            onBreathe: () => context.push(Routes.groveBreathe),
                            onBoss: () => context.push(Routes.boss),
                            onFirefly: () => context.push(Routes.groveFirefly),
                            onGlide: () => context.push(Routes.groveGlide),
                            onLantern: () => context.push(Routes.groveLantern),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: _sideGap),
                  _sceneCard(scene),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final scene = GroveArt.size * math.max(stacked, _minScale);
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: padding,
          child: SizedBox(
            width: scene.width + 2,
            child: Column(
              children: [
                header,
                const SizedBox(height: 16),
                _sceneCard(scene),
                const SizedBox(height: 16),
                plays,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sceneCard(Size size) {
    final t = context.tokens;
    final scene = _scene!;
    final night = _night ?? true;
    return Container(
      width: size.width + 2,
      height: size.height + 2,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: SizedBox.fromSize(
          size: size,
          child: Semantics(
            container: true,
            label: context.l10n.groveSceneLabel,
            child: GameSurface(
              scene: scene,
              interactive: false,
              fallback: ListenableBuilder(
                listenable: _decorations,
                builder: (context, _) => GroveFallback(
                  night: night,
                  decorations: _rewards.visibleDecorations,
                  pip: _pip,
                ),
              ),
              // Pip's touch layer sits under the hotspot buttons, so their
              // taps win; the bubble floats over everything, touch-through.
              overlay: Stack(
                fit: StackFit.expand,
                children: [
                  GrovePipLayer(pip: _pip, onCard: _openCard),
                  GroveHotspots(
                    onHop: () => context.push(Routes.groveHop),
                    onBreathe: () => context.push(Routes.groveBreathe),
                    onBoss: () => context.push(Routes.boss),
                    onFirefly: () => context.push(Routes.groveFirefly),
                    onGlide: () => context.push(Routes.groveGlide),
                    onLantern: () => context.push(Routes.groveLantern),
                    onPlaced: _pip.setBlocked,
                  ),
                  GrovePipBubble(pip: _pip),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Back, the grove's title, the motes balance and the Shop.
///
/// The motes chip drops its unit ("motes") when the row is too narrow for
/// it and a whole "PIP'S GROVE" label (small phones with large text).
class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.onShop,
    required this.rewards,
  });

  final VoidCallback onBack;
  final VoidCallback onShop;
  final RewardsController rewards;

  /// Back and Shop buttons and the gaps between the four parts.
  static const double _fixed = 44 + 10 + 10 + 8 + 44;

  /// The motes chip around its number and unit: border, padding, the
  /// diamond and the gaps (see [MotesChip]).
  static const double _chipChrome = 2 + 12 + 12 + 6 + 4 + 12;

  /// Whether the chip's unit fits beside a whole title label in [width].
  static bool _roomForUnit(BuildContext context, double width, int count) {
    final l10n = context.l10n;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text, TextStyle? style) {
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

    final label = measure(l10n.groveHud.toUpperCase(), context.textStyles.hud);
    final number = measure(
      '$count',
      context.textStyles.stat.copyWith(fontSize: 14),
    );
    final unit = measure(
      l10n.groveMotesUnit(count),
      Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12),
    );
    return width - _fixed - (_chipChrome + number + unit) >= label;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          GameCircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            iconSize: 18,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HudLabel(l10n.groveHud),
                const SizedBox(height: 2),
                Text(
                  l10n.groveTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SignalBuilder<MoteBalance>(
            signal: rewards.balance,
            builder: (context, balance, _) => MotesChip(
              count: balance.balance,
              showUnit: _roomForUnit(
                context,
                constraints.maxWidth,
                balance.balance,
              ),
            ),
          ),
          const SizedBox(width: 8),
          MergeSemantics(
            child: Semantics(
              hint: l10n.groveShopHint,
              child: GameCircleButton(
                icon: Icons.storefront_outlined,
                tooltip: l10n.groveShop,
                foreground: t.reward,
                onPressed: onShop,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
