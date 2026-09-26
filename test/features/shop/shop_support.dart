import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/rewards/data/game_session.dart';
import 'package:leveling_solo/features/rewards/data/purchase.dart';

import '../../support/harness.dart';

/// Records three maxed-out rewarded plays (90 motes) on each of the [days]
/// days before today, then re-derives the balance.
Future<void> earnMotes(Harness h, {required int days}) async {
  final now = h.clock.nowUtcIso();
  for (var ago = 1; ago <= days; ago++) {
    final date = h.clock.today().addDays(-ago);
    for (var slot = 1; slot <= 3; slot++) {
      await h.rewardsRepo.recordSession(
        GameSession(
          uid: GameSession.uidFor(date, slot),
          ownerUid: h.ownerUid(),
          createdAt: now,
          updatedAt: now,
          game: GameSession.hop,
          date: date,
          slot: slot,
          score: 500,
          motes: 30,
          durationSeconds: 60,
        ),
      );
    }
  }
  await h.rewards.load();
}

/// A purchase of [item] recorded as if on another device (it is unfunded
/// when the motes cannot cover it).
Future<void> recordForeignPurchase(Harness h, ShopItemId item) async {
  final now = h.clock.nowUtcIso();
  await h.rewardsRepo.addPurchase(
    Purchase(
      uid: Purchase.uidFor(item.name),
      ownerUid: h.ownerUid(),
      createdAt: now,
      updatedAt: now,
      itemId: item.name,
      price: ShopCatalog.v1.byId(item.name)!.price,
      date: h.clock.today(),
    ),
  );
  await h.rewards.load();
}
