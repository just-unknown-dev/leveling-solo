import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../domain/food/food_model.dart';
import 'food_format.dart';

/// The health colour as a soft fill over a surface (selected chips, the
/// round add buttons).
Color healthTint(AppTokens t) => Color.alphaBlend(
  t.areaHealth.withValues(alpha: t.isNight ? 0.16 : 0.13),
  t.surface,
);

/// The health colour for small numbers: in Night it is lifted toward the
/// text colour so it stays crisp on dark surfaces.
Color healthNumberColor(AppTokens t) =>
    t.isNight ? Color.lerp(t.areaHealth, t.text, 0.2)! : t.areaHealth;

/// What an amount or quick add sheet is for.
enum FoodSheetMode {
  /// Picking a food: "Add to plate" or "Log just this".
  add,

  /// Changing a food on the plate: "Update" or "Remove".
  editPlate,

  /// Changing a logged food: "Save" or "Delete".
  editLogged,
}

/// What the person chose in a food sheet.
enum FoodSheetAction { addToPlate, logNow, save, remove, editFood }

/// A food sheet's outcome: the [action] and, except for removing, the item
/// with its chosen amount.
@immutable
class FoodSheetResult {
  const FoodSheetResult(this.action, [this.item]);

  final FoodSheetAction action;
  final PlateItem? item;
}

/// Opens a food sheet: scrollable, clear of the keyboard, on the surface
/// colour with a drag handle.
Future<T?> showFoodSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.tokens.surface,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.lg),
        child: builder(context),
      ),
    ),
  );
}

/// The two buttons at the foot of a food sheet, by [mode]: a filled main
/// action over a quieter second one.
class FoodSheetButtons extends StatelessWidget {
  const FoodSheetButtons({
    super.key,
    required this.mode,
    required this.onPrimary,
    required this.onSecondary,
  });

  final FoodSheetMode mode;

  /// Null disables the main action (e.g. no amount yet).
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final (primary, secondary) = switch (mode) {
      FoodSheetMode.add => (l10n.foodAddToPlate, l10n.foodLogJustThis),
      FoodSheetMode.editPlate => (l10n.foodUpdate, l10n.foodRemove),
      FoodSheetMode.editLogged => (l10n.commonSave, l10n.commonDelete),
    };
    final removing = mode != FoodSheetMode.add;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          style: AreaButtons.filled(context, t.areaHealth),
          onPressed: onPrimary,
          child: Text(primary),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: removing ? t.danger : healthNumberColor(t),
          ),
          onPressed: onSecondary,
          child: Text(secondary),
        ),
      ],
    );
  }
}

/// A chip in the health colour for picking one option (a size, a measure,
/// a meal): a soft fill, a firm edge and a tick when selected. At least
/// 44 px tall; [detail] (a weight) follows the label in a quieter tone.
class HealthChoiceChip extends StatelessWidget {
  const HealthChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.detail,
    this.icon,
  });

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onSelected;

  /// Shown before the label when not selected (the tick replaces it).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final base = Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 13);
    final shape = StadiumBorder(
      side: selected
          ? BorderSide(color: t.areaHealth, width: 1.5)
          : BorderSide(color: t.line),
    );
    final leading = selected ? Icons.check_rounded : icon;
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? healthTint(t) : t.surface,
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
                        color: selected ? healthNumberColor(t) : t.text2,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: label),
                            if (detail != null)
                              TextSpan(
                                text: '  $detail',
                                style: TextStyle(
                                  color: selected
                                      ? healthNumberColor(t)
                                      : t.muted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: base.copyWith(
                          color: t.text,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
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

/// A filter chip of the food search: the health colour filled in when
/// selected. 44 px tall.
class HealthFilterChip extends StatelessWidget {
  const HealthFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? t.areaHealth : t.line),
    );
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? t.areaHealth : t.surface,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onSelected,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? t.onMana : t.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The 44 px round "+" of a food row. After a press it shows a tick for a
/// moment, so a quick add is noticed without a pop-up.
class FoodAddButton extends StatefulWidget {
  const FoodAddButton({super.key, required this.name, required this.onPressed});

  /// The food's name, for the tooltip ("Add Rajma").
  final String name;
  final VoidCallback onPressed;

  @override
  State<FoodAddButton> createState() => _FoodAddButtonState();
}

class _FoodAddButtonState extends State<FoodAddButton> {
  Timer? _reset;
  bool _added = false;

  void _press() {
    widget.onPressed();
    _reset?.cancel();
    setState(() => _added = true);
    _reset = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return IconButton(
      tooltip: _added
          ? l10n.foodAdded(widget.name)
          : l10n.foodAddTooltip(widget.name),
      onPressed: _press,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(44),
        maximumSize: const Size.square(44),
        padding: EdgeInsets.zero,
        backgroundColor: _added ? t.areaHealth : healthTint(t),
        foregroundColor: _added ? t.onMana : healthNumberColor(t),
      ),
      icon: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        child: Icon(
          _added ? Icons.check_rounded : Icons.add_rounded,
          key: ValueKey(_added),
          size: 24,
        ),
      ),
    );
  }
}

/// A big calorie number with its unit or caption after it ("514 kcal on
/// this plate").
class BigKcal extends StatelessWidget {
  const BigKcal({super.key, required this.kcal, required this.caption});

  final double kcal;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Semantics(
      label: '${l10n.foodCount(kcal)} $caption',
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 6,
        children: [
          Text(
            l10n.foodCount(kcal),
            style: context.textStyles.statLarge.copyWith(
              fontSize: 32,
              color: t.text,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(
              caption,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(fontSize: 14, color: t.text2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Protein and fibre (in the health colour), carbs and fat, in four even
/// columns.
class NutrientGrid extends StatelessWidget {
  const NutrientGrid({super.key, required this.nutrients});

  final Nutrients nutrients;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final accent = healthNumberColor(t);
    final cells = [
      (l10n.healthProtein, nutrients.protein, accent),
      (l10n.foodFibre, nutrients.fiber, accent),
      (l10n.healthCarbs, nutrients.carbs, t.text),
      (l10n.healthFat, nutrients.fat, t.text),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < cells.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _NutrientCell(
              label: cells[i].$1,
              value: l10n.commonGramsText(l10n.foodGrams(cells[i].$2)),
              color: cells[i].$3,
            ),
          ),
        ],
      ],
    );
  }
}

class _NutrientCell extends StatelessWidget {
  const _NutrientCell({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: context.textStyles.stat.copyWith(
                fontSize: 16,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 2),
          // Long names ("Ballaststoffe") shrink rather than lose their ends.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              maxLines: 1,
              style: Theme.of(
                context,
              ).textTheme.labelSmall!.copyWith(color: t.text2),
            ),
          ),
        ],
      ),
    );
  }
}

extension on AppLocalizations {
  /// "7 g" from an already formatted number ("7", "2.5").
  String commonGramsText(String value) => foodAmount(value, foodUnitGram);
}
