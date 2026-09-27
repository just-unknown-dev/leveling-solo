import 'dart:math' as math;

import '../achievements/achievements.dart';
import '../shop/shop_catalog.dart';
import '../time/iso_week.dart';
import '../time/local_date.dart';

/// Mote amounts and limits, versioned like `XpPolicy`.
///
/// Motes are a cosmetic currency for the shop. They never affect XP, levels
/// or ranks.
class MotePolicy {
  const MotePolicy({
    required this.version,
    required this.maxRewardedPlaysPerDay,
    required this.hopBaseMotes,
    required this.maxPlayMotes,
    required this.breatheMotes,
    required this.fireflyBaseMotes,
    required this.fireflyPointsPerMote,
    required this.glideBaseMotes,
    required this.lanternBaseMotes,
    required this.lanternMotesPerRound,
    required this.bossDefeat,
    required this.achievementRewards,
  });

  static const MotePolicy v1 = MotePolicy(
    version: 1,
    maxRewardedPlaysPerDay: 3,
    hopBaseMotes: 5,
    maxPlayMotes: 30,
    breatheMotes: 15,
    fireflyBaseMotes: 5,
    fireflyPointsPerMote: 3,
    glideBaseMotes: 5,
    lanternBaseMotes: 5,
    lanternMotesPerRound: 3,
    bossDefeat: 50,
    achievementRewards: {
      AchievementTier.bronze: 10,
      AchievementTier.silver: 25,
      AchievementTier.gold: 50,
      AchievementTier.platinum: 100,
    },
  );

  static const MotePolicy current = v1;

  final int version;

  /// Mini-game plays per day that pay motes. One play is unlocked per daily
  /// quest done, up to this many.
  final int maxRewardedPlaysPerDay;

  /// Hop game: this plus the score, up to [maxPlayMotes].
  final int hopBaseMotes;

  /// Most motes a single play can pay.
  final int maxPlayMotes;

  /// Breathing exercise: a flat amount.
  final int breatheMotes;

  /// Firefly Catch: this plus one mote per [fireflyPointsPerMote] points,
  /// up to [maxPlayMotes].
  final int fireflyBaseMotes;
  final int fireflyPointsPerMote;

  /// Leaf Glide: this plus the score, up to [maxPlayMotes].
  final int glideBaseMotes;

  /// Lantern Echo: this plus [lanternMotesPerRound] per round completed
  /// (the score), up to [maxPlayMotes].
  final int lanternBaseMotes;
  final int lanternMotesPerRound;

  /// Defeating the weekly boss.
  final int bossDefeat;

  final Map<AchievementTier, int> achievementRewards;

  int hopMotes(int score) =>
      math.min(maxPlayMotes, hopBaseMotes + math.max(0, score));

  int fireflyMotes(int score) => math.min(
    maxPlayMotes,
    fireflyBaseMotes + math.max(0, score) ~/ fireflyPointsPerMote,
  );

  int glideMotes(int score) =>
      math.min(maxPlayMotes, glideBaseMotes + math.max(0, score));

  int lanternMotes(int rounds) => math.min(
    maxPlayMotes,
    lanternBaseMotes + lanternMotesPerRound * math.max(0, rounds),
  );

  int achievementReward(AchievementTier tier) => achievementRewards[tier] ?? 0;
}

/// Deterministic uids of mote records, so the same event recorded on two
/// devices is one record.
abstract final class MoteIds {
  /// Rewarded play number [slot] (1..3) on [date].
  static String play(LocalDate date, int slot) => 'play:${date.key}:$slot';

  static String purchase(String itemId) => 'item:$itemId';

  static String achievement(String achievementId) => 'ach:$achievementId';

  static String boss(IsoWeek week) => 'boss:${week.key}';
}

/// Rewarded plays unlocked by [dailyQuestsDone] (setup prompts excluded).
int rewardedPlaysAllowed(
  int dailyQuestsDone, {
  MotePolicy policy = MotePolicy.v1,
}) => dailyQuestsDone.clamp(0, policy.maxRewardedPlaysPerDay);

/// The lowest play slot in 1..[allowed] not in [usedSlots]; `null` when all
/// unlocked plays are used.
int? nextFreeSlot(Iterable<int> usedSlots, int allowed) {
  final used = usedSlots.toSet();
  for (var slot = 1; slot <= allowed; slot++) {
    if (!used.contains(slot)) return slot;
  }
  return null;
}

/// A record that pays motes.
sealed class MoteEarning {
  const MoteEarning({required this.uid});

  /// Record uid; expected to be the matching [MoteIds] value.
  final String uid;
}

/// A rewarded mini-game play.
final class PlayEarning extends MoteEarning {
  const PlayEarning({
    required super.uid,
    required this.date,
    required this.slot,
    required this.motes,
  });

  final LocalDate date;
  final int slot;
  final int motes;

  @override
  bool operator ==(Object other) =>
      other is PlayEarning &&
      other.uid == uid &&
      other.date == date &&
      other.slot == slot &&
      other.motes == motes;

  @override
  int get hashCode => Object.hash(uid, date, slot, motes);
}

final class AchievementEarning extends MoteEarning {
  const AchievementEarning({required super.uid, required this.achievementId});

  /// An [AchievementId] name.
  final String achievementId;

  @override
  bool operator ==(Object other) =>
      other is AchievementEarning &&
      other.uid == uid &&
      other.achievementId == achievementId;

  @override
  int get hashCode => Object.hash(uid, achievementId);
}

/// The weekly boss of [week] was defeated.
final class BossEarning extends MoteEarning {
  const BossEarning({required super.uid, required this.week});

  final IsoWeek week;

  @override
  bool operator ==(Object other) =>
      other is BossEarning && other.uid == uid && other.week == week;

  @override
  int get hashCode => Object.hash(uid, week);
}

/// A shop purchase as recorded on some device.
class MotePurchase {
  const MotePurchase({
    required this.uid,
    required this.itemId,
    required this.createdAt,
  });

  final String uid;

  /// A [ShopItemId] name.
  final String itemId;

  /// UTC ISO-8601 stamp of when it was bought.
  final String createdAt;

  @override
  bool operator ==(Object other) =>
      other is MotePurchase &&
      other.uid == uid &&
      other.itemId == itemId &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(uid, itemId, createdAt);

  @override
  String toString() => 'MotePurchase($uid, $itemId, $createdAt)';
}

/// Motes earned and spent, and what they bought.
class MoteBalance {
  const MoteBalance({
    required this.earned,
    required this.spent,
    required this.owned,
    required this.unfunded,
  });

  static const MoteBalance empty = MoteBalance(
    earned: 0,
    spent: 0,
    owned: {},
    unfunded: [],
  );

  final int earned;
  final int spent;

  /// Item ids ([ShopItemId] names) bought and paid for.
  final Set<String> owned;

  /// Purchases that could not be paid for (not enough motes, or an unknown
  /// item). They are neither owned nor charged.
  final List<MotePurchase> unfunded;

  int get balance => earned - spent;
}

/// Derives the mote balance from earning and purchase records.
///
/// * Earnings count once per event, whatever their uid: a play per (date,
///   slot), an achievement per id, a boss per week. Plays beyond
///   [MotePolicy.maxRewardedPlaysPerDay] pay nothing and each play pays at
///   most [MotePolicy.maxPlayMotes] (if one play was recorded with two
///   amounts, the larger counts). Unknown achievements pay nothing.
/// * Purchases are paid in (createdAt, uid) order from the total earned, so
///   two devices that each spent the same motes offline agree afterwards:
///   the later purchase is unfunded. Duplicate uids and repeat purchases of
///   an owned item are not charged again.
///
/// The result does not depend on the order of the inputs.
MoteBalance deriveMotes({
  required Iterable<MoteEarning> earnings,
  required Iterable<MotePurchase> purchases,
  MotePolicy policy = MotePolicy.v1,
  ShopCatalog catalog = ShopCatalog.v1,
  AchievementCatalog achievements = AchievementCatalog.v1,
}) {
  final plays = <String, int>{};
  final achievementIds = <String>{};
  final bossWeeks = <IsoWeek>{};
  for (final earning in earnings) {
    switch (earning) {
      case PlayEarning(:final date, :final slot, :final motes):
        if (slot >= 1 && slot <= policy.maxRewardedPlaysPerDay) {
          final key = MoteIds.play(date, slot);
          final value = motes.clamp(0, policy.maxPlayMotes);
          plays[key] = math.max(plays[key] ?? 0, value);
        }
      case AchievementEarning(:final achievementId):
        achievementIds.add(achievementId);
      case BossEarning(:final week):
        bossWeeks.add(week);
    }
  }

  var earned = plays.values.fold(0, (sum, motes) => sum + motes);
  for (final id in achievementIds) {
    final def = achievements.byId(id);
    if (def != null) earned += policy.achievementReward(def.tier);
  }
  earned += bossWeeks.length * policy.bossDefeat;

  final ordered = purchases.toList()..sort(_comparePurchases);
  final unique = <String, MotePurchase>{};
  for (final purchase in ordered) {
    unique.putIfAbsent(purchase.uid, () => purchase);
  }

  var spent = 0;
  final owned = <String>{};
  final unfunded = <MotePurchase>[];
  for (final purchase in unique.values) {
    if (owned.contains(purchase.itemId)) continue;
    final item = catalog.byId(purchase.itemId);
    if (item != null && earned - spent >= item.price) {
      owned.add(purchase.itemId);
      spent += item.price;
    } else {
      unfunded.add(purchase);
    }
  }

  return MoteBalance(
    earned: earned,
    spent: spent,
    owned: Set.unmodifiable(owned),
    unfunded: List.unmodifiable(unfunded),
  );
}

/// Orders by creation instant, then uid and item. Stamps without a timezone
/// (which would depend on the device's zone) sort after zoned ones, as text.
int _comparePurchases(MotePurchase a, MotePurchase b) {
  final ta = _utcInstant(a.createdAt);
  final tb = _utcInstant(b.createdAt);
  final int byTime;
  if (ta != null && tb != null) {
    byTime = ta.compareTo(tb);
  } else if (ta != null || tb != null) {
    byTime = ta != null ? -1 : 1;
  } else {
    byTime = a.createdAt.compareTo(b.createdAt);
  }
  if (byTime != 0) return byTime;
  final byUid = a.uid.compareTo(b.uid);
  if (byUid != 0) return byUid;
  final byItem = a.itemId.compareTo(b.itemId);
  return byItem != 0 ? byItem : a.createdAt.compareTo(b.createdAt);
}

DateTime? _utcInstant(String stamp) {
  final parsed = DateTime.tryParse(stamp);
  return parsed != null && parsed.isUtc ? parsed : null;
}
