import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';

/// A choice chip whose selected state is unmistakable: mana tint, mana
/// border, a tick and bold text. At least 44 px tall.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  /// Shown before the label when not selected (the tick replaces it).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final base = Theme.of(context).textTheme.labelLarge!;
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? t.mana : t.raised),
    );
    final leading = selected ? Icons.check_rounded : icon;

    return MergeSemantics(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? Color.alphaBlend(t.manaTint, t.surface) : t.raised,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onSelected,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: leading == null ? 14 : 10,
                  end: 14,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (leading != null) ...[
                      Icon(
                        leading,
                        size: 16,
                        color: selected ? t.mana : t.text2,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: base.copyWith(
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected ? t.text : t.text2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
