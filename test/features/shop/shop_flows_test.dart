import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/rewards/state/rewards_controller.dart';
import 'package:leveling_solo/features/shop/shop_item_sheet.dart';
import 'package:leveling_solo/features/shop/shop_labels.dart';
import 'package:leveling_solo/features/shop/shop_widgets.dart';
import 'package:leveling_solo/l10n/l10n.dart';

import '../../support/harness.dart';
import 'shop_support.dart';

void main() {
  late Harness h;
  final l10n = lookupAppLocalizations(const Locale('en'));

  setUp(() async => h = await Harness.create());

  ShopItem item(ShopItemId id) => h.rewards.item(id)!;
  ShopItemStatus status(ShopItemId id) => shopItemStatus(h.rewards, item(id));

  test('an affordable accessory is bought and worn right away', () async {
    await earnMotes(h, days: 2);
    expect(h.rewards.motes, 180);
    expect(status(ShopItemId.bandana), ShopItemStatus.affordable);

    expect(await h.rewards.purchase(ShopItemId.bandana), PurchaseResult.ok);
    expect(h.rewards.motes, 60);
    expect(status(ShopItemId.bandana), ShopItemStatus.wearing);
    expect(h.rewards.equipped.value, {AccessorySlot.neck: ShopItemId.bandana});
    expect(
      await h.rewards.purchase(ShopItemId.bandana),
      PurchaseResult.alreadyOwned,
    );
  });

  test('without enough motes nothing is bought', () async {
    expect(status(ShopItemId.bell), ShopItemStatus.tooExpensive);
    expect(await h.rewards.purchase(ShopItemId.bell), PurchaseResult.notEnough);
    expect(h.rewards.owns(ShopItemId.bell), isFalse);
    expect(
      purchaseFailureMessage(
        l10n,
        PurchaseResult.notEnough,
        item(ShopItemId.bell),
      ),
      'Not enough motes yet.',
    );
  });

  test('items above the player’s rank stay locked', () async {
    await earnMotes(h, days: 3);
    expect(h.rewards.rank, PlayerRank.e);
    expect(status(ShopItemId.cape), ShopItemStatus.locked);
    expect(
      await h.rewards.purchase(ShopItemId.cape),
      PurchaseResult.rankLocked,
    );
    expect(h.rewards.motes, 270, reason: 'nothing charged');
    expect(
      purchaseFailureMessage(
        l10n,
        PurchaseResult.rankLocked,
        item(ShopItemId.cape),
      ),
      'This unlocks at D-rank.',
    );
  });

  test('wearing another accessory swaps the one in its slot', () async {
    await earnMotes(h, days: 4);
    await h.rewards.purchase(ShopItemId.bandana);
    await h.rewards.purchase(ShopItemId.bell);
    expect(status(ShopItemId.bell), ShopItemStatus.owned, reason: 'neck taken');

    expect(await h.rewards.equip(ShopItemId.bell), isTrue);
    expect(status(ShopItemId.bell), ShopItemStatus.wearing);
    expect(status(ShopItemId.bandana), ShopItemStatus.owned);

    await h.rewards.unequip(AccessorySlot.neck);
    expect(status(ShopItemId.bell), ShopItemStatus.owned);
    expect(h.rewards.equipped.value, isEmpty);
  });

  test('decorations can be hidden from the grove and shown again', () async {
    await earnMotes(h, days: 2);
    expect(await h.rewards.purchase(ShopItemId.lanternPost), PurchaseResult.ok);
    expect(status(ShopItemId.lanternPost), ShopItemStatus.inGrove);

    await h.rewards.setDecorationHidden(ShopItemId.lanternPost, true);
    expect(status(ShopItemId.lanternPost), ShopItemStatus.hidden);
    expect(h.rewards.visibleDecorations, isEmpty);

    await h.rewards.setDecorationHidden(ShopItemId.lanternPost, false);
    expect(status(ShopItemId.lanternPost), ShopItemStatus.inGrove);
    expect(h.rewards.visibleDecorations, [ShopItemId.lanternPost]);
  });

  test('a purchase from another device waits for motes', () async {
    await recordForeignPurchase(h, ShopItemId.koi);
    expect(status(ShopItemId.koi), ShopItemStatus.waiting);
    expect(h.rewards.unfunded.value.single.itemId, 'koi');
  });

  test('every item has a name, a description and a slot label', () {
    final names = <String>{};
    for (final item in ShopCatalog.v1.items) {
      names.add(shopItemName(l10n, item.id));
      expect(shopItemDescription(l10n, item.id), isNotEmpty);
      if (item.slot case final slot?) {
        expect(shopSlotLabel(l10n, slot), isNotEmpty);
      }
    }
    expect(names, hasLength(ShopCatalog.v1.items.length));
  });
}
