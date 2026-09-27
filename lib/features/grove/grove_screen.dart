import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/game/game_surface.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/hud_label.dart';
import '../games/widgets/game_widgets.dart';
import '../games/widgets/my_pip.dart';
import '../rewards/state/rewards_controller.dart';
import 'art/grove_art.dart';
import 'scene/grove_scene.dart';
import 'widgets/grove_fallback.dart';
import 'widgets/grove_hotspots.dart';
import 'widgets/rewarded_plays_panel.dart';

/// Pip's Grove: the calm game hub. A pixel night scene (dawn in the Day
/// theme) with Pip, the decorations bought in the shop, and hotspots for
/// Pip Hop, Breathe, Firefly Catch, Leaf Glide, Lantern Echo and the Weekly
/// Boss; below it, today's rewarded plays. The Shop button sits in the
/// header, next to the motes it spends.
class GroveScreen extends StatefulWidget {
  const GroveScreen({super.key});

  @override
  State<GroveScreen> createState() => _GroveScreenState();
}

class _GroveScreenState extends State<GroveScreen> {
  late final RewardsController _rewards = JustDi.get<RewardsController>();
  late final Listenable _pip = Listenable.merge(myPipListenables());
  late final Listenable _decorations = Listenable.merge([
    _rewards.balance,
    _rewards.hiddenDecorations,
  ]);
  GroveScene? _scene;
  bool? _night;

  @override
  void initState() {
    super.initState();
    unawaited(_rewards.load());
    _decorations.addListener(_syncDecorations);
    _pip.addListener(_syncPip);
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
      );
    }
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
    _pip.removeListener(_syncPip);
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
            // The scene card is exactly as wide as the header and the panel
            // (the art scales to fit; nearest-neighbour keeps it sharp). On
            // tall windows it is capped so the panel stays in view.
            final width = math.min(constraints.maxWidth, 560.0) - 40;
            final byWidth = width / GroveArt.width;
            final byHeight = constraints.maxHeight * 0.66 / GroveArt.height;
            final scale = math.max(math.min(byWidth, byHeight), 1.4);
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      children: [
                        _Header(
                          onBack: _back,
                          onShop: () => context.push(Routes.shop),
                          rewards: _rewards,
                        ),
                        const SizedBox(height: 16),
                        _sceneCard(GroveArt.size * scale),
                        const SizedBox(height: 16),
                        SignalConsumer(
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
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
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
                ),
              ),
              overlay: GroveHotspots(
                onHop: () => context.push(Routes.groveHop),
                onBreathe: () => context.push(Routes.groveBreathe),
                onBoss: () => context.push(Routes.boss),
                onFirefly: () => context.push(Routes.groveFirefly),
                onGlide: () => context.push(Routes.groveGlide),
                onLantern: () => context.push(Routes.groveLantern),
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
