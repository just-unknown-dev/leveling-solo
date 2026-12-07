import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_database/ui.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:just_storage/ui.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/data/database/app_database.dart';
import '../../core/data/storage/kv_service.dart';
import '../../core/env/app_env.dart';
import '../../core/leveling/life_category.dart';
import '../../core/leveling/xp_engine.dart';
import '../../core/settings/app_settings.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/attribute_row.dart';
import '../../shared/widgets/game_tile.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/hud_label.dart';
import '../../shared/widgets/pixel_art.dart';
import '../../shared/widgets/pixel_stars.dart';
import '../../shared/widgets/rank_badge.dart';
import '../../shared/widgets/status_panel.dart';
import '../../shared/widgets/xp_bar.dart';
import '../auth/auth_controller.dart';
import '../games/widgets/game_widgets.dart' show MotesPill;
import '../pip/ui/character_portrait.dart';
import '../rewards/state/achievements_controller.dart';
import '../rewards/state/rewards_controller.dart';
import 'achievement_badge.dart';
import 'achievement_labels.dart';
import 'link_tile.dart';

/// Profile: the character card (Pip, rank gem, name, title, level and XP),
/// XP by area, recent badges and links to the shop, settings, account and
/// privacy.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// How many recent badges the profile shows.
  static const int recentBadges = 6;

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.get<XpEngine>();
    final auth = JustDi.get<AuthController>();
    final achievements = JustDi.getOrNull<AchievementsController>();
    final rewards = JustDi.getOrNull<RewardsController>();

    // Admin tools never ship in release builds; elsewhere they need debug mode
    // or a non-prod environment.
    final showAdminTools = !kReleaseMode && (kDebugMode || !AppEnv.isProd);
    final t = context.tokens;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        flexibleSpace: const PixelStars(child: SizedBox.expand()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _StatusHeader(
                xp: xp,
                auth: auth,
                achievements: achievements,
                rewards: rewards,
              ),
              const SizedBox(height: AppSpacing.xl),
              HudLabel(l10n.profileXpByArea),
              const SizedBox(height: AppSpacing.sm),
              _AreaXp(xp: xp),
              if (achievements != null) ...[
                const SizedBox(height: AppSpacing.xl),
                _Badges(controller: achievements),
              ],
              const SizedBox(height: AppSpacing.xl),
              LinkTile(
                icon: Icons.storefront_rounded,
                color: t.reward,
                title: l10n.profileShop,
                subtitle: l10n.profileShopSubtitle,
                onTap: () => context.push(Routes.shop),
              ),
              const SizedBox(height: AppSpacing.sm),
              LinkTile(
                icon: Icons.settings_rounded,
                title: l10n.settingsTitle,
                subtitle: l10n.settingsSubtitle,
                onTap: () => context.push(Routes.settings),
              ),
              const SizedBox(height: AppSpacing.sm),
              LinkTile(
                icon: Icons.manage_accounts_rounded,
                title: l10n.accountTitle,
                subtitle: auth.hasAccount
                    ? l10n.profileAccountSubtitleSignedIn
                    : l10n.profileAccountSubtitleGuest,
                onTap: () => context.push(Routes.account),
              ),
              const SizedBox(height: AppSpacing.sm),
              LinkTile(
                icon: Icons.privacy_tip_outlined,
                title: l10n.privacyTitle,
                onTap: () => context.push(Routes.privacy),
              ),
              if (showAdminTools) ...[
                const SizedBox(height: AppSpacing.xl),
                const _AdminTools(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The rank's text colour: the gem's accent, lifted toward its letter colour
/// in Night so it stays readable at small sizes.
Color _rankTextColor(AppTokens t, PlayerRank rank) {
  final gem = t.gem(rank);
  return t.isNight ? Color.lerp(gem.stroke, gem.letter, 0.4)! : gem.letter;
}

/// [full] with its leading [part] in [highlight]; plain when [full] does
/// not start with [part] (another language's word order).
List<TextSpan> _leading(String full, String part, TextStyle highlight) =>
    part.isNotEmpty && full.startsWith(part)
    ? [
        TextSpan(text: part, style: highlight),
        TextSpan(text: full.substring(part.length)),
      ]
    : [TextSpan(text: full)];

/// The character card: Pip's portrait, the rank gem, name, worn title,
/// level and rank, the XP bar and the motes.
class _StatusHeader extends StatelessWidget {
  const _StatusHeader({
    required this.xp,
    required this.auth,
    required this.achievements,
    required this.rewards,
  });

  final XpEngine xp;
  final AuthController auth;
  final AchievementsController? achievements;
  final RewardsController? rewards;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        xp.progress,
        auth.currentUser,
        ?achievements?.selectedTitle,
        ?rewards?.balance,
      ]),
      builder: (context, _) {
        final t = context.tokens;
        final l10n = context.l10n;
        final text = Theme.of(context).textTheme;
        final styles = context.textStyles;
        final rewards = this.rewards;
        final progress = xp.progress.value;
        final level = progress.level;
        final rank = PlayerRank.forLevel(level);
        final title = achievements?.selectedTitle.value;
        final name = auth.currentUser.value?.label ?? l10n.profileDefaultName;
        final small = styles.stat.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: t.muted,
        );
        final numbers = NumberFormat.decimalPattern(l10n.localeName);

        return StatusPanel(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Expanded(
                      child: HudLabel(l10n.profileStatus, color: t.mana),
                    ),
                    if (rewards != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: MotesPill(
                            count: rewards.balance.value.balance,
                            onTap: () => context.push(Routes.grove),
                            hint: l10n.pipNoticeHint(
                              JustDi.getOrNull<AppSettings>()?.pipName.value ??
                                  AppSettings.defaultPipName,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const CharacterPortrait(expression: PipExpression.happy),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            ExcludeSemantics(
                              child: RankGem(rank: rank, size: 48),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.titleMedium,
                                  ),
                                  if (title != null)
                                    Text(
                                      title.titleLabel,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.labelMedium!.copyWith(
                                        color: t.reward,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text.rich(
                          TextSpan(
                            style: text.bodySmall!.copyWith(color: t.text2),
                            children: [
                              TextSpan(
                                text: l10n.profileLevelLabel.toUpperCase(),
                                semanticsLabel: l10n.profileLevelLabel,
                                style: styles.hud,
                              ),
                              const TextSpan(text: ' '),
                              TextSpan(
                                text: '$level',
                                style: styles.stat.copyWith(fontSize: 15),
                              ),
                              TextSpan(
                                text: ' · ',
                                style: TextStyle(color: t.muted),
                              ),
                              ..._leading(
                                l10n.rankBadgeLabel(rank.letter, rank.title),
                                l10n.appRankGemLabel(rank.letter),
                                TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _rankTextColor(t, rank),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        XpBar(
                          fraction: progress.fraction,
                          segments: 10,
                          semanticsLabel: l10n.profileXpProgress(
                            progress.xpIntoLevel,
                            progress.xpForNextLevel,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: AppSpacing.md,
                          runSpacing: 2,
                          children: [
                            Text.rich(
                              TextSpan(
                                style: small,
                                children: _leading(
                                  l10n.profileXpProgress(
                                    progress.xpIntoLevel,
                                    progress.xpForNextLevel,
                                  ),
                                  numbers.format(progress.xpIntoLevel),
                                  TextStyle(color: t.mana),
                                ),
                              ),
                            ),
                            Text(
                              l10n.profileXpToNext(
                                progress.xpRemaining,
                                level + 1,
                              ),
                              style: small,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// XP earned in each life area, as attribute rows relative to the strongest
/// area.
class _AreaXp extends StatelessWidget {
  const _AreaXp({required this.xp});

  final XpEngine xp;

  static const List<LifeCategory> _order = [
    LifeCategory.habits,
    LifeCategory.health,
    LifeCategory.finances,
    LifeCategory.custom,
  ];

  @override
  Widget build(BuildContext context) {
    return SignalBuilder<Map<String, int>>(
      signal: xp.categoryXp,
      builder: (context, _, _) {
        final t = context.tokens;
        final l10n = context.l10n;
        final values = {for (final c in _order) c: xp.xpForCategory(c)};
        final top = values.values.fold(1, (a, b) => a > b ? a : b);
        return GameTile(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, category) in _order.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                // One node per area, not one for the whole tile.
                Semantics(
                  container: true,
                  child: AttributeRow(
                    glyph: category.glyph,
                    color: category.colorIn(t),
                    label: category.title,
                    value: l10n.commonXp(values[category]!),
                    fraction: values[category]! / top,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Earned count and the most recent badges, linking to all achievements.
class _Badges extends StatelessWidget {
  const _Badges({required this.controller});

  final AchievementsController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller.unlocked, controller.earnedIds]),
      builder: (context, _) {
        final t = context.tokens;
        final l10n = context.l10n;
        final text = Theme.of(context).textTheme;
        final catalog = controller.catalog;
        final earned = catalog.defs
            .where((d) => controller.earnedIds.value.contains(d.id))
            .length;
        final unlocks = [...controller.unlocked.value]
          ..sort((a, b) {
            final byDate = b.date.key.compareTo(a.date.key);
            return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
          });
        final recent = [for (final unlock in unlocks) ?catalog.byId(unlock.ref)]
            .take(ProfileScreen.recentBadges)
            .toList();
        void open() => context.push(Routes.achievements);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      HudLabel(l10n.profileBadges),
                      Text(
                        l10n.profileBadgesCount(earned, catalog.defs.length),
                        style: context.textStyles.stat.copyWith(
                          fontSize: 12,
                          color: t.reward,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: open,
                      child: Text(
                        l10n.profileBadgesSeeAll,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (recent.isEmpty)
              GameTile(
                state: GameTileState.invite,
                accent: t.reward,
                onTap: open,
                padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 8),
                child: Row(
                  children: [
                    AreaIconTile(glyph: PixelGlyph.star, color: t.reward),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        l10n.profileBadgesEmpty,
                        style: text.bodyMedium!.copyWith(color: t.text2),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Icon(Icons.chevron_right_rounded, color: t.reward),
                  ],
                ),
              )
            else
              GameTile(
                onTap: open,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 480 ? 6 : 3;
                    const gap = AppSpacing.sm;
                    final width =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: AppSpacing.md,
                      children: [
                        for (final def in recent)
                          SizedBox(
                            width: width,
                            child: Column(
                              children: [
                                AchievementBadge(def: def, earned: true),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  def.label,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.labelSmall!.copyWith(
                                    color: t.text2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Debug-only consoles for local storage and the database (not translated:
/// never shown in release builds).
class _AdminTools extends StatelessWidget {
  const _AdminTools();

  @override
  Widget build(BuildContext context) {
    final storage = JustDi.get<KvService>().storage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HudLabel('Admin tools'),
        const SizedBox(height: AppSpacing.sm),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => JustStorageAdminScreen(
                        title: 'leveling_solo Storage',
                        // Null (in-memory settings): the default stores.
                        stores: storage == null
                            ? null
                            : [
                                StorageAdminStore(
                                  'Settings',
                                  storage,
                                  description: 'KvService: the app settings',
                                ),
                              ],
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.storage_rounded),
                label: const Text('Open just_storage Admin Console'),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _DatabaseConsole(
                        database: JustDi.get<AppDatabase>().db.name,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.dns_rounded),
                label: const Text('Open just_database Admin Console'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// just_database's workbench opened on the app's [database] (the app's
/// open instance is shared, not reopened).
class _DatabaseConsole extends StatefulWidget {
  const _DatabaseConsole({required this.database});

  final String database;

  @override
  State<_DatabaseConsole> createState() => _DatabaseConsoleState();
}

class _DatabaseConsoleState extends State<_DatabaseConsole> {
  final JustDatabaseAdminController _controller = JustDatabaseAdminController();

  @override
  void initState() {
    super.initState();
    unawaited(_controller.selectDatabase(widget.database));
  }

  @override
  void dispose() {
    // Closes only what the workbench opened itself.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => JustDatabaseAdminScreen(
    controller: _controller,
    title: 'leveling_solo Database',
  );
}
