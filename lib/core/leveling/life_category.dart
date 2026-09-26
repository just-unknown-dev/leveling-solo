import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../l10n/l10n.dart';

/// The four top-level life areas the app helps you level up, plus custom.
enum LifeCategory {
  finances,
  health,
  habits,
  custom;

  String get title => switch (this) {
    LifeCategory.finances => L10n.current.categoryFinances,
    LifeCategory.health => L10n.current.categoryHealth,
    LifeCategory.habits => L10n.current.categoryHabits,
    LifeCategory.custom => L10n.current.categoryCustom,
  };

  String get tagline => switch (this) {
    LifeCategory.finances => L10n.current.categoryFinancesTagline,
    LifeCategory.health => L10n.current.categoryHealthTagline,
    LifeCategory.habits => L10n.current.categoryHabitsTagline,
    LifeCategory.custom => L10n.current.categoryCustomTagline,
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
