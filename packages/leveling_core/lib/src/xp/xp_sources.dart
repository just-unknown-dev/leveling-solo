import '../time/local_date.dart';
import 'xp_policy.dart';

/// Which progression a level-up belongs to.
enum LevelDomain {
  habit(XpCategory.habits),
  quest(XpCategory.custom),
  activity(XpCategory.health),
  finance(XpCategory.finances);

  const LevelDomain(this.category);

  final XpCategory category;

  static LevelDomain? tryParse(String? name) {
    for (final domain in values) {
      if (domain.name == name) return domain;
    }
    return null;
  }
}

/// A live (not deleted) record that can earn XP.
///
/// Each source has a deterministic [ledgerId]: the same real-world event
/// recorded on two devices maps to the same ledger entry, so XP is counted
/// once no matter how many times it syncs.
sealed class XpSource {
  const XpSource({required this.date, this.recordedOn});

  /// Day the XP belongs to.
  final LocalDate date;

  /// Day the record was actually entered, when known (limits backfilling).
  final LocalDate? recordedOn;

  String get ledgerId;

  /// Path of the source record, `collection/uid`.
  String get sourcePath;

  XpCategory get category;
}

/// Deterministic uid of the completion of [habitUid] on [date].
String habitCompletionUid(String habitUid, LocalDate date) =>
    '${habitUid}_${date.key}';

/// Deterministic uid of reaching [level] in [domain] ([subjectUid] is empty for
/// per-user progressions such as finance).
String levelEventUid(LevelDomain domain, String subjectUid, int level) =>
    '${domain.name}:$subjectUid:$level';

final class HabitCompletionSource extends XpSource {
  const HabitCompletionSource({
    required this.habitUid,
    required this.habitLevel,
    required super.date,
    super.recordedOn,
  });

  final String habitUid;
  final int habitLevel;

  @override
  String get ledgerId => 'habit_complete:$habitUid:${date.key}';

  @override
  String get sourcePath =>
      'habit_completions/${habitCompletionUid(habitUid, date)}';

  @override
  XpCategory get category => XpCategory.habits;
}

/// One food log: a meal (one or more items logged together) or an item
/// logged on its own. Build them with [foodLogSources].
final class FoodLogSource extends XpSource {
  const FoodLogSource({
    required this.entryUid,
    required super.date,
    super.recordedOn,
  });

  /// The meal's id: the uid of its first food entry (an item logged on its
  /// own is a meal of one, so this is simply its uid).
  final String entryUid;

  @override
  String get ledgerId => 'food:$entryUid';

  @override
  String get sourcePath => 'food_entries/$entryUid';

  @override
  XpCategory get category => XpCategory.health;
}

/// A live food entry, as far as XP is concerned: its [uid], the meal it was
/// logged in ([mealId]; `null` for entries logged before meals existed) and
/// its day.
typedef FoodLogItem = ({String uid, String? mealId, LocalDate date});

/// The food-log XP sources of live food entries: one per meal.
///
/// Items logged together share a meal id (the uid of the meal's first item),
/// so a meal is one food log however many items it has, and it keeps earning
/// while any of its items is live. An entry without a meal id is a meal of
/// its own, so its ledger id stays `food:<uid>`.
///
/// A meal's items share one day; the first item seen sets the source's date.
List<FoodLogSource> foodLogSources(Iterable<FoodLogItem> items) {
  final meals = <String, FoodLogSource>{};
  for (final item in items) {
    final mealId = item.mealId ?? item.uid;
    meals.putIfAbsent(
      mealId,
      () => FoodLogSource(entryUid: mealId, date: item.date),
    );
  }
  return meals.values.toList();
}

final class ActivityLogSource extends XpSource {
  const ActivityLogSource({
    required this.activityUid,
    required this.minutes,
    required this.activityLevel,
    required super.date,
    super.recordedOn,
  });

  final String activityUid;
  final int minutes;
  final int activityLevel;

  @override
  String get ledgerId => 'activity:$activityUid';

  @override
  String get sourcePath => 'activity_logs/$activityUid';

  @override
  XpCategory get category => XpCategory.health;
}

final class TransactionLogSource extends XpSource {
  const TransactionLogSource({
    required this.transactionUid,
    required super.date,
    super.recordedOn,
  });

  final String transactionUid;

  @override
  String get ledgerId => 'txn:$transactionUid';

  @override
  String get sourcePath => 'transactions/$transactionUid';

  @override
  XpCategory get category => XpCategory.finances;
}

final class MilestoneSource extends XpSource {
  const MilestoneSource({
    required this.milestoneUid,
    required super.date,
    super.recordedOn,
  });

  final String milestoneUid;

  @override
  String get ledgerId => 'milestone:$milestoneUid';

  @override
  String get sourcePath => 'quest_milestones/$milestoneUid';

  @override
  XpCategory get category => XpCategory.custom;
}

final class LevelUpSource extends XpSource {
  const LevelUpSource({
    required this.domain,
    required this.subjectUid,
    required this.level,
    required super.date,
    super.recordedOn,
  });

  final LevelDomain domain;
  final String subjectUid;
  final int level;

  @override
  String get ledgerId => 'level:${levelEventUid(domain, subjectUid, level)}';

  @override
  String get sourcePath =>
      'level_events/${levelEventUid(domain, subjectUid, level)}';

  @override
  XpCategory get category => domain.category;
}

final class QuestCompletionSource extends XpSource {
  const QuestCompletionSource({
    required this.questUid,
    required super.date,
    super.recordedOn,
  });

  final String questUid;

  @override
  String get ledgerId => 'quest_complete:$questUid';

  @override
  String get sourcePath => 'quests/$questUid';

  @override
  XpCategory get category => XpCategory.custom;
}
