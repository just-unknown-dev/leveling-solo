import 'package:flutter/foundation.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/leveling/xp_engine.dart';
import '../../pip/art/pip_image_cache.dart';
import '../../rewards/state/rewards_controller.dart';

/// The user's own Pip as an engine sprite key (what `PipAvatar.me` draws):
/// their level, strongest area and equipped accessories.
PipSpriteKey myPipKey({
  required bool night,
  PipExpression expression = PipExpression.happy,
}) {
  final xp = JustDi.getOrNull<XpEngine>();
  final rewards = JustDi.getOrNull<RewardsController>();
  final categoryXp = <XpCategory, int>{
    for (final entry in (xp?.categoryXp.value ?? const {}).entries)
      ?XpCategory.tryParse(entry.key): entry.value,
  };
  return PipSpriteKey(
    level: xp?.progress.value.level ?? 1,
    expression: expression,
    sashArea: PipLook.topArea(categoryXp),
    accessories: rewards?.equipped.value ?? const {},
    night: night,
  );
}

/// What [myPipKey] depends on, to listen for changes.
List<Listenable> myPipListenables() {
  final xp = JustDi.getOrNull<XpEngine>();
  final rewards = JustDi.getOrNull<RewardsController>();
  return [?xp?.progress, ?xp?.categoryXp, ?rewards?.equipped];
}
