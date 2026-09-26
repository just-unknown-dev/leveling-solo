import 'package:leveling_core/leveling_core.dart';

import '../../../l10n/l10n.dart';

/// The boss's name, e.g. "Snooze Slime".
String bossName(AppLocalizations l10n, BossId id) => switch (id) {
  BossId.snoozeSlime => l10n.bossNameSnoozeSlime,
  BossId.doomscrollWisp => l10n.bossNameDoomscrollWisp,
  BossId.clutterGolem => l10n.bossNameClutterGolem,
  BossId.impulseImp => l10n.bossNameImpulseImp,
};

/// One line about the bad habit the boss stands for.
String bossFlavour(AppLocalizations l10n, BossId id) => switch (id) {
  BossId.snoozeSlime => l10n.bossFlavourSnoozeSlime,
  BossId.doomscrollWisp => l10n.bossFlavourDoomscrollWisp,
  BossId.clutterGolem => l10n.bossFlavourClutterGolem,
  BossId.impulseImp => l10n.bossFlavourImpulseImp,
};

/// What screen readers say for the boss's pixel art.
String bossSpriteLabel(AppLocalizations l10n, BossId id) => switch (id) {
  BossId.snoozeSlime => l10n.bossSpriteSnoozeSlime,
  BossId.doomscrollWisp => l10n.bossSpriteDoomscrollWisp,
  BossId.clutterGolem => l10n.bossSpriteClutterGolem,
  BossId.impulseImp => l10n.bossSpriteImpulseImp,
};

/// The habit uid in a habit-completion ledger id
/// (`habit_complete:<habitUid>:<date>`); null for other ids.
String? habitUidOfHit(String ledgerId) {
  final prefix = LedgerEntryKind.habitCompletion.prefix;
  if (!ledgerId.startsWith(prefix)) return null;
  final rest = ledgerId.substring(prefix.length);
  final end = rest.lastIndexOf(':');
  final uid = end < 0 ? rest : rest.substring(0, end);
  return uid.isEmpty ? null : uid;
}

/// What landed [hit]: the habit's name for a habit completion (via
/// [habitName], which returns null for deleted habits), otherwise a label
/// for the kind of action.
String bossHitLabel(
  AppLocalizations l10n,
  BossHit hit, {
  String? Function(String habitUid)? habitName,
}) {
  final kind = LedgerEntryKind.of(hit.id);
  return switch (kind) {
    LedgerEntryKind.habitCompletion => switch (habitUidOfHit(hit.id)) {
      final uid? => habitName?.call(uid) ?? l10n.bossHitHabit,
      null => l10n.bossHitHabit,
    },
    LedgerEntryKind.foodLog => l10n.bossHitMeal,
    LedgerEntryKind.activity => l10n.bossHitActivity,
    LedgerEntryKind.transaction => l10n.bossHitMoney,
    LedgerEntryKind.milestone => l10n.bossHitMilestone,
    LedgerEntryKind.levelUp => l10n.bossHitLevelUp,
    LedgerEntryKind.questCompletion => l10n.bossHitQuest,
    null => l10n.bossHitOther,
  };
}
