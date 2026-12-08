import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_layout.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/leveling/xp_engine.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/app_choice_chip.dart';
import '../../shared/widgets/game_tile.dart';
import '../../shared/widgets/hud_label.dart';
import '../../shared/widgets/pixel_stars.dart';
import '../../shared/widgets/readable_list_view.dart';
import '../games/widgets/game_widgets.dart';
import '../rewards/state/rewards_controller.dart';
import 'shop_item_sheet.dart';
import 'shop_labels.dart';
import 'shop_widgets.dart';

/// The mote shop: accessories Pip wears and decorations for Pip's grove.
///
/// Motes are cosmetic only; nothing here touches XP.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final RewardsController _rewards = JustDi.get<RewardsController>();
  final XpEngine _xp = JustDi.get<XpEngine>();
  ShopItemKind _kind = ShopItemKind.accessory;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.grove);
    }
  }

  void _open(ShopItem item) =>
      showShopItemSheet(context, item: item, rewards: _rewards, xp: _xp);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: SignalConsumer(
          signals: [
            _rewards.balance,
            _rewards.equipped,
            _rewards.hiddenDecorations,
            _rewards.unfunded,
            _xp.progress,
          ],
          builder: (context, _) {
            final items = [
              for (final item in _rewards.catalog.items)
                if (item.kind == _kind) item,
            ];
            final unfunded = [
              for (final purchase in _rewards.unfunded.value)
                ?ShopItemId.tryParse(purchase.itemId),
            ];
            return ReadableListView(
              maxWidth: AppLayout.wide,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                // A faint sky over the header and tabs.
                PixelStars(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(balance: _rewards.motes, onBack: _back),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            AppChoiceChip(
                              label: l10n.shopTabAccessories,
                              icon: Icons.checkroom_rounded,
                              selected: _kind == ShopItemKind.accessory,
                              onSelected: () => setState(
                                () => _kind = ShopItemKind.accessory,
                              ),
                            ),
                            AppChoiceChip(
                              label: l10n.shopTabDecorations,
                              icon: Icons.park_outlined,
                              selected: _kind == ShopItemKind.decoration,
                              onSelected: () => setState(
                                () => _kind = ShopItemKind.decoration,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (unfunded.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  _UnfundedNotice(items: unfunded),
                ],
                const SizedBox(height: AppSpacing.md),
                _ItemGrid(
                  items: items,
                  rewards: _rewards,
                  xp: _xp,
                  onTap: _open,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.shopHint,
                  style: Theme.of(context).textTheme.bodySmall!
                      .copyWith(color: t.muted),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.balance, required this.onBack});

  final int balance;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Row(
      children: [
        ShopRoundButton(
          icon: Icons.chevron_left_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HudLabel(l10n.shopScreenLabel),
              const SizedBox(height: 2),
              Text(
                l10n.shopTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        // Opaque, so no star shows through the tint.
        MotesChip(
          count: balance,
          background: Color.alphaBlend(t.reward.withValues(alpha: 0.10), t.bg),
        ),
      ],
    );
  }
}

/// A gentle note about purchases made on another device that the motes
/// could not cover yet.
class _UnfundedNotice extends StatelessWidget {
  const _UnfundedNotice({required this.items});

  final List<ShopItemId> items;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final names = [for (final id in items) shopItemName(l10n, id)].join(', ');
    return GameTile(
      state: GameTileState.active,
      accent: t.mana,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.hourglass_empty_rounded, size: 20, color: t.mana),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.shopUnfundedTitle, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(l10n.shopUnfundedBody(names), style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemGrid extends StatelessWidget {
  const _ItemGrid({
    required this.items,
    required this.rewards,
    required this.xp,
    required this.onTap,
  });

  final List<ShopItem> items;
  final RewardsController rewards;
  final XpEngine xp;
  final void Function(ShopItem item) onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 840
            ? 4
            : constraints.maxWidth >= 560
            ? 3
            : 2;
        final rows = <Widget>[];
        for (var start = 0; start < items.length; start += columns) {
          if (start > 0) rows.add(const SizedBox(height: AppSpacing.sm));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start; i < start + columns; i++) ...[
                    if (i > start) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: i < items.length
                          ? _ItemCard(
                              item: items[i],
                              status: shopItemStatus(rewards, items[i]),
                              motesShort: items[i].price - rewards.motes,
                              xp: xp,
                              onTap: () => onTap(items[i]),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.status,
    required this.motesShort,
    required this.xp,
    required this.onTap,
  });

  final ShopItem item;
  final ShopItemStatus status;

  /// Motes still needed (when [status] is [ShopItemStatus.tooExpensive]).
  final int motesShort;
  final XpEngine xp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final muted = status == ShopItemStatus.locked;
    // Owned: an active tile; out of reach or hidden: a step quieter.
    final state = switch (status) {
      ShopItemStatus.wearing ||
      ShopItemStatus.owned ||
      ShopItemStatus.inGrove => GameTileState.active,
      ShopItemStatus.locked || ShopItemStatus.hidden => GameTileState.done,
      ShopItemStatus.waiting ||
      ShopItemStatus.affordable ||
      ShopItemStatus.tooExpensive => GameTileState.plain,
    };
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GameTile(
          state: state,
          accent: t.mana,
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 88,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: t.raised,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Opacity(
                  opacity: muted ? 0.55 : 1,
                  child: ExcludeSemantics(
                    child: ShopItemPreview(item: item, xp: xp),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                shopItemName(l10n, item.id),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
              const Spacer(),
              const SizedBox(height: 6),
              _StatusLine(status: status, item: item, motesShort: motesShort),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.status,
    required this.item,
    required this.motesShort,
  });

  final ShopItemStatus status;
  final ShopItem item;
  final int motesShort;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.labelMedium!;
    Widget tagged(IconData icon, String label, Color color) => Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(label, style: style.copyWith(color: color)),
        ),
      ],
    );
    return switch (status) {
      ShopItemStatus.wearing => tagged(
        Icons.check_rounded,
        l10n.shopStateWearing,
        t.mana,
      ),
      ShopItemStatus.owned => tagged(
        Icons.check_rounded,
        l10n.shopStateOwned,
        t.positive,
      ),
      ShopItemStatus.inGrove => tagged(
        Icons.park_outlined,
        l10n.shopStateInGrove,
        t.positive,
      ),
      ShopItemStatus.hidden => tagged(
        Icons.visibility_off_outlined,
        l10n.shopStateHidden,
        t.muted,
      ),
      ShopItemStatus.waiting => tagged(
        Icons.hourglass_empty_rounded,
        l10n.shopStateWaiting,
        t.muted,
      ),
      ShopItemStatus.locked => tagged(
        Icons.lock_outline_rounded,
        l10n.shopStateLocked(item.minRank.letter),
        t.muted,
      ),
      ShopItemStatus.affordable => MoteAmount(amount: item.price),
      ShopItemStatus.tooExpensive => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MoteAmount(amount: item.price),
          const SizedBox(height: 2),
          Text(
            l10n.shopStateNeedMore(motesShort),
            style: style.copyWith(color: t.muted, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    };
  }
}
