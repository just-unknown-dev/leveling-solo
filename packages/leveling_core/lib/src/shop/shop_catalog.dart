import '../xp/rank.dart';

enum ShopItemKind {
  /// Placed in Pip's grove.
  decoration,

  /// Worn by Pip.
  accessory,
}

/// Where Pip wears an accessory; one accessory per slot.
enum AccessorySlot { neck, back, held }

/// Spot in the grove a decoration occupies.
enum GroveSlot { lanternPost, flowerBed, bench, stonePath, starMobile, koiPond }

enum ShopItemId {
  bandana,
  bell,
  cape,
  leafWings,
  lantern,
  book,
  lanternPost,
  flowerBed,
  bench,
  stonePath,
  starMobile,
  koi;

  static ShopItemId? tryParse(String? name) {
    for (final id in values) {
      if (id.name == name) return id;
    }
    return null;
  }
}

/// A cosmetic bought with motes. Items are owned forever once bought.
class ShopItem {
  const ShopItem({
    required this.id,
    required this.kind,
    required this.price,
    this.slot,
    this.groveSlot,
    this.minRank = PlayerRank.e,
  });

  final ShopItemId id;
  final ShopItemKind kind;

  /// Price in motes.
  final int price;

  /// Set for accessories only.
  final AccessorySlot? slot;

  /// Set for decorations only.
  final GroveSlot? groveSlot;

  /// Lowest player rank that can buy it.
  final PlayerRank minRank;

  bool availableAt(PlayerRank rank) => rank.index >= minRank.index;
}

/// Everything the shop sells, versioned so prices can change later.
class ShopCatalog {
  const ShopCatalog({required this.version, required this.items});

  static const ShopCatalog v1 = ShopCatalog(
    version: 1,
    items: [
      ShopItem(
        id: ShopItemId.bandana,
        kind: ShopItemKind.accessory,
        price: 120,
        slot: AccessorySlot.neck,
      ),
      ShopItem(
        id: ShopItemId.bell,
        kind: ShopItemKind.accessory,
        price: 160,
        slot: AccessorySlot.neck,
      ),
      ShopItem(
        id: ShopItemId.cape,
        kind: ShopItemKind.accessory,
        price: 220,
        slot: AccessorySlot.back,
        minRank: PlayerRank.d,
      ),
      ShopItem(
        id: ShopItemId.leafWings,
        kind: ShopItemKind.accessory,
        price: 320,
        slot: AccessorySlot.back,
        minRank: PlayerRank.b,
      ),
      ShopItem(
        id: ShopItemId.lantern,
        kind: ShopItemKind.accessory,
        price: 180,
        slot: AccessorySlot.held,
      ),
      ShopItem(
        id: ShopItemId.book,
        kind: ShopItemKind.accessory,
        price: 140,
        slot: AccessorySlot.held,
      ),
      ShopItem(
        id: ShopItemId.lanternPost,
        kind: ShopItemKind.decoration,
        price: 100,
        groveSlot: GroveSlot.lanternPost,
      ),
      ShopItem(
        id: ShopItemId.flowerBed,
        kind: ShopItemKind.decoration,
        price: 120,
        groveSlot: GroveSlot.flowerBed,
      ),
      ShopItem(
        id: ShopItemId.bench,
        kind: ShopItemKind.decoration,
        price: 150,
        groveSlot: GroveSlot.bench,
      ),
      ShopItem(
        id: ShopItemId.stonePath,
        kind: ShopItemKind.decoration,
        price: 90,
        groveSlot: GroveSlot.stonePath,
      ),
      ShopItem(
        id: ShopItemId.starMobile,
        kind: ShopItemKind.decoration,
        price: 200,
        groveSlot: GroveSlot.starMobile,
        minRank: PlayerRank.d,
      ),
      ShopItem(
        id: ShopItemId.koi,
        kind: ShopItemKind.decoration,
        price: 260,
        groveSlot: GroveSlot.koiPond,
        minRank: PlayerRank.c,
      ),
    ],
  );

  static const ShopCatalog current = v1;

  final int version;
  final List<ShopItem> items;

  /// The item named [id] (a [ShopItemId] name).
  ShopItem? byId(String id) {
    for (final item in items) {
      if (item.id.name == id) return item;
    }
    return null;
  }
}
