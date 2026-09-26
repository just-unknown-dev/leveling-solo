import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/app_router.dart' show rootNavigatorKey;
import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/game/game_host.dart';
import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/rank_badge.dart';
import '../../auth/auth_controller.dart';
import '../../rewards/state/rewards_controller.dart';
import '../state/celebration_coordinator.dart';
import 'celebration_pip.dart';
import 'level_up_sheet.dart';
import 'rank_up_overlay.dart';

/// Celebrates level-ups and rank-ups above every screen. Wrap the app's
/// router child with it (`MaterialApp.router(builder: ...)`).
///
/// It shows the [CelebrationCoordinator]'s pending moment on the root
/// navigator: a rank-up as a see-through page with the engine cutscene and
/// the rank card, a level-up as a bottom sheet with a small sparkle. Each
/// plays its sound and haptic and is announced to screen readers. With
/// reduced motion, or without the game engine, the Flutter-only versions
/// show.
///
/// The coordinator is [coordinator], else the registered one, else one this
/// widget creates (and disposes) from the registered services. It also
/// feeds the router's location to the coordinator, which holds moments
/// back during the welcome flow.
class CelebrationHost extends StatefulWidget {
  const CelebrationHost({
    super.key,
    required this.child,
    this.coordinator,
    this.navigatorKey,
    this.host,
    this.xp,
  });

  final Widget child;
  final CelebrationCoordinator? coordinator;

  /// Defaults to the app's [rootNavigatorKey].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Defaults to the registered [GameHost], if any.
  final GameHost? host;

  /// Defaults to the registered [XpEngine], if any.
  final XpEngine? xp;

  @override
  State<CelebrationHost> createState() => _CelebrationHostState();
}

class _CelebrationHostState extends State<CelebrationHost> {
  late final CelebrationCoordinator _coordinator;
  bool _ownsCoordinator = false;
  GoRouter? _router;
  bool _presenting = false;
  int _navigatorTries = 0;

  GlobalKey<NavigatorState> get _navigatorKey =>
      widget.navigatorKey ?? rootNavigatorKey;
  GameHost? get _host => widget.host ?? JustDi.getOrNull<GameHost>();
  XpEngine? get _xp => widget.xp ?? JustDi.getOrNull<XpEngine>();

  @override
  void initState() {
    super.initState();
    final existing =
        widget.coordinator ?? JustDi.getOrNull<CelebrationCoordinator>();
    _coordinator = existing ?? _createCoordinator();
    _ownsCoordinator = existing == null;
    _coordinator
      ..start()
      ..pending.addListener(_onPending);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attachRouter();
      _onPending();
    });
  }

  CelebrationCoordinator _createCoordinator() {
    final auth = JustDi.getOrNull<AuthController>();
    return CelebrationCoordinator(
      xp: _xp ?? JustDi.get<XpEngine>(),
      kv: JustDi.get<KvService>(),
      ownerUid: () => auth?.uid ?? 'local-guest',
      sync: JustDi.getOrNull<SyncService>(),
      host: _host,
      accountChanges: auth?.currentUser,
    );
  }

  @override
  void dispose() {
    _coordinator.pending.removeListener(_onPending);
    _router?.routerDelegate.removeListener(_onRoute);
    if (_ownsCoordinator) _coordinator.dispose();
    super.dispose();
  }

  void _attachRouter() {
    if (!mounted || _router != null) return;
    final context = _navigatorKey.currentContext;
    if (context == null) return;
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    _router = router;
    router.routerDelegate.addListener(_onRoute);
    _onRoute();
  }

  void _onRoute() {
    final router = _router;
    if (router == null) return;
    _coordinator.location.value =
        router.routerDelegate.currentConfiguration.uri.path;
  }

  void _onPending() {
    final moment = _coordinator.pending.value;
    if (moment == null || _presenting || !mounted) return;
    final navigator = _navigatorKey.currentState;
    if (navigator == null) {
      // Not built yet: try again after the next frame.
      if (++_navigatorTries <= 30) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _onPending());
      }
      return;
    }
    _attachRouter();
    _presenting = true;
    unawaited(_present(navigator, moment));
  }

  Future<void> _present(
    NavigatorState navigator,
    CelebrationMoment moment,
  ) async {
    try {
      switch (moment) {
        case RankUpMoment():
          await _presentRankUp(navigator, moment);
        case LevelUpMoment():
          await _presentLevelUp(navigator, moment);
      }
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'celebrations',
          context: ErrorDescription('showing $moment'),
        ),
      );
    } finally {
      _presenting = false;
      _coordinator.dismiss();
    }
  }

  Future<void> _presentLevelUp(
    NavigatorState navigator,
    LevelUpMoment moment,
  ) async {
    final context = navigator.context;
    final host = _host;
    final useEngine =
        !MediaQuery.disableAnimationsOf(context) &&
        host != null &&
        host.isReady;
    final progress =
        _xp?.progress.value ??
        LevelCurve.resolve(LevelCurve.cumulativeXpForLevel(moment.toLevel));
    _feedback(Sfx.levelUp, (haptics) => haptics.medium());
    _announce(
      context,
      L10n.current.celebrateLevelUpAnnouncement(moment.toLevel),
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => LevelUpSheet(
        moment: moment,
        progress: progress,
        style: _pipStyle(),
        useEngine: useEngine,
        host: host,
      ),
    );
  }

  Future<void> _presentRankUp(
    NavigatorState navigator,
    RankUpMoment moment,
  ) async {
    final reduceMotion = MediaQuery.disableAnimationsOf(navigator.context);
    final host = _host;
    if (host != null &&
        !reduceMotion &&
        (host.status.value == GameHostStatus.idle ||
            host.status.value == GameHostStatus.warming)) {
      // Worth a short wait: the cutscene is the whole point of a rank-up.
      await host.warmUp().timeout(
        const Duration(seconds: 2),
        onTimeout: () => false,
      );
    }
    if (!navigator.mounted) return;
    final cutscene = !reduceMotion && host != null && host.isReady;
    _feedback(Sfx.rankUp, (haptics) => haptics.heavy());
    _announce(
      navigator.context,
      L10n.current.celebrateRankUpAnnouncement(
        L10n.current.rankBadgeLabel(moment.toRank.letter, moment.toRank.title),
      ),
    );
    await navigator.push(
      rankUpRoute(
        moment: moment,
        totalXp:
            _xp?.totalXp.value ??
            LevelCurve.cumulativeXpForLevel(moment.toLevel),
        style: _pipStyle(),
        cutscene: cutscene,
        host: host,
      ),
    );
  }

  /// The user's sash colour and accessories, so celebrations show their Pip.
  CelebrationPipStyle _pipStyle() {
    final categoryXp = <XpCategory, int>{
      for (final entry in (_xp?.categoryXp.value ?? const {}).entries)
        ?XpCategory.tryParse(entry.key): entry.value,
    };
    return CelebrationPipStyle(
      sashArea: PipLook.topArea(categoryXp),
      accessories:
          JustDi.getOrNull<RewardsController>()?.equipped.value ?? const {},
    );
  }

  void _feedback(Sfx sfx, void Function(HapticsService haptics) haptic) {
    final host = _host;
    final sounds = JustDi.getOrNull<SfxService>() ?? host?.sfx;
    unawaited(sounds?.play(sfx));
    final haptics = JustDi.getOrNull<HapticsService>() ?? host?.haptics;
    if (haptics != null) haptic(haptics);
  }

  void _announce(BuildContext context, String message) {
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

  @override
  Widget build(BuildContext context) => widget.child;
}
