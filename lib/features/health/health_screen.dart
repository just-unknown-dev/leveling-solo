import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../shared/widgets/coming_soon_screen.dart';

/// Health category stub: food (calories/protein + regional suggestions) and the
/// 4-level physical activity path.
class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonScreen(
      title: 'Health',
      icon: Icons.favorite_rounded,
      color: AppColors.health,
      levels: [
        (
          title: 'Level 1 · Foundation & Habit Building',
          detail:
              'Break sedentary patterns: 10-15 min daily walks, activity snacks, movement by design.',
        ),
        (
          title: 'Level 2 · Building Aerobic Base',
          detail:
              'Brisk walking 20-30 min, 4-5 days/week; add low-impact swimming or cycling.',
        ),
        (
          title: 'Level 3 · Functional Strength',
          detail:
              'Bodyweight circuits 2-3 days/week: squats, incline push-ups, glute bridges, planks.',
        ),
        (
          title: 'Level 4 · Health Optimization Zone',
          detail:
              '150 min moderate cardio/week + 2 full-body strength sessions.',
        ),
      ],
    );
  }
}
