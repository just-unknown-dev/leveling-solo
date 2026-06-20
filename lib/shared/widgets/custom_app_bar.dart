import 'package:flutter/material.dart';
import 'package:leveling_solo/app/theme/app_spacing.dart';

/// Reusable app bar with optional back button and title tap-to-go-back behavior.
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
    return AppBar(
      title: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        child: InkWell(
          onTap: showBackButton ? () => Navigator.of(context).maybePop() : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),

          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                if (showBackButton)
                  const Icon(Icons.arrow_back_ios_new_rounded, size: 15),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      leading:
          SizedBox.shrink(), // Remove default leading to avoid double back button
      automaticallyImplyLeading: false, // Prevent default back button
      leadingWidth: 0,
      titleSpacing: 0,
      actions: actions,
    );
  }
}
