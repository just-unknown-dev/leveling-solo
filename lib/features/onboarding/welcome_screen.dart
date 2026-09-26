import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/data/storage/kv_service.dart';
import '../../core/data/storage/storage_keys.dart';
import '../../core/leveling/life_category.dart';
import '../../core/leveling/xp_engine.dart';
import '../../core/settings/app_settings.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/app_choice_chip.dart';
import '../../shared/widgets/hud_label.dart';
import '../habits/state/habits_controller.dart';
import '../pip/ui/pip_avatar.dart';
import '../pip/ui/pip_labels.dart';
import '../today/state/daily_quests_controller.dart';
import 'habit_templates.dart';

/// The first-run flow: meet Pip, say your name, pick focus areas and a
/// first habit. Every step can be skipped; finishing marks onboarding done
/// and the router moves on to Today.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

enum _Step { meet, name, focus, habit }

class _WelcomeScreenState extends State<WelcomeScreen> {
  final TextEditingController _name = TextEditingController();
  final Set<XpCategory> _focus = {};
  _Step _step = _Step.meet;
  HabitTemplate? _template;
  bool _finishing = false;

  KvService get _kv => JustDi.get<KvService>();

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  /// Picks up answers saved earlier (the flow was left half way).
  Future<void> _restore() async {
    final name = await _kv.readString(StorageKeys.profileName);
    final focus = DailyQuestsController.parseFocusAreas(
      await _kv.readString(StorageKeys.focusAreas),
    );
    if (!mounted) return;
    setState(() {
      if (_name.text.isEmpty && name != null) _name.text = name;
      if (_focus.isEmpty) _focus.addAll(focus);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _go(_Step step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  void _back() => _go(_Step.values[math.max(0, _step.index - 1)]);

  void _next() => _go(_Step.values[_step.index + 1]);

  /// Skip leaves the current step's answer unsaved.
  void _skip() => _step == _Step.habit ? unawaited(_finish()) : _next();

  Future<void> _continue() async {
    switch (_step) {
      case _Step.meet:
        break;
      case _Step.name:
        final name = _name.text.trim();
        if (name.isNotEmpty) {
          await _kv.writeString(StorageKeys.profileName, name);
        }
      case _Step.focus:
        await _kv.writeString(
          StorageKeys.focusAreas,
          DailyQuestsController.encodeFocusAreas(_focus),
        );
      case _Step.habit:
        await _finish(template: _template);
        return;
    }
    if (mounted) _next();
  }

  Future<void> _finish({HabitTemplate? template}) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      if (template != null) {
        try {
          await template.create(JustDi.get<HabitsController>(), l10n);
        } on Object {
          messenger?.showSnackBar(
            SnackBar(content: Text(l10n.onboardingHabitCreateError)),
          );
        }
      }
      await JustDi.getOrNull<DailyQuestsController>()?.load();
      await JustDi.get<AppSettings>().setOnboardingDone(true);
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  _TopBar(
                    step: _step.index,
                    total: _Step.values.length,
                    onBack: _step == _Step.meet ? null : _back,
                    onSkip: _finishing ? null : _skip,
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: animate
                          ? const Duration(milliseconds: 220)
                          : Duration.zero,
                      child: KeyedSubtree(
                        key: ValueKey(_step),
                        child: _page(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final t = context.tokens;
    final note = text.bodySmall!.copyWith(color: t.muted);

    switch (_step) {
      case _Step.meet:
        final settings = JustDi.getOrNull<AppSettings>();
        return _StepLayout(
          top: [
            const SizedBox(height: 16),
            _Bubble(
              child: settings == null
                  ? Text(l10n.onboardingMeetPip(AppSettings.defaultPipName))
                  : SignalBuilder<String>(
                      signal: settings.pipName,
                      builder: (context, name, _) =>
                          Text(l10n.onboardingMeetPip(name)),
                    ),
            ),
            const SizedBox(height: 16),
            const _PipGlow(expression: PipExpression.happy),
            const SizedBox(height: 16),
            const _PipFormLabel(),
          ],
          bottom: [_primary(l10n.onboardingContinue, _continue)],
        );
      case _Step.name:
        final question = l10n.onboardingNameQuestion;
        return _StepLayout(
          top: const [
            SizedBox(height: 16),
            _PipGlow(expression: PipExpression.thinking),
          ],
          bottom: [
            Text(question, style: text.titleSmall!.copyWith(color: t.text2)),
            const SizedBox(height: 12),
            Semantics(
              label: question,
              child: TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.givenName],
                maxLength: 40,
                decoration: InputDecoration(
                  hintText: l10n.onboardingNameHint,
                  counterText: '',
                ),
                onSubmitted: (_) => unawaited(_continue()),
              ),
            ),
            const SizedBox(height: 12),
            _primary(l10n.onboardingContinue, _continue),
            const SizedBox(height: 12),
            Text(
              l10n.onboardingNameNote,
              style: note,
              textAlign: TextAlign.center,
            ),
          ],
        );
      case _Step.focus:
        final name = _name.text.trim();
        return _StepLayout(
          top: [
            const SizedBox(height: 16),
            if (name.isNotEmpty) ...[
              _Bubble(child: Text(l10n.onboardingFocusGreeting(name))),
              const SizedBox(height: 12),
            ],
            const _PipGlow(expression: PipExpression.happy, size: 96),
          ],
          bottom: [
            Semantics(
              header: true,
              child: Text(
                l10n.onboardingFocusQuestion,
                style: text.titleMedium,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (area, label, icon) in [
                  (XpCategory.habits, l10n.navHabits, LifeCategory.habits.icon),
                  (XpCategory.health, l10n.navHealth, LifeCategory.health.icon),
                  (
                    XpCategory.finances,
                    l10n.navMoney,
                    LifeCategory.finances.icon,
                  ),
                  (XpCategory.custom, l10n.navQuests, LifeCategory.custom.icon),
                ])
                  AppChoiceChip(
                    label: label,
                    icon: icon,
                    selected: _focus.contains(area),
                    onSelected: () => setState(() {
                      if (!_focus.remove(area)) _focus.add(area);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.onboardingFocusNote, style: note),
            const SizedBox(height: 20),
            _primary(l10n.onboardingContinue, _continue),
          ],
        );
      case _Step.habit:
        final template = _template;
        return _StepLayout(
          top: [
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(l10n.onboardingHabitQuestion, style: text.titleLarge),
            ),
            const SizedBox(height: 6),
            Text(l10n.onboardingHabitNote, style: note),
            const SizedBox(height: 16),
            for (final item in HabitTemplate.values) ...[
              _TemplateTile(
                template: item,
                selected: template == item,
                onTap: () =>
                    setState(() => _template = _template == item ? null : item),
              ),
              const SizedBox(height: 8),
            ],
          ],
          bottom: [
            const SizedBox(height: 8),
            _primary(
              template == null
                  ? l10n.onboardingFinish
                  : l10n.onboardingHabitStart,
              _continue,
            ),
          ],
        );
    }
  }

  Widget _primary(String label, Future<void> Function() onPressed) =>
      FilledButton(
        onPressed: _finishing ? null : () => unawaited(onPressed()),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
        ),
        child: Text(label),
      );
}

/// Content at the top, actions at the bottom; scrolls when it does not fit.
class _StepLayout extends StatelessWidget {
  const _StepLayout({required this.top, required this.bottom});

  final List<Widget> top;
  final List<Widget> bottom;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, constraints.maxHeight),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: top,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: bottom,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back, the step dots and Skip.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.step,
    required this.total,
    required this.onBack,
    required this.onSkip,
  });

  final int step;
  final int total;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              tooltip: l10n.onboardingBack,
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded),
            )
          else
            const SizedBox(width: 8),
          const SizedBox(width: 4),
          Semantics(
            label: l10n.onboardingStep(step + 1, total),
            excludeSemantics: true,
            child: Row(
              children: [
                for (var i = 0; i < total; i++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      width: i == step ? 22 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == step ? t.mana : t.line,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(foregroundColor: t.muted),
            child: Text(l10n.onboardingSkip),
          ),
        ],
      ),
    );
  }
}

/// Pip's speech bubble, pointing down at Pip.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.line),
            ),
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
              child: child,
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -7),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: t.surface,
                border: Border(
                  right: BorderSide(color: t.line),
                  bottom: BorderSide(color: t.line),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The user's Pip on a soft glow.
class _PipGlow extends StatelessWidget {
  const _PipGlow({required this.expression, this.size = 128});

  final PipExpression expression;
  final double size;

  @override
  Widget build(BuildContext context) {
    final mana = context.tokens.mana;
    final glow = size * 1.56;
    return Center(
      child: Container(
        width: glow,
        height: glow,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [mana.withValues(alpha: 0.16), mana.withValues(alpha: 0)],
            stops: const [0, 0.7],
          ),
        ),
        alignment: Alignment.center,
        child: PipAvatar.me(expression: expression, size: size),
      ),
    );
  }
}

/// "E-rank · Sprout" for the user's current Pip.
class _PipFormLabel extends StatelessWidget {
  const _PipFormLabel();

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.getOrNull<XpEngine>();
    Widget label(int level) {
      final look = PipLook.forLevel(level);
      return Center(
        child: HudLabel(
          context.l10n.onboardingPipForm(
            look.rank.letter,
            look.form.label(context.l10n),
          ),
        ),
      );
    }

    if (xp == null) return label(1);
    return SignalBuilder<LevelProgress>(
      signal: xp.progress,
      builder: (context, progress, _) => label(progress.level),
    );
  }
}

/// One first-habit template, selectable.
class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final HabitTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: selected ? t.mana : t.line),
    );
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        button: true,
        inMutuallyExclusiveGroup: true,
        child: Material(
          color: selected ? Color.alphaBlend(t.manaTint, t.surface) : t.surface,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: t.areaHabits.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(template.icon, size: 18, color: t.areaHabits),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            template.name(l10n),
                            style: text.bodyMedium!.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.onboardingHabitMeta(
                              template.category.title,
                              template.targetMinutes,
                            ),
                            style: text.labelMedium!.copyWith(
                              fontWeight: FontWeight.w400,
                              color: t.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.check_circle_rounded, color: t.mana),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
