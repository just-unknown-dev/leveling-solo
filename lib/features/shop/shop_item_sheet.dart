import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/game/haptics_service.dart';
import '../../core/game/sfx_service.dart';
import '../../core/leveling/xp_engine.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../rewards/state/rewards_controller.dart';
import 'shop_labels.dart';
import 'shop_widgets.dart';

/// Opens the sheet for [item]: a bigger preview, what it is, and buying,
/// wearing or placing it.
Future<void> showShopItemSheet(
  BuildContext context, {
  required ShopItem item,
  required RewardsController rewards,
  required XpEngine xp,
}) {
  final t = context.tokens;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: t.surface,
    builder: (_) => ShopItemSheet(item: item, rewards: rewards, xp: xp),
  );
}

/// The message a purchase result shows (null for [PurchaseResult.ok]).
String? purchaseFailureMessage(
  AppLocalizations l10n,
  PurchaseResult result,
  ShopItem item,
) => switch (result) {
  PurchaseResult.ok => null,
  PurchaseResult.notEnough => l10n.shopResultNotEnough,
  PurchaseResult.rankLocked => l10n.shopResultRankLocked(item.minRank.letter),
  PurchaseResult.alreadyOwned => l10n.shopResultAlreadyOwned,
  PurchaseResult.unknownItem => l10n.shopResultUnknown,
};

class ShopItemSheet extends StatefulWidget {
  const ShopItemSheet({
    super.key,
    required this.item,
    required this.rewards,
    required this.xp,
  });

  final ShopItem item;
  final RewardsController rewards;
  final XpEngine xp;

  @override
  State<ShopItemSheet> createState() => _ShopItemSheetState();
}

class _ShopItemSheetState extends State<ShopItemSheet> {
  bool _busy = false;

  /// Why the last purchase failed.
  String? _message;

  ShopItem get _item => widget.item;
  RewardsController get _rewards => widget.rewards;

  Future<void> _buy() async {
    final l10n = context.l10n;
    final name = shopItemName(l10n, _item.id);
    final confirmed = await confirmDialog(
      context,
      title: l10n.shopBuyConfirmTitle(name),
      body: l10n.shopBuyConfirmBody(_item.price, _rewards.motes - _item.price),
      confirmLabel: l10n.shopBuyConfirm,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    final result = await _rewards.purchase(_item.id);
    if (!mounted) return;
    if (result == PurchaseResult.ok) {
      unawaited(JustDi.getOrNull<SfxService>()?.play(Sfx.purchase));
      JustDi.getOrNull<HapticsService>()?.medium();
      final messenger = ScaffoldMessenger.maybeOf(context);
      Navigator.of(context).pop();
      messenger?.showSnackBar(SnackBar(content: Text(l10n.shopResultOk(name))));
      return;
    }
    setState(() {
      _busy = false;
      _message = purchaseFailureMessage(l10n, result, _item);
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    JustDi.getOrNull<HapticsService>()?.selection();
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignalConsumer(
      signals: [
        _rewards.balance,
        _rewards.equipped,
        _rewards.hiddenDecorations,
        _rewards.unfunded,
        widget.xp.progress,
      ],
      builder: (context, _) => _content(context),
    );
  }

  Widget _content(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final status = shopItemStatus(_rewards, _item);
    final slot = _item.slot;
    final name = shopItemName(l10n, _item.id);

    final hints = <String>[
      if (status == ShopItemStatus.locked)
        l10n.shopLockedHint(_item.minRank.letter, _item.minRank.minLevel),
      if (status == ShopItemStatus.tooExpensive)
        l10n.shopNotEnoughHint(_rewards.motes),
      if (status == ShopItemStatus.waiting) l10n.shopWaitingHint(_item.price),
      if (status == ShopItemStatus.owned && slot != null)
        if (_rewards.equipped.value[slot] case final other?)
          l10n.shopWearReplaces(shopItemName(l10n, other)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 160,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.raised,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: ShopItemPreview(item: _item, xp: widget.xp, size: 128),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(name, style: text.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            shopItemDescription(l10n, _item.id),
            style: text.bodyMedium!.copyWith(color: t.text2),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                _item.kind == ShopItemKind.accessory
                    ? Icons.checkroom_rounded
                    : Icons.park_outlined,
                size: 16,
                color: t.muted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  slot != null
                      ? shopSlotLabel(l10n, slot)
                      : l10n.shopDecorationNote,
                  style: text.bodySmall!.copyWith(color: t.muted),
                ),
              ),
              if (!status.isOwned) MoteAmount(amount: _item.price),
            ],
          ),
          for (final hint in hints) ...[
            const SizedBox(height: AppSpacing.md),
            Text(hint, style: text.bodySmall),
          ],
          if (_message case final message?) ...[
            const SizedBox(height: AppSpacing.md),
            Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: t.danger),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      message,
                      style: text.bodySmall!.copyWith(color: t.danger),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          ..._actions(context, status),
        ],
      ),
    );
  }

  List<Widget> _actions(BuildContext context, ShopItemStatus status) {
    final l10n = context.l10n;
    final slot = _item.slot;
    const size = Size.fromHeight(48);
    final filled = FilledButton.styleFrom(minimumSize: size);
    final outlined = OutlinedButton.styleFrom(minimumSize: size);
    VoidCallback? unlessBusy(VoidCallback action) => _busy ? null : action;

    return switch (status) {
      ShopItemStatus.affordable => [
        FilledButton(
          style: filled,
          onPressed: unlessBusy(_buy),
          child: Text(l10n.shopBuyButton(_item.price)),
        ),
      ],
      ShopItemStatus.tooExpensive => [
        FilledButton(
          style: filled,
          onPressed: null,
          child: Text(l10n.shopBuyButton(_item.price)),
        ),
      ],
      ShopItemStatus.locked => [
        FilledButton.icon(
          style: filled,
          onPressed: null,
          icon: const Icon(Icons.lock_outline_rounded, size: 18),
          label: Text(l10n.shopLockedButton),
        ),
      ],
      ShopItemStatus.waiting => [
        FilledButton(
          style: filled,
          onPressed: null,
          child: Text(l10n.shopStateWaiting),
        ),
      ],
      ShopItemStatus.owned => [
        FilledButton(
          style: filled,
          onPressed: unlessBusy(
            () => _run(() async {
              await _rewards.equip(_item.id);
            }),
          ),
          child: Text(l10n.shopWear),
        ),
      ],
      ShopItemStatus.wearing => [
        OutlinedButton(
          style: outlined,
          onPressed: slot == null
              ? null
              : unlessBusy(() => _run(() => _rewards.unequip(slot))),
          child: Text(l10n.shopTakeOff),
        ),
      ],
      ShopItemStatus.hidden => [
        FilledButton(
          style: filled,
          onPressed: unlessBusy(
            () => _run(() => _rewards.setDecorationHidden(_item.id, false)),
          ),
          child: Text(l10n.shopShowInGrove),
        ),
      ],
      ShopItemStatus.inGrove => [
        OutlinedButton(
          style: outlined,
          onPressed: unlessBusy(
            () => _run(() => _rewards.setDecorationHidden(_item.id, true)),
          ),
          child: Text(l10n.shopHideFromGrove),
        ),
      ],
    };
  }
}
