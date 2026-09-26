import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/leveling/xp_engine.dart';
import '../../l10n/l10n.dart';
import '../grove/art/decoration_sprite.dart';
import '../pip/ui/pip_avatar.dart';
import '../rewards/state/rewards_controller.dart';
import 'shop_labels.dart';

/// Where an item stands for the player.
enum ShopItemStatus {
  /// An owned accessory Pip is wearing.
  wearing,

  /// An owned accessory Pip is not wearing.
  owned,

  /// An owned decoration shown in the grove.
  inGrove,

  /// An owned decoration hidden from the grove.
  hidden,

  /// Bought on another device, waiting for enough motes.
  waiting,

  /// The player's rank is too low.
  locked,

  /// For sale and affordable.
  affordable,

  /// For sale, but more motes are needed.
  tooExpensive;

  bool get isOwned =>
      this == wearing || this == owned || this == inGrove || this == hidden;
}

/// The status of [item] from the rewards state.
ShopItemStatus shopItemStatus(RewardsController rewards, ShopItem item) {
  final id = item.id;
  if (rewards.owns(id)) {
    if (item.kind == ShopItemKind.accessory) {
      return rewards.equipped.value[item.slot] == id
          ? ShopItemStatus.wearing
          : ShopItemStatus.owned;
    }
    return rewards.hiddenDecorations.value.contains(id)
        ? ShopItemStatus.hidden
        : ShopItemStatus.inGrove;
  }
  if (rewards.isUnfunded(id)) return ShopItemStatus.waiting;
  if (!item.availableAt(rewards.rank)) return ShopItemStatus.locked;
  return rewards.motes >= item.price
      ? ShopItemStatus.affordable
      : ShopItemStatus.tooExpensive;
}

/// The mote symbol: a small gold diamond.
class MoteDiamond extends StatelessWidget {
  const MoteDiamond({super.key, this.size = 12, this.color});

  final double size;

  /// Defaults to the reward colour.
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _DiamondPainter(color ?? context.tokens.reward),
    ),
  );
}

class _DiamondPainter extends CustomPainter {
  const _DiamondPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w / 2, h)
      ..lineTo(0, h / 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DiamondPainter oldDelegate) => oldDelegate.color != color;
}

/// A mote amount: the diamond and the number in the reward colour.
class MoteAmount extends StatelessWidget {
  const MoteAmount({super.key, required this.amount, this.fontSize = 14});

  final int amount;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: context.l10n.shopMotesSemantics(amount),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MoteDiamond(size: fontSize * 0.8),
          const SizedBox(width: 5),
          Text(
            '$amount',
            style: context.textStyles.stat.copyWith(
              fontSize: fontSize,
              color: t.reward,
            ),
          ),
        ],
      ),
    );
  }
}

/// What an item looks like: Pip wearing an accessory, or the decoration.
class ShopItemPreview extends StatelessWidget {
  const ShopItemPreview({
    super.key,
    required this.item,
    required this.xp,
    this.size = 64,
  });

  final ShopItem item;
  final XpEngine xp;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = shopItemName(l10n, item.id);
    final slot = item.slot;
    if (item.kind == ShopItemKind.accessory && slot != null) {
      // The user's own Pip, wearing only this item.
      return PipAvatar(
        level: xp.progress.value.level,
        expression: PipExpression.happy,
        size: size,
        sashArea: PipLook.topArea({
          for (final entry in xp.categoryXp.value.entries)
            ?XpCategory.tryParse(entry.key): entry.value,
        }),
        accessories: {slot: item.id},
        semanticLabel: l10n.shopPreviewAccessory(name),
      );
    }
    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: DecorationSprite(item: item.id, size: size),
    );
  }
}

/// A 44 px round icon button with a tooltip.
class ShopRoundButton extends StatelessWidget {
  const ShopRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      color: t.text2,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        backgroundColor: t.surface,
        shape: CircleBorder(side: BorderSide(color: t.line)),
      ),
    );
  }
}
