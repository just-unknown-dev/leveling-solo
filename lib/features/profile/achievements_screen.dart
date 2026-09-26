import 'package:flutter/material.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/game_tile.dart';
import '../../shared/widgets/hud_label.dart';
import '../../shared/widgets/pixel_stars.dart';
import '../../shared/widgets/status_panel.dart';
import '../../shared/widgets/xp_bar.dart';
import '../rewards/state/achievements_controller.dart';
import 'achievement_badge.dart';
import 'achievement_labels.dart';

/// Every achievement: earned ones in their tier colours with the date, locked
/// ones muted with their goal and progress. Earned badges that grant a title
/// can be worn as the profile title.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = JustDi.getOrNull<AchievementsController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.achTitle),
        flexibleSpace: const PixelStars(child: SizedBox.expand()),
      ),
      body: controller == null
          ? _AchievementsBody(view: AchievementsView.empty)
          : ListenableBuilder(
              listenable: Listenable.merge([
                controller.unlocked,
                controller.earnedIds,
                controller.selectedTitle,
                controller.facts,
              ]),
              builder: (context, _) => _AchievementsBody(
                view: AchievementsView.of(controller),
                controller: controller,
              ),
            ),
    );
  }
}

/// A snapshot of the achievements for display.
@immutable
class AchievementsView {
  const AchievementsView({
    required this.defs,
    required this.earned,
    required this.earnedOn,
    required this.selectedTitle,
    this.progress,
  });

  factory AchievementsView.of(AchievementsController controller) =>
      AchievementsView(
        defs: controller.catalog.defs,
        earned: controller.earnedIds.value,
        earnedOn: {
          for (final unlock in controller.unlocked.value)
            ?AchievementId.tryParse(unlock.ref): unlock.date,
        },
        selectedTitle: controller.selectedTitle.value,
        progress: controller.progressOf,
      );

  /// No achievements controller: everything locked, without progress.
  static final AchievementsView empty = AchievementsView(
    defs: AchievementCatalog.current.defs,
    earned: const {},
    earnedOn: const {},
    selectedTitle: null,
  );

  final List<AchievementDef> defs;
  final Set<AchievementId> earned;

  /// When each earned achievement was earned.
  final Map<AchievementId, LocalDate> earnedOn;
  final AchievementId? selectedTitle;

  /// Progress of a definition toward its target, when known.
  final int Function(AchievementDef def)? progress;

  bool isEarned(AchievementId id) =>
      earned.contains(id) || earnedOn.containsKey(id);

  int get earnedCount => defs.where((d) => isEarned(d.id)).length;
}

class _AchievementsBody extends StatelessWidget {
  const _AchievementsBody({required this.view, this.controller});

  final AchievementsView view;
  final AchievementsController? controller;

  @override
  Widget build(BuildContext context) {
    final defs = view.defs;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(0.0, 760.0);
        final columns = width >= 600 ? 3 : 2;
        final rows = <List<AchievementDef>>[
          for (var i = 0; i < defs.length; i += columns)
            defs.sublist(i, (i + columns).clamp(0, defs.length)),
        ];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _Summary(view: view),
                const SizedBox(height: AppSpacing.lg),
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var c = 0; c < columns; c++) ...[
                            if (c > 0) const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: c < row.length
                                  ? _AchievementTile(
                                      def: row[c],
                                      view: view,
                                      controller: controller,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.view});

  final AchievementsView view;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final total = view.defs.length;
    final earned = view.earnedCount;
    final title = view.selectedTitle;
    return StatusPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HudLabel(l10n.profileBadges, color: t.mana),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.achEarnedCount(earned, total), style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          XpBar(
            fraction: total == 0 ? 0 : earned / total,
            color: t.reward,
            // One block per badge while they fit.
            segments: total <= 24 ? total : 12,
            semanticsLabel: l10n.achEarnedCount(earned, total),
          ),
          const SizedBox(height: AppSpacing.md),
          if (title != null) ...[
            Text(
              l10n.achCurrentTitle(title.titleLabel),
              style: text.labelLarge!.copyWith(color: t.reward),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(
            l10n.achTitleHint,
            style: text.bodySmall!.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.def,
    required this.view,
    required this.controller,
  });

  final AchievementDef def;
  final AchievementsView view;
  final AchievementsController? controller;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final earned = view.isEarned(def.id);
    final wearing = view.selectedTitle == def.id;
    final colors = def.tier.colorsIn(t);
    final titleLabel = def.titleLabel;
    // Worn: the active tile; locked: a step quieter.
    final state = wearing
        ? GameTileState.active
        : earned
        ? GameTileState.plain
        : GameTileState.done;
    return MergeSemantics(
      child: GameTile(
        state: state,
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: () => _showDetails(context, def, view, controller),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AchievementBadge(
                  def: def,
                  earned: earned,
                  ring: _tileFill(t, state),
                ),
                const Spacer(),
                if (wearing)
                  Icon(
                    Icons.check_circle_rounded,
                    color: t.mana,
                    size: 22,
                    semanticLabel: l10n.achWearing,
                  )
                else if (!earned)
                  Icon(
                    Icons.lock_outline_rounded,
                    color: t.muted,
                    size: 18,
                    semanticLabel: l10n.achLocked,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              def.label,
              style: text.titleSmall!.copyWith(
                color: earned ? t.text : t.text2,
              ),
            ),
            Text(
              def.tier.label,
              style: text.labelSmall!.copyWith(
                color: earned ? colors.letter : t.muted,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              def.description,
              style: text.bodySmall!.copyWith(
                color: earned ? t.text2 : t.muted,
              ),
            ),
            if (titleLabel != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.achUnlocksTitle(titleLabel),
                style: text.labelSmall!.copyWith(
                  color: earned ? t.reward : t.muted,
                ),
              ),
            ],
            const Spacer(),
            const SizedBox(height: AppSpacing.sm),
            _Footer(def: def, view: view),
          ],
        ),
      ),
    );
  }

  /// The fill [GameTile] paints for [state], so a rank gem's letter tab
  /// sits in a matching ring.
  static Color _tileFill(AppTokens t, GameTileState state) => switch (state) {
    GameTileState.done => Color.lerp(t.surface, t.bg, 0.45)!,
    GameTileState.active => Color.lerp(t.surface, t.raised, 0.6)!,
    GameTileState.plain || GameTileState.invite => t.surface,
  };
}

/// The earned date, or the progress toward the target.
class _Footer extends StatelessWidget {
  const _Footer({required this.def, required this.view, this.center = false});

  final AchievementDef def;
  final AchievementsView view;

  /// Centre the text (in the details sheet).
  final bool center;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final small = Theme.of(
      context,
    ).textTheme.labelSmall!.copyWith(color: t.muted);
    if (view.isEarned(def.id)) {
      final date = view.earnedOn[def.id];
      return date == null
          ? const SizedBox.shrink()
          : Text(
              l10n.achEarnedOn(date.toDateTime()),
              textAlign: center ? TextAlign.center : null,
              style: small,
            );
    }
    final progressOf = view.progress;
    if (progressOf == null || def.target <= 1) return const SizedBox.shrink();
    final value = progressOf(def);
    final target = def.target;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        XpBar(
          fraction: value / target,
          height: 4,
          color: t.muted,
          segments: target <= 10 ? target : 10,
          semanticsLabel: def.label,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.sharedValueOfTarget('$value', '$target'),
          textAlign: center ? TextAlign.center : null,
          style: context.textStyles.stat.copyWith(fontSize: 12, color: t.muted),
        ),
      ],
    );
  }
}

Future<void> _showDetails(
  BuildContext context,
  AchievementDef def,
  AchievementsView view,
  AchievementsController? controller,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final earned = view.isEarned(def.id);
  final wearing = view.selectedTitle == def.id;
  final canWear = earned && def.grantsTitle && controller != null;

  final choice = await showModalBottomSheet<_TitleChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final t = context.tokens;
      final l10n = context.l10n;
      final text = Theme.of(context).textTheme;
      final titleLabel = def.titleLabel;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: AchievementBadge(def: def, earned: earned, size: 64),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                def.label,
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
              Text(
                def.tier.label,
                textAlign: TextAlign.center,
                style: text.labelMedium!.copyWith(
                  color: earned ? def.tier.colorsIn(t).letter : t.muted,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                def.description,
                textAlign: TextAlign.center,
                style: text.bodyMedium!.copyWith(color: t.text2),
              ),
              if (titleLabel != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.achUnlocksTitle(titleLabel),
                  textAlign: TextAlign.center,
                  style: text.labelLarge!.copyWith(
                    color: earned ? t.reward : t.muted,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              _Footer(def: def, view: view, center: true),
              if (canWear) ...[
                const SizedBox(height: AppSpacing.lg),
                if (wearing)
                  OutlinedButton(
                    onPressed: () =>
                        Navigator.of(context).pop(_TitleChoice.remove),
                    child: Text(l10n.achRemoveTitle),
                  )
                else
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(context).pop(_TitleChoice.wear),
                    child: Text(l10n.achUseTitle),
                  ),
              ],
            ],
          ),
        ),
      );
    },
  );
  if (choice == null || controller == null) return;
  final ok = await controller.setTitle(
    choice == _TitleChoice.wear ? def.id : null,
  );
  if (!ok) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          choice == _TitleChoice.wear
              ? L10n.current.achTitleSet(def.id.titleLabel)
              : L10n.current.achTitleCleared,
        ),
      ),
    );
}

enum _TitleChoice { wear, remove }
