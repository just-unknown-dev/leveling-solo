import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/pixel_art.dart';

/// Offers the baseline (income and balance → starting level) until it is
/// set: an invite tile with a dashed money-coloured edge. Opens the
/// baseline page full screen.
class FinanceBaselineCard extends StatelessWidget {
  const FinanceBaselineCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FinanceInviteTile(
      glyph: PixelGlyph.coin,
      title: l10n.financeBaselineTitle,
      body: l10n.financeBaselineBody,
      action: l10n.financeBaselineAction,
      onTap: () => context.push(Routes.financeOnboarding),
    );
  }
}

/// An invitation to set something up: a dashed tile in the money colour
/// with a pixel icon, a title, an optional line of detail and the action.
class FinanceInviteTile extends StatelessWidget {
  const FinanceInviteTile({
    super.key,
    required this.title,
    required this.action,
    required this.onTap,
    this.body,
    this.glyph = PixelGlyph.plus,
  });

  final String title;
  final String? body;

  /// What a tap does ("Set baseline"), in the money colour.
  final String action;
  final VoidCallback onTap;
  final PixelGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final accent = t.areaMoney;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GameTile(
          state: GameTileState.invite,
          accent: accent,
          onTap: onTap,
          padding: const EdgeInsetsDirectional.fromSTEB(10, 12, 12, 12),
          child: Row(
            children: [
              AreaIconTile(glyph: glyph, color: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: text.bodyMedium!.copyWith(
                        color: t.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (body != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        body!,
                        style: text.bodySmall!.copyWith(color: t.text2),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      action,
                      style: text.labelLarge!.copyWith(color: accent),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_right_rounded, size: 20, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
