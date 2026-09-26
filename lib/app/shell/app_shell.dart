import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../theme/app_tokens.dart';

/// The tab shell: Today, Habits, Health, Money and Quests.
///
/// A bottom navigation bar on phones, a navigation rail from
/// [railBreakpoint] up. Each tab keeps its own page stack; choosing the
/// current tab again returns it to its first page.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Window width from which the rail replaces the bottom bar.
  static const double railBreakpoint = 840;

  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tabs = _tabs(context.l10n);
    final index = navigationShell.currentIndex;

    if (MediaQuery.sizeOf(context).width >= railBreakpoint) {
      return Scaffold(
        body: Row(
          children: [
            ColoredBox(
              color: t.navBar,
              child: SafeArea(
                right: false,
                child: NavigationRail(
                  selectedIndex: index,
                  onDestinationSelected: _select,
                  groupAlignment: -0.85,
                  destinations: [
                    for (final tab in tabs)
                      NavigationRailDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: Text(tab.label),
                      ),
                  ],
                ),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: t.line),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (t.isNight ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(
                systemNavigationBarColor: t.navBar,
                systemNavigationBarDividerColor: t.navBar,
                systemNavigationBarIconBrightness: t.isNight
                    ? Brightness.light
                    : Brightness.dark,
              ),
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: t.navBar,
            border: Border(
              top: BorderSide(color: Color.lerp(t.line, t.navBar, 0.35)!),
            ),
          ),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: _select,
            destinations: [
              for (final tab in tabs)
                NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.selectedIcon),
                  label: tab.label,
                ),
            ],
          ),
        ),
      ),
    );
  }

  static List<_Tab> _tabs(AppLocalizations l10n) => [
    (
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: l10n.navToday,
    ),
    (
      icon: Icons.bolt_outlined,
      selectedIcon: Icons.bolt_rounded,
      label: l10n.navHabits,
    ),
    (
      icon: Icons.favorite_outline_rounded,
      selectedIcon: Icons.favorite_rounded,
      label: l10n.navHealth,
    ),
    (
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
      label: l10n.navMoney,
    ),
    (
      icon: Icons.flag_outlined,
      selectedIcon: Icons.flag_rounded,
      label: l10n.navQuests,
    ),
  ];
}

typedef _Tab = ({IconData icon, IconData selectedIcon, String label});
