import 'package:flutter/material.dart';

import '../../../../app/theme/app_layout.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/pixel_art.dart';

/// Rounded tiles stacked with an 8 px gap, the character-card list.
class TileList extends StatelessWidget {
  const TileList({super.key, required this.children});

  final List<Widget> children;

  static const double gap = 8;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: gap),
          children[i],
        ],
      ],
    );
  }
}

/// A logged item as a [GameTile]: an optional icon tile, title, summary
/// and a delete button.
class LoggedTile extends StatelessWidget {
  const LoggedTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onDelete,
    this.leading,
  });

  final String title;
  final Widget subtitle;
  final VoidCallback onDelete;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return GameTile(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 0, 6),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium!.copyWith(
                    color: t.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                subtitle,
              ],
            ),
          ),
          HealthDeleteButton(name: title, onPressed: onDelete),
        ],
      ),
    );
  }
}

/// The 44 px delete button of a logged item ("Delete Oats").
class HealthDeleteButton extends StatelessWidget {
  const HealthDeleteButton({
    super.key,
    required this.name,
    required this.onPressed,
  });

  final String name;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.healthDeleteTooltip(name),
      onPressed: onPressed,
      color: context.tokens.muted,
      style: IconButton.styleFrom(minimumSize: const Size.square(44)),
      icon: const Icon(Icons.delete_outline_rounded, size: 20),
    );
  }
}

/// An empty list as an invitation: a dashed tile in the health colour that
/// opens the editor.
class HealthInviteTile extends StatelessWidget {
  const HealthInviteTile({
    super.key,
    required this.message,
    required this.action,
    required this.onTap,
    this.glyph = PixelGlyph.plus,
  });

  /// What is missing ("No food logged yet today.").
  final String message;

  /// What a tap does ("Add food"), in the area colour.
  final String action;
  final VoidCallback onTap;
  final PixelGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final accent = t.areaHealth;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GameTile(
          state: GameTileState.invite,
          accent: accent,
          onTap: onTap,
          padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 12, 10),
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
                      message,
                      style: text.bodyMedium!.copyWith(
                        color: t.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      action,
                      style: text.labelMedium!.copyWith(color: accent),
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

/// The sticky action area at the bottom of the health editors: a surface
/// strip with a hairline on top, clear of the system gesture area.
class HealthBottomBar extends StatelessWidget {
  const HealthBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.line)),
      ),
      child: SafeArea(
        top: false,
        // As wide as the form above it.
        child: LayoutBuilder(
          builder: (context, box) => Padding(
            padding: box.centred(
              const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              AppLayout.form,
            ),
            // Full width, so a lone button stretches edge to edge.
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }
}

/// A numeric target with −/+ buttons around its value (one [step] per tap)
/// and a slider below for big jumps.
class TargetStepper extends StatelessWidget {
  const TargetStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.format,
    required this.onChanged,
    this.color,
    this.valueColor,
    this.glyph,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final String Function(int value) format;
  final ValueChanged<int> onChanged;

  /// The slider's (and [glyph]'s) colour; defaults to mana.
  final Color? color;

  /// The value's text colour; defaults to the primary text colour.
  final Color? valueColor;

  /// A pixel icon before the label, in [color].
  final PixelGlyph? glyph;

  /// The next value on the step grid above [value] (grid starts at [min]).
  static int stepUp(
    int value, {
    required int min,
    required int max,
    required int step,
  }) => (min + ((value - min) ~/ step + 1) * step).clamp(min, max);

  /// The next value on the step grid below [value] (grid starts at [min]).
  static int stepDown(
    int value, {
    required int min,
    required int max,
    required int step,
  }) {
    final offset = value - min;
    if (offset <= 0) return min;
    return (min + ((offset - 1) ~/ step) * step).clamp(min, max);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final current = value.clamp(min, max);
    final stepLabel = format(step);
    final accent = color ?? t.mana;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (glyph != null) ...[
              PixelIcon(glyph!, color: accent, size: 16),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(child: FieldLabel(label)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            _StepButton(
              icon: Icons.remove_rounded,
              tooltip: l10n.healthStepDown(stepLabel),
              onPressed: current > min
                  ? () => onChanged(
                      stepDown(current, min: min, max: max, step: step),
                    )
                  : null,
            ),
            Expanded(
              child: Text(
                format(current),
                textAlign: TextAlign.center,
                style: context.textStyles.stat.copyWith(
                  fontSize: 24,
                  color: valueColor ?? t.text,
                ),
              ),
            ),
            _StepButton(
              icon: Icons.add_rounded,
              tooltip: l10n.healthStepUp(stepLabel),
              onPressed: current < max
                  ? () => onChanged(
                      stepUp(current, min: min, max: max, step: step),
                    )
                  : null,
            ),
          ],
        ),
        SliderTheme(
          // Dozens of steps would read as a dotted line; the thumb and the
          // buttons carry the precision.
          data: SliderTheme.of(context)
              .copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
          child: Slider(
            value: current.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: ((max - min) / step).round(),
            label: format(current),
            semanticFormatterCallback: (v) => format(v.round()),
            activeColor: accent,
            onChanged: (v) {
              final snapped = min + ((v - min) / step).round() * step;
              if (snapped != current) onChanged(snapped.clamp(min, max));
            },
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton.outlined(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: t.text,
        disabledForegroundColor: t.muted,
        side: BorderSide(color: t.line),
        backgroundColor: t.surface,
      ),
    );
  }
}
