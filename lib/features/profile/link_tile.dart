import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../shared/widgets/game_tile.dart';

/// A tile that opens another page: a tinted icon, title, optional subtitle
/// and a chevron.
class LinkTile extends StatelessWidget {
  const LinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  /// Tint of the icon tile; defaults to mana.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GameTile(
          onTap: onTap,
          padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: [
                AreaIconTile.icon(icon: icon, color: color ?? t.mana),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: text.titleSmall),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: text.bodySmall!.copyWith(color: t.text2),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(Icons.chevron_right_rounded, color: t.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
