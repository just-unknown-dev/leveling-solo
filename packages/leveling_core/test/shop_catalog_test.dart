import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

void main() {
  const catalog = ShopCatalog.v1;

  test('sells every item exactly once', () {
    expect(catalog.items.map((i) => i.id), ShopItemId.values);
    for (final id in ShopItemId.values) {
      expect(catalog.byId(id.name)?.id, id);
      expect(ShopItemId.tryParse(id.name), id);
    }
    expect(catalog.byId('ghost'), isNull);
    expect(ShopItemId.tryParse('ghost'), isNull);
  });

  test('prices are positive', () {
    for (final item in catalog.items) {
      expect(item.price, greaterThan(0), reason: item.id.name);
    }
    expect(catalog.byId('bandana')!.price, 120);
    expect(catalog.byId('koi')!.price, 260);
  });

  test('slots are consistent with the item kind', () {
    for (final item in catalog.items) {
      switch (item.kind) {
        case ShopItemKind.accessory:
          expect(item.slot, isNotNull, reason: item.id.name);
          expect(item.groveSlot, isNull, reason: item.id.name);
        case ShopItemKind.decoration:
          expect(item.slot, isNull, reason: item.id.name);
          expect(item.groveSlot, isNotNull, reason: item.id.name);
      }
    }
  });

  test('every grove slot has exactly one decoration', () {
    final slots = [
      for (final item in catalog.items)
        if (item.groveSlot != null) item.groveSlot!,
    ];
    expect(slots.toSet(), GroveSlot.values.toSet());
    expect(slots, hasLength(GroveSlot.values.length));
  });

  test('every accessory slot has something to wear', () {
    expect({
      for (final item in catalog.items)
        if (item.slot != null) item.slot!,
    }, AccessorySlot.values.toSet());
  });

  test('rank gates', () {
    final cape = catalog.byId('cape')!;
    expect(cape.minRank, PlayerRank.d);
    expect(cape.availableAt(PlayerRank.e), isFalse);
    expect(cape.availableAt(PlayerRank.d), isTrue);
    expect(cape.availableAt(PlayerRank.s), isTrue);
    expect(catalog.byId('leafWings')!.minRank, PlayerRank.b);
    expect(catalog.byId('starMobile')!.minRank, PlayerRank.d);
    expect(catalog.byId('koi')!.minRank, PlayerRank.c);
    expect(catalog.byId('bandana')!.availableAt(PlayerRank.e), isTrue);
  });
}
