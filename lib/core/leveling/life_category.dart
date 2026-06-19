import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// The four top-level life areas the app helps you level up, plus custom.
enum LifeCategory {
  finances,
  health,
  habits,
  custom;

  String get title => switch (this) {
    LifeCategory.finances => 'Finances',
    LifeCategory.health => 'Health',
    LifeCategory.habits => 'Habits',
    LifeCategory.custom => 'Custom',
  };

  String get tagline => switch (this) {
    LifeCategory.finances => 'Stability to wealth',
    LifeCategory.health => 'Food & physical activity',
    LifeCategory.habits => 'Build identity, beat resistance',
    LifeCategory.custom => 'Your own quests',
  };

  IconData get icon => switch (this) {
    LifeCategory.finances => Icons.savings_rounded,
    LifeCategory.health => Icons.favorite_rounded,
    LifeCategory.habits => Icons.bolt_rounded,
    LifeCategory.custom => Icons.auto_awesome_rounded,
  };

  Color get color => switch (this) {
    LifeCategory.finances => AppColors.finances,
    LifeCategory.health => AppColors.health,
    LifeCategory.habits => AppColors.habits,
    LifeCategory.custom => AppColors.custom,
  };

  String get route => switch (this) {
    LifeCategory.finances => '/finances',
    LifeCategory.health => '/health',
    LifeCategory.habits => '/habits',
    LifeCategory.custom => '/custom',
  };
}
