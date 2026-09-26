import 'package:flutter/widgets.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../pip/art/pip_image_cache.dart';
import '../../pip/ui/pip_avatar.dart';
import '../scene/celebration_scene.dart';

/// How the user's Pip is dressed: the sash colour (strongest life area) and
/// equipped accessories, shared by the Flutter avatars and the engine
/// scene of a celebration.
@immutable
class CelebrationPipStyle {
  const CelebrationPipStyle({this.sashArea, this.accessories = const {}});

  final XpCategory? sashArea;
  final Map<AccessorySlot, ShopItemId> accessories;

  /// Sprite keys for the engine scene in the Night or Day palette.
  PipKeyBuilder keys({required bool night}) =>
      (level, expression) => PipSpriteKey(
        level: level,
        expression: expression,
        sashArea: sashArea,
        accessories: accessories,
        night: night,
      );

  Widget avatar(
    int level, {
    PipExpression expression = PipExpression.neutral,
    double size = 64,
  }) => PipAvatar(
    level: level,
    expression: expression,
    size: size,
    sashArea: sashArea,
    accessories: accessories,
  );
}
