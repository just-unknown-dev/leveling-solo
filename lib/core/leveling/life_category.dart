import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// The four top-level life areas the app helps you level up, plus custom.
enum LifeCategory {
  health,
  habits,
  finances,
  custom;

  String get title => switch (this) {
    LifeCategory.health => 'Health',
    LifeCategory.habits => 'Habits',
    LifeCategory.finances => 'Finances',
    LifeCategory.custom => 'Custom',
  };

  String get tagline => switch (this) {
    LifeCategory.health => 'Food & physical activity',
    LifeCategory.habits => 'Build identity, beat resistance',
    LifeCategory.finances => 'Stability to wealth',
    LifeCategory.custom => 'Your own quests',
  };

  IconData get icon => switch (this) {
    LifeCategory.health => Icons.favorite_rounded,
    LifeCategory.habits => Icons.bolt_rounded,
    LifeCategory.finances => Icons.savings_rounded,
    LifeCategory.custom => Icons.auto_awesome_rounded,
  };

  Color get color => switch (this) {
    LifeCategory.health => AppColors.health,
    LifeCategory.habits => AppColors.habits,
    LifeCategory.finances => AppColors.finances,
    LifeCategory.custom => AppColors.custom,
  };

  String get route => switch (this) {
    LifeCategory.health => '/health',
    LifeCategory.habits => '/habits',
    LifeCategory.finances => '/finances',
    LifeCategory.custom => '/custom',
  };
}
