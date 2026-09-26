import 'package:flutter/material.dart';

/// Reusable app bar with an optional back button.
///
/// The back arrow only shows when there is a page to go back to (a deep
/// link opened straight onto this page has none).
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = true,
  });

  final String title;
  final List<Widget>? actions;
  final bool showBackButton;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final canPop =
        showBackButton && (Navigator.maybeOf(context)?.canPop() ?? false);
    return AppBar(
      automaticallyImplyLeading: false,
      leading: canPop
          ? IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      titleSpacing: canPop ? 0 : NavigationToolbar.kMiddleSpacing + 4,
      title: Text(title, overflow: TextOverflow.ellipsis),
      actions: actions,
    );
  }
}
