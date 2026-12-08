import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/area_buttons.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/pixel_stars.dart';
import '../../../shared/widgets/split_columns.dart';
import '../../pip/ui/pip_avatar.dart';
import '../data/quest.dart';
import '../state/custom_controller.dart';
import 'quest_templates.dart';
import 'quest_widgets.dart';

/// The Quests tab: the user's quests (big goals that level up through small
/// milestones), or Pip and a few starter quests while there are none.
class CustomScreen extends StatefulWidget {
  const CustomScreen({super.key});

  @override
  State<CustomScreen> createState() => _CustomScreenState();
}

class _CustomScreenState extends State<CustomScreen> {
  final CustomController _controller = JustDi.get<CustomController>();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SignalConsumer(
          signals: [
            _controller.activeQuests,
            _controller.archivedQuests,
            _controller.milestonesByQuest,
          ],
          builder: (context, _) {
            final active = _controller.activeQuests.value;
            final archived = _controller.archivedQuests.value;
            return LayoutBuilder(
              builder: (context, box) {
                const padding = EdgeInsets.fromLTRB(
                  20,
                  AppSpacing.md,
                  20,
                  AppSpacing.xxl,
                );
                // Wide windows: the quests two to a row.
                final wide = box.fitsTwoColumns(padding);
                List<Widget> cards(List<Quest> quests) => [
                  for (final quest in quests)
                    if (wide)
                      KeyedSubtree(
                        key: ValueKey(quest.uid),
                        child: _QuestCard(
                          controller: _controller,
                          quest: quest,
                        ),
                      )
                    else
                      Padding(
                        key: ValueKey(quest.uid),
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _QuestCard(
                          controller: _controller,
                          quest: quest,
                        ),
                      ),
                ];
                return ListView(
                  padding: box.centred(
                    padding,
                    wide ? AppLayout.wide : AppLayout.readable,
                  ),
                  children: [
                    PixelStars(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: _Header(showNewQuest: active.isNotEmpty),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (active.isEmpty)
                      const _EmptyState()
                    else if (wide) ...[
                      CardGrid(children: cards(active)),
                      const SizedBox(height: AppSpacing.sm),
                    ] else
                      ...cards(active),
                    if (archived.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      HudLabel(l10n.questsArchivedHeader),
                      const SizedBox(height: 10),
                      if (wide)
                        CardGrid(children: cards(archived))
                      else
                        ...cards(archived),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.showNewQuest});

  /// The empty state has its own create tile.
  final bool showNewQuest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, box) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HudLabel(l10n.questsHudLabel, color: context.tokens.areaQuests),
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.questsScreenTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
          if (showNewQuest) ...[
            const SizedBox(width: AppSpacing.md),
            // Flush right at its natural width; long translations shrink it
            // (up to 60% of the row) instead of overflowing.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
              child: FilledButton.icon(
                onPressed: () => context.push(Routes.questNew),
                style: AreaButtons.filled(context, context.tokens.areaQuests)
                    .copyWith(
                      minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsetsDirectional.only(start: 14, end: 18),
                      ),
                    ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(
                  l10n.questsNewQuestButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pip explains quests and offers three starter quests, then an invite to
/// make one's own.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final xp = JustDi.get<XpEngine>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SignalBuilder<LevelProgress>(
                signal: xp.progress,
                builder: (context, progress, _) => PipAvatar(
                  level: progress.level,
                  expression: PipExpression.thinking,
                  size: 96,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 30),
                  child: _SpeechBubble(text: l10n.questsPipIntro),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        HudLabel(l10n.questsStartWithHeader, color: t.areaQuests),
        const SizedBox(height: 10),
        for (final template in QuestTemplate.values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _TemplateTile(template: template),
          ),
        const _CreateOwnTile(),
      ],
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.line),
        // The small corner points at Pip.
        borderRadius: const BorderRadiusDirectional.only(
          topStart: Radius.circular(16),
          topEnd: Radius.circular(16),
          bottomEnd: Radius.circular(16),
          bottomStart: Radius.circular(4),
        ).resolve(Directionality.of(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(fontSize: 14, height: 1.5),
        ),
      ),
    );
  }
}

/// One tappable tile row: icon, title (and meta), chevron. A button for
/// screen readers, read as one node.
class _TileButton extends StatelessWidget {
  const _TileButton({
    required this.icon,
    required this.title,
    required this.onTap,
    this.meta,
    this.state = GameTileState.plain,
    this.accent,
  });

  final Widget icon;
  final String title;
  final String? meta;
  final VoidCallback onTap;
  final GameTileState state;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GameTile(
          state: state,
          accent: accent,
          onTap: onTap,
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
          child: Row(
            children: [
              icon,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.titleMedium!.copyWith(fontSize: 15),
                    ),
                    if (meta != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        meta!,
                        style: text.bodySmall!.copyWith(
                          fontSize: 12,
                          color: t.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.chevron_right_rounded, color: accent ?? t.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({required this.template});

  final QuestTemplate template;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _TileButton(
      icon: AreaIconTile(
        glyph: template.glyph,
        color: template.color(context.tokens),
      ),
      title: template.title(l10n),
      meta: l10n.questsTemplateMeta(
        QuestRules.maxLevel,
        template.milestones(l10n).length,
      ),
      onTap: () => context.push(template.editorLocation),
    );
  }
}

/// "Create your own quest": a dashed invite tile.
class _CreateOwnTile extends StatelessWidget {
  const _CreateOwnTile();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return _TileButton(
      state: GameTileState.invite,
      accent: t.areaQuests,
      icon: AreaIconTile(glyph: PixelGlyph.plus, color: t.areaQuests),
      title: context.l10n.questsCreateOwnButton,
      onTap: () => context.push(Routes.questNew),
    );
  }
}

/// A quest on the list: flag, title, "Lv 1/5 · 0/3 milestones" and the
/// milestones as segments. Lifted once it can level up; quieter once
/// completed or archived.
class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.controller, required this.quest});

  final CustomController controller;
  final Quest quest;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final total = controller.currentMilestones(quest).length;
    final done = controller.completedAtCurrentLevel(quest);
    final finished = quest.archived || quest.isCompleted;
    final accent = quest.archived ? t.muted : t.areaQuests;
    final String? ready;
    if (controller.canComplete(quest)) {
      ready = l10n.questsCardReadyToComplete;
    } else if (controller.canLevelUp(quest)) {
      ready = l10n.questsCardReadyToLevelUp;
    } else {
      ready = null;
    }

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GameTile(
          state: finished
              ? GameTileState.done
              : (ready != null ? GameTileState.active : GameTileState.plain),
          accent: t.areaQuests,
          onTap: () => context.push(Routes.quest(quest.uid)),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AreaIconTile(
                    glyph: quest.isCompleted
                        ? PixelGlyph.star
                        : PixelGlyph.flag,
                    color: accent,
                    dim: finished,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quest.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium!.copyWith(
                            fontSize: 15,
                            color: finished ? t.text2 : t.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.questsCardLevel(
                                quest.level,
                                QuestRules.maxLevel,
                              ),
                              style: context.textStyles.stat.copyWith(
                                fontSize: 12,
                                color: t.text2,
                              ),
                            ),
                            SizedBox.square(
                              dimension: 3,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: t.muted),
                              ),
                            ),
                            Text(
                              quest.isCompleted
                                  ? l10n.questsStatusCompleted
                                  : l10n.questsCardMilestones(done, total),
                              style: text.bodySmall!.copyWith(
                                fontSize: 12,
                                color: t.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(Icons.chevron_right_rounded, color: t.muted),
                ],
              ),
              if (quest.description.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  quest.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              QuestSegments(
                total: quest.isCompleted ? 1 : total,
                done: quest.isCompleted ? 1 : done,
                color: accent,
                semanticsLabel: quest.isCompleted
                    ? null
                    : l10n.questsMilestonesDoneSemantics(done, total),
              ),
              if (ready != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.arrow_upward_rounded,
                      size: 16,
                      color: t.areaQuests,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        ready,
                        style: text.labelMedium!.copyWith(color: t.areaQuests),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
