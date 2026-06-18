import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../shared/widgets/coming_soon_screen.dart';

/// Finances category stub: credit/debit logging, categories/tags, charts & tips.
class FinancesScreen extends StatelessWidget {
  const FinancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonScreen(
      title: 'Finances',
      icon: Icons.savings_rounded,
      color: AppColors.finances,
      levels: [
        (
          title: 'Level 1 · Foundation',
          detail:
              'Audit outflow, build a mini emergency fund, move to a HYSA, clear toxic debt.',
        ),
        (
          title: 'Level 2 · Framework',
          detail:
              'Automate savings, maximize employer match, grow a 3-6 month fund, optimize fixed costs.',
        ),
        (
          title: 'Level 3 · The Engine',
          detail:
              'Low-cost index funds, tax-advantaged accounts, value-based spending.',
        ),
        (
          title: 'Level 4 · The Horizon',
          detail:
              'Asset allocation, maximize income generation, proactive tax strategy.',
        ),
      ],
    );
  }
}
