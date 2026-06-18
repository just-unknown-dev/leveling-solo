import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../shared/widgets/coming_soon_screen.dart';

/// Custom category stub: user-defined targets and quests.
class CustomScreen extends StatelessWidget {
  const CustomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonScreen(
      title: 'Custom',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.custom,
      levels: [
        (
          title: 'Design your quest',
          detail: 'Define a personal target with your own milestones.',
        ),
        (
          title: 'Set your levels',
          detail: 'Break the goal into progressive, too-easy-to-fail stages.',
        ),
        (
          title: 'Track & earn XP',
          detail: 'Log progress and feed your unified profile level.',
        ),
        (
          title: 'Master it',
          detail: 'Optimize, add fallback plans, and keep the streak alive.',
        ),
      ],
    );
  }
}
