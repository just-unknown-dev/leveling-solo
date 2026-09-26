import 'package:leveling_core/leveling_core.dart';

import '../../l10n/l10n.dart';

/// The shop item's name, e.g. "Bandana".
String shopItemName(AppLocalizations l10n, ShopItemId id) => switch (id) {
  ShopItemId.bandana => l10n.shopItemBandana,
  ShopItemId.bell => l10n.shopItemBell,
  ShopItemId.cape => l10n.shopItemCape,
  ShopItemId.leafWings => l10n.shopItemLeafWings,
  ShopItemId.lantern => l10n.shopItemLantern,
  ShopItemId.book => l10n.shopItemBook,
  ShopItemId.lanternPost => l10n.shopItemLanternPost,
  ShopItemId.flowerBed => l10n.shopItemFlowerBed,
  ShopItemId.bench => l10n.shopItemBench,
  ShopItemId.stonePath => l10n.shopItemStonePath,
  ShopItemId.starMobile => l10n.shopItemStarMobile,
  ShopItemId.koi => l10n.shopItemKoi,
};

/// One line about the item.
String shopItemDescription(AppLocalizations l10n, ShopItemId id) =>
    switch (id) {
      ShopItemId.bandana => l10n.shopDescBandana,
      ShopItemId.bell => l10n.shopDescBell,
      ShopItemId.cape => l10n.shopDescCape,
      ShopItemId.leafWings => l10n.shopDescLeafWings,
      ShopItemId.lantern => l10n.shopDescLantern,
      ShopItemId.book => l10n.shopDescBook,
      ShopItemId.lanternPost => l10n.shopDescLanternPost,
      ShopItemId.flowerBed => l10n.shopDescFlowerBed,
      ShopItemId.bench => l10n.shopDescBench,
      ShopItemId.stonePath => l10n.shopDescStonePath,
      ShopItemId.starMobile => l10n.shopDescStarMobile,
      ShopItemId.koi => l10n.shopDescKoi,
    };

/// Where Pip wears an accessory, e.g. "Worn at the neck".
String shopSlotLabel(AppLocalizations l10n, AccessorySlot slot) =>
    switch (slot) {
      AccessorySlot.neck => l10n.shopSlotNeck,
      AccessorySlot.back => l10n.shopSlotBack,
      AccessorySlot.held => l10n.shopSlotHeld,
    };
