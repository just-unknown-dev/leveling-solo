import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_layout.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/game/haptics_service.dart';
import '../../core/game/sfx_service.dart';
import '../../core/leveling/life_category.dart';
import '../../core/leveling/xp_engine.dart';
import '../../core/services/app_lifecycle_watcher.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/game_tile.dart';
import '../../shared/widgets/hud_label.dart';
import '../../shared/widgets/pixel_stars.dart';
import '../../shared/widgets/split_columns.dart';
import '../../shared/widgets/undo_snackbar.dart';
import '../auth/auth_controller.dart';
import '../health/domain/health_framework.dart';
import '../health/state/health_controller.dart';
import '../health/state/meal_plan_controller.dart';
import '../health/ui/plan/plan_format.dart';
import '../pip/ui/pip_mood.dart';
import 'state/daily_quests_controller.dart';
import 'widgets/character_card.dart';
import 'widgets/daily_quest_tile.dart';
import 'widgets/xp_orb.dart';

/// Today: the character card (Pip, rank, level, XP, a line from Pip and the
/// four areas) and the daily quests.
///
/// Habits and milestones complete in place (XP orb, Pip cheers, undo);
/// meals, moves and spending open their editors.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen>
    with TickerProviderStateMixin {
  late final DailyQuestsController _quests = DailyQuestsController.instance;
  final PipMood _mood = PipMood();
  final GlobalKey _xpBarKey = GlobalKey(debugLabel: 'today-xp-bar');
  final Set<String> _busy = {};

  GoRouter? _router;
  OverlayEntry? _orb;
  AnimationController? _orbController;

  @override
  void initState() {
    super.initState();
    unawaited(_quests.load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Coming back to Today (e.g. from Profile) re-reads the user's name and
    // focus areas.
    final router = GoRouter.maybeOf(context);
    if (router != _router) {
      _router?.routerDelegate.removeListener(_onRouteChanged);
      _router = router;
      router?.routerDelegate.addListener(_onRouteChanged);
    }
  }

  void _onRouteChanged() {
    final path = _router?.routerDelegate.currentConfiguration.uri.path;
    if (path == Routes.today) unawaited(_quests.load());
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onRouteChanged);
    _removeOrb();
    _mood.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.fromLTRB(20, 0, 20, 32);
    final header = PixelStars(
      child: Padding(
        padding: const EdgeInsets.only(top: 22),
        child: _Header(quests: _quests),
      ),
    );
    final character = CharacterCard(
      xpBarKey: _xpBarKey,
      quests: _quests,
      mood: _mood,
      onOpen: _open,
    );
    final quests = _QuestSection(
      quests: _quests,
      onTick: _onTick,
      onOpen: (quest) => _open(_quests.routeFor(quest)),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, box) {
            // Wide windows: the character beside the day's quests.
            if (box.fitsTwoColumns(padding)) {
              return ListView(
                padding: box.centred(padding, AppLayout.wide),
                children: [
                  header,
                  const SizedBox(height: 16),
                  SplitColumns(start: [character], end: [quests]),
                ],
              );
            }
            return ListView(
              padding: box.centred(padding, 600),
              children: [
                header,
                const SizedBox(height: 16),
                character,
                const SizedBox(height: 18),
                quests,
              ],
            );
          },
        ),
      ),
    );
  }

  /// Full-screen editors are pushed (Add food with any query, e.g. the next
  /// planned meal); tab pages (a habit, a quest, Money) are gone to.
  void _open(String route) {
    const pushed = {
      Routes.activityNew,
      Routes.habitNew,
      Routes.questNew,
      Routes.financeOnboarding,
    };
    if (pushed.contains(route) ||
        route.startsWith(Routes.foodNew) ||
        route.startsWith(Routes.transactionNew())) {
      unawaited(context.push(route));
    } else {
      context.go(route);
    }
  }

  Future<void> _onTick(DailyQuest quest, BuildContext tickContext) async {
    if (!_busy.add(quest.id)) return;
    try {
      if (quest.done) {
        if (DailyQuestsController.completesInPlace(quest)) {
          JustDi.getOrNull<HapticsService>()?.selection();
          await _quests.uncomplete(quest);
        }
        return;
      }
      final xp = JustDi.get<XpEngine>();
      final l10n = context.l10n;
      final title = questTitle(quest, _quests, l10n);
      final before = xp.totalXp.value;
      final action = await _quests.complete(quest);
      if (!mounted) return;
      switch (action) {
        case DailyQuestOpenRoute(:final route):
          _open(route);
        case DailyQuestCompleted(:final undo, :final message):
          final gained = xp.totalXp.value - before;
          JustDi.getOrNull<HapticsService>()?.light();
          unawaited(JustDi.getOrNull<SfxService>()?.play(Sfx.questDone));
          _mood.cheer();
          if (gained > 0 && tickContext.mounted) {
            _flyOrb(tickContext, l10n.todayRewardXp(gained));
          }
          showUndoSnackBar(
            context,
            message:
                message ??
                (gained > 0
                    ? l10n.todayQuestDoneXpSnack(title, gained)
                    : l10n.todayQuestDoneSnack(title)),
            onUndo: undo,
          );
        case DailyQuestNoop():
          break;
      }
    } finally {
      _busy.remove(quest.id);
    }
  }

  /// Sends an XP orb from the tick to the XP bar (skipped when the user
  /// asked for less motion).
  void _flyOrb(BuildContext tickContext, String label) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final overlay = Overlay.maybeOf(context);
    final overlayBox = overlay?.context.findRenderObject() as RenderBox?;
    final fromBox = tickContext.findRenderObject() as RenderBox?;
    final toBox = _xpBarKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlay == null ||
        overlayBox == null ||
        fromBox == null ||
        toBox == null ||
        !fromBox.attached ||
        !toBox.attached) {
      return;
    }
    final fraction = JustDi.get<XpEngine>().progress.value.fraction;
    final from = fromBox.localToGlobal(
      fromBox.size.center(Offset.zero),
      ancestor: overlayBox,
    );
    final end = toBox.localToGlobal(
      Offset(toBox.size.width * fraction, toBox.size.height / 2),
      ancestor: overlayBox,
    );
    final to = Offset(end.dx, end.dy < 0 ? 0 : end.dy);

    _removeOrb();
    final controller = AnimationController(
      vsync: this,
      duration: XpOrb.duration,
    );
    final entry = OverlayEntry(
      builder: (_) =>
          XpOrb(animation: controller, from: from, to: to, label: label),
    );
    _orbController = controller;
    _orb = entry;
    overlay.insert(entry);
    controller.forward().whenComplete(() {
      if (_orbController == controller) _removeOrb();
    });
  }

  void _removeOrb() {
    _orb
      ?..remove()
      ..dispose();
    _orb = null;
    _orbController?.dispose();
    _orbController = null;
  }
}

/// The date, a greeting with the user's name and the profile button.
class _Header extends StatelessWidget {
  const _Header({required this.quests});

  final DailyQuestsController quests;

  @override
  Widget build(BuildContext context) {
    final auth = JustDi.getOrNull<AuthController>();
    final clock = JustDi.get<Clock>();
    final today =
        JustDi.getOrNull<AppLifecycleWatcher>()?.today ??
        Signal<LocalDate>(clock.today());
    return SignalConsumer(
      signals: [today, quests.profileName, ?auth?.currentUser],
      builder: (context, _) {
        final t = context.tokens;
        final l10n = context.l10n;
        final date = today.value.toDateTime();
        final name = quests.profileName.value ?? auth?.currentUser.value?.label;
        final hour = clock.now().hour;
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HudLabel(
                    l10n.todayDateLabel(
                      DateFormat.EEEE().format(date),
                      DateFormat.MMMMd().format(date),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    header: true,
                    child: Text(
                      _greeting(l10n, hour, name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: l10n.todayProfileTooltip,
              onPressed: () => context.push(Routes.profile),
              style: IconButton.styleFrom(
                fixedSize: const Size.square(44),
                minimumSize: const Size.square(44),
                backgroundColor: t.surface,
                foregroundColor: t.text2,
                side: BorderSide(color: t.line),
                shape: const CircleBorder(),
              ),
              icon: const Icon(Icons.person_outline_rounded, size: 22),
            ),
          ],
        );
      },
    );
  }

  static String _greeting(AppLocalizations l10n, int hour, String? name) {
    final named = name != null && name.trim().isNotEmpty;
    if (hour >= 5 && hour < 12) {
      return named
          ? l10n.todayGreetingMorning(name)
          : l10n.todayGreetingMorningPlain;
    }
    if (hour >= 12 && hour < 18) {
      return named
          ? l10n.todayGreetingAfternoon(name)
          : l10n.todayGreetingAfternoonPlain;
    }
    return named
        ? l10n.todayGreetingEvening(name)
        : l10n.todayGreetingEveningPlain;
  }
}

/// "Daily quests" with progress pips and the count done, then one game tile
/// per quest. The first open quest is lifted as the one to do next.
class _QuestSection extends StatelessWidget {
  const _QuestSection({
    required this.quests,
    required this.onTick,
    required this.onOpen,
  });

  final DailyQuestsController quests;
  final Future<void> Function(DailyQuest quest, BuildContext tickContext)
  onTick;
  final void Function(DailyQuest quest) onOpen;

  @override
  Widget build(BuildContext context) {
    final health = JustDi.get<HealthController>();
    final plan = JustDi.getOrNull<MealPlanController>();
    return SignalConsumer(
      signals: [
        quests.quests,
        health.todayFood,
        health.calorieTarget,
        health.activityLevel,
        // The next planned meal's foods, under the meal quest.
        ?plan?.todayPlan,
      ],
      builder: (context, _) {
        final t = context.tokens;
        final l10n = context.l10n;
        final list = quests.quests.value;
        final done = quests.completedCount.value;
        final total = quests.countedTotal.value;
        final next = list.where((q) => !q.done && !q.isSetup).firstOrNull;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DailyQuestsHeader(
              label: l10n.todayDailyQuests,
              done: done,
              total: total,
              progressLabel: l10n.todayQuestsProgress(done, total),
            ),
            const SizedBox(height: 12),
            if (list.isEmpty)
              GameTile(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.todayQuestsEmpty,
                  style: Theme.of(context).textTheme.labelMedium!
                      .copyWith(color: t.muted, fontWeight: FontWeight.w400),
                ),
              )
            else
              for (final (i, quest) in list.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                _tile(context, quest, active: identical(quest, next)),
              ],
          ],
        );
      },
    );
  }

  Widget _tile(BuildContext context, DailyQuest quest, {required bool active}) {
    final l10n = context.l10n;
    final title = questTitle(quest, quests, l10n);
    final subtitle = questSubtitle(quest, quests, l10n);
    final area = questArea(quest);
    if (quest.isSetup) {
      return DailyQuestInviteTile(
        key: ValueKey(quest.id),
        area: area,
        title: title,
        subtitle: subtitle,
        onOpen: () => onOpen(quest),
      );
    }
    final inPlace = DailyQuestsController.completesInPlace(quest);
    // On a planned day the tick logs the next planned meal as planned; the
    // quest itself pays nothing extra (each meal earns what any meal does).
    final planned = quest.kind == DailyQuestKind.meal && quest.goal != null;
    final reward = planned ? null : quests.rewardXp(quest);
    final next = planned ? quest.refUid : null;
    return DailyQuestTile(
      key: ValueKey(quest.id),
      area: area,
      title: title,
      subtitle: subtitle,
      done: quest.done,
      active: active,
      progress: quest.progress,
      goal: quest.goal,
      checkLabel: quest.done
          ? l10n.todayDoneStatus(title)
          : next != null
          ? l10n.todayQuestPlanLog(MealType.fromName(next).title)
          : l10n.todayCompleteAction(title),
      // A done habit or milestone can be taken back.
      checkTooltip: quest.done && inPlace ? l10n.todayUndoAction(title) : null,
      onTick: quest.done && !inPlace
          ? null
          : (tickContext) => unawaited(onTick(quest, tickContext)),
      onOpen: () => onOpen(quest),
      rewardLabel: reward == null ? null : l10n.todayRewardXp(reward),
    );
  }
}

/// The life area a daily quest belongs to (its icon and colour).
LifeCategory questArea(DailyQuest quest) => switch (quest.kind) {
  DailyQuestKind.habit || DailyQuestKind.setupHabit => LifeCategory.habits,
  DailyQuestKind.meal || DailyQuestKind.move => LifeCategory.health,
  DailyQuestKind.spend || DailyQuestKind.setupMoney => LifeCategory.finances,
  DailyQuestKind.milestone || DailyQuestKind.setupQuest => LifeCategory.custom,
};

/// The title of a daily quest as shown on Today.
String questTitle(
  DailyQuest quest,
  DailyQuestsController quests,
  AppLocalizations l10n,
) => switch (quest.kind) {
  DailyQuestKind.habit || DailyQuestKind.milestone => quest.title ?? '',
  DailyQuestKind.meal => switch (quest.goal) {
    final goal? => l10n.todayQuestPlanTitle(quest.progress ?? 0, goal),
    null => l10n.todayQuestMeal,
  },
  DailyQuestKind.move => l10n.todayQuestMove(
    ActivityRules.minQualifyingMinutes,
  ),
  DailyQuestKind.spend => l10n.todayQuestSpend,
  DailyQuestKind.setupHabit => l10n.todayQuestSetupHabit,
  DailyQuestKind.setupQuest => l10n.todayQuestSetupQuest,
  DailyQuestKind.setupMoney => l10n.todayQuestSetupMoney,
};

/// The line under a daily quest's title. It leaves out the area: the tile's
/// icon shows it.
String questSubtitle(
  DailyQuest quest,
  DailyQuestsController quests,
  AppLocalizations l10n,
) {
  switch (quest.kind) {
    case DailyQuestKind.habit:
      final habit = quests.habitFor(quest);
      return habit == null ? '' : l10n.commonMinutes(habit.targetMinutes);
    case DailyQuestKind.meal when quest.goal != null:
      // A planned day: the next planned meal and its foods.
      if (quest.done) return l10n.todayQuestPlanDone;
      final next = quest.refUid;
      final plan = JustDi.getOrNull<MealPlanController>();
      final planned = next == null
          ? null
          : plan?.todayPlan.value.meals[MealType.fromName(next)];
      if (planned != null) {
        return l10n.todayQuestPlanNext(
          planned.mealType.title,
          l10n.planItemsSummary(planned.items),
        );
      }
      return _kcalLeft(l10n);
    case DailyQuestKind.meal:
      return _kcalLeft(l10n);
    case DailyQuestKind.move:
      return l10n.todayQuestMoveHint;
    case DailyQuestKind.spend:
      return l10n.todayQuestSpendHint;
    case DailyQuestKind.milestone:
      return quests.questFor(quest)?.title ?? '';
    case DailyQuestKind.setupHabit:
      return l10n.todayQuestSetupHabitSubtitle;
    case DailyQuestKind.setupQuest:
      return l10n.todayQuestSetupQuestSubtitle;
    case DailyQuestKind.setupMoney:
      return l10n.todayQuestSetupMoneySubtitle;
  }
}

/// "N kcal left" today, or a hint once the target is reached.
String _kcalLeft(AppLocalizations l10n) {
  final health = JustDi.get<HealthController>();
  final left = health.calorieTarget.value - health.caloriesToday;
  if (left <= 0) return l10n.todayQuestMealHint;
  return l10n.healthKcalLeft(left);
}
