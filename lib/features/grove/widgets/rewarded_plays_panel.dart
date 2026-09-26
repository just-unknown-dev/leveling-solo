import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';

/// "Rewarded plays today": one dot per daily play (available, used or not
/// unlocked yet), the count left, and how plays are earned.
class RewardedPlaysPanel extends StatelessWidget {
  const RewardedPlaysPanel({
    super.key,
    required this.left,
    required this.used,
    required this.max,
  });

  /// Unlocked plays not used yet today.
  final int left;

  /// Rewarded plays recorded today.
  final int used;

  /// Most rewarded plays a day.
  final int max;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final usedClamped = used.clamp(0, max);
    final available = (usedClamped + left).clamp(0, max);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Semantics(
              label: l10n.grovePlaysSemantics(left, max, usedClamped),
              excludeSemantics: true,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text(l10n.grovePlaysTitle, style: text.titleSmall),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < max; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        _Dot(
                          state: i < usedClamped
                              ? _DotState.used
                              : i < available
                              ? _DotState.available
                              : _DotState.locked,
                        ),
                      ],
                      const SizedBox(width: 8),
                      Text(
                        l10n.grovePlaysCount(left, max),
                        style: context.textStyles.stat.copyWith(
                          fontSize: 13,
                          color: t.text2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.grovePlaysBody,
            style: text.bodySmall?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}

enum _DotState { available, used, locked }

class _Dot extends StatelessWidget {
  const _Dot({required this.state});

  final _DotState state;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (state) {
          _DotState.available => t.mana,
          _DotState.used => t.muted.withValues(alpha: 0.55),
          _DotState.locked => null,
        },
        border: state == _DotState.locked
            ? Border.all(color: t.muted, width: 1.5)
            : null,
      ),
    );
  }
}
