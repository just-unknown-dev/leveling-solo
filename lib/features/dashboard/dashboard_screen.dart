import 'package:flutter/material.dart';
import 'package:just_di/just_di.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/leveling/life_category.dart';
import '../../core/leveling/xp_engine.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_controller.dart';
import '../custom/state/custom_controller.dart';
import '../finances/state/finances_controller.dart';
import '../habits/state/habits_controller.dart';
import '../health/state/health_controller.dart';
import 'widgets/category_card.dart';
import 'widgets/daily_tasks.dart';
import 'widgets/dashboard_hero.dart';
import 'widgets/snapshot_board.dart';

/// Home dashboard: profile level, XP and the four life categories.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.get<XpEngine>();
    final auth = JustDi.get<AuthController>();
    final habits = JustDi.get<HabitsController>();
    final health = JustDi.get<HealthController>();
    final finances = JustDi.get<FinancesController>();
    final custom = JustDi.get<CustomController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF6F1E9), Color(0xFFFCFAF6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 720;
              final isDesktop = constraints.maxWidth >= 1100;
              final padding = isDesktop
                  ? const EdgeInsets.fromLTRB(28, 28, 28, 40)
                  : const EdgeInsets.fromLTRB(16, 16, 16, 32);

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: ListView(
                    padding: padding,
                    children: [
                      DashboardHeader(auth: auth),
                      const SizedBox(height: AppSpacing.lg),
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: HeroPanel(
                                xp: xp,
                                auth: auth,
                                habits: habits,
                                health: health,
                                finances: finances,
                                custom: custom,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 5,
                              child: SnapshotBoard(
                                habits: habits,
                                health: health,
                                finances: finances,
                                custom: custom,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        HeroPanel(
                          xp: xp,
                          auth: auth,
                          habits: habits,
                          health: health,
                          finances: finances,
                          custom: custom,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        GridView.count(
                          crossAxisCount: isDesktop ? 4 : 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: isDesktop
                              ? 1.02
                              : isTablet
                              ? 0.98
                              : 0.9,
                          children: [
                            for (final category in LifeCategory.values)
                              LifeCategoryCard(
                                category: category,
                                xp: xp,
                                habits: habits,
                                health: health,
                                finances: finances,
                                custom: custom,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SnapshotBoard(
                          habits: habits,
                          health: health,
                          finances: finances,
                          custom: custom,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      _SectionHeader(
                        title: context.l10n.dashboardFocusLanesTitle,
                        subtitle: context.l10n.dashboardFocusLanesSubtitle,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DailyTaskColumns(
                        habits: habits,
                        health: health,
                        finances: finances,
                        custom: custom,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }
}
