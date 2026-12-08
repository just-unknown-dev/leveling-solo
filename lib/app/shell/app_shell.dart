import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../theme/app_layout.dart';
import '../theme/app_spacing.dart';
import '../theme/app_tokens.dart';

/// The tab shell: Today, Habits, Health, Money and Quests.
///
/// A bottom navigation bar on phones, a navigation rail from
/// [AppLayout.medium] up, with the labels beside the icons from
/// [AppLayout.large]. Each tab keeps its own page stack; choosing the
/// current tab again returns it to its first page.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tabs = _tabs(context.l10n);
    final index = navigationShell.currentIndex;
    final width = MediaQuery.sizeOf(context).width;

    if (width >= AppLayout.medium) {
      return _overlayStyle(
        t,
        navigationBar: t.bg,
        child: Scaffold(
          body: Row(
            children: [
              ColoredBox(
                color: t.navBar,
                child: SafeArea(
                  right: false,
                  child: _Rail(
                    tabs: tabs,
                    selectedIndex: index,
                    onSelected: _select,
                    extended: width >= AppLayout.large,
                  ),
                ),
              ),
              VerticalDivider(width: 1, thickness: 1, color: t.line),
              Expanded(child: navigationShell),
            ],
          ),
        ),
      );
    }

    return _overlayStyle(
      t,
      navigationBar: t.navBar,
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

  /// System bar icons for the theme, over a [navigationBar] coloured
  /// system navigation bar.
  static Widget _overlayStyle(
    AppTokens t, {
    required Color navigationBar,
    required Widget child,
  }) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (t.isNight ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(
                systemNavigationBarColor: navigationBar,
                systemNavigationBarDividerColor: navigationBar,
                systemNavigationBarIconBrightness: t.isNight
                    ? Brightness.light
                    : Brightness.dark,
              ),
      child: child,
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

/// The navigation rail: icons over short labels, or, [extended], the app's
/// name over icons with their labels beside them.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
  });

  final List<_Tab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      groupAlignment: -0.85,
      extended: extended,
      minExtendedWidth: 232,
      labelType: extended ? NavigationRailLabelType.none : null,
      selectedLabelTextStyle: extended
          ? text.labelLarge!.copyWith(
              fontWeight: FontWeight.w700,
              color: t.mana,
            )
          : null,
      unselectedLabelTextStyle: extended
          ? text.labelLarge!.copyWith(
              fontWeight: FontWeight.w500,
              color: t.text2,
            )
          : null,
      leading: extended
          ? Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: SizedBox(
                width: 232 - 2 * AppSpacing.lg,
                child: Text(
                  context.l10n.appTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: t.text,
                  ),
                ),
              ),
            )
          : null,
      destinations: [
        for (final tab in tabs)
          NavigationRailDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
            label: Text(tab.label),
          ),
      ],
    );
  }
}

typedef _Tab = ({IconData icon, IconData selectedIcon, String label});
