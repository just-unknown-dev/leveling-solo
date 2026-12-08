import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_layout.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/hud_label.dart';
import '../../../../shared/widgets/readable_list_view.dart';
import '../../../../shared/widgets/undo_snackbar.dart';
import '../../state/meal_plan_controller.dart';
import '../food/food_widgets.dart';
import 'plan_format.dart';

/// The grocery list of a week, from the meal plan: foods to buy with how
/// much (summed and rounded up), dishes to cook with how many meals, and the
/// person's own items. Lines tick off; the list copies as plain text.
class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key, this.initialWeek});

  /// The week to show; the shopping week (next week at the weekend) when
  /// null.
  final IsoWeek? initialWeek;

  @override
  State<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends State<GroceryScreen> {
  final MealPlanController _plan = JustDi.get<MealPlanController>();
  late IsoWeek _week = widget.initialWeek ?? _plan.shoppingWeek;
  final TextEditingController _name = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final FocusNode _nameFocus = FocusNode();

  GroceryList? _list;
  int _request = 0;
  bool _adding = false;

  IsoWeek get _thisWeek => IsoWeek.of(_plan.today.value);

  @override
  void initState() {
    super.initState();
    // A change to the plan or the ticks, or a new day (the list runs from
    // today), rebuilds the list.
    _plan.revision.addListener(_reload);
    _plan.today.addListener(_reload);
    unawaited(_reload());
  }

  @override
  void dispose() {
    _plan.revision.removeListener(_reload);
    _plan.today.removeListener(_reload);
    _name.dispose();
    _amount.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  /// Builds the list of the shown week (the food library may still be
  /// loading); the last answer to arrive for the current week wins.
  Future<void> _reload() async {
    final request = ++_request;
    final list = await _plan.groceryFor(_week);
    if (!mounted || request != _request) return;
    setState(() => _list = list);
  }

  void _showWeek(IsoWeek week) {
    if (week == _week) return;
    setState(() => _week = week);
    unawaited(_reload());
  }

  Future<void> _tick(GroceryLine line) =>
      _plan.setGroceryChecked(_week, line, !line.checked);

  Future<void> _add() async {
    final name = _name.text.trim();
    if (name.isEmpty || _adding) return;
    setState(() => _adding = true);
    try {
      await _plan.addGroceryItem(_week, name, amount: _amount.text);
      _name.clear();
      _amount.clear();
      _nameFocus.requestFocus();
    } on ArgumentError {
      // Too long (the fields cap the length, so this is rare): keep it.
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _remove(GroceryLine line) async {
    final uid = line.uid;
    if (uid == null) return;
    final l10n = context.l10n;
    final undo = await _plan.deleteGroceryItem(uid);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: l10n.healthEntryRemoved(line.name),
      onUndo: undo,
    );
  }

  Future<void> _copy(GroceryList list) async {
    final l10n = context.l10n;
    await Clipboard.setData(ClipboardData(text: _plainText(l10n, list)));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.groceryCopied)));
  }

  /// The list as plain text for a message or a notes app; ticked lines are
  /// marked "✓".
  static String _plainText(AppLocalizations l10n, GroceryList list) {
    final out = StringBuffer(
      '${l10n.groceryTitle} · ${l10n.planWeekRange(list.week)}',
    );
    void section(
      String title,
      List<GroceryLine> lines,
      String? Function(GroceryLine) detail,
    ) {
      if (lines.isEmpty) return;
      out
        ..writeln()
        ..writeln()
        ..write(title);
      for (final line in lines) {
        final extra = detail(line);
        out
          ..writeln()
          ..write(line.checked ? '✓ ' : '- ')
          ..write(line.name)
          ..write(extra == null || extra.isEmpty ? '' : ' $extra');
      }
    }

    section(
      l10n.groceryToBuy,
      list.buy,
      (line) => line.amount == null ? null : l10n.groceryAmount(line.amount!),
    );
    section(
      l10n.groceryToCook,
      list.cook,
      (line) => '(${l10n.groceryMeals(line.times)})',
    );
    section(l10n.groceryMine, list.mine, (line) => line.note);
    return out.toString();
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    final ready = list != null && list.week == _week;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            // Wide windows keep the week toggle at a readable width in the
            // middle, over the list.
            const page = AppLayout.readable + 2 * AppSpacing.lg;
            final toggle = _WeekToggle(
              thisWeek: _thisWeek,
              shown: _week,
              onSelect: _showWeek,
            );
            return Column(
              children: [
                _header(context, ready ? list : null),
                if (box.maxWidth > page)
                  Center(
                    child: SizedBox(width: page, child: toggle),
                  )
                else
                  toggle,
                Expanded(
                  child: ready ? _body(context, list) : const _Loading(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header(BuildContext context, GroceryList? list) {
    final t = context.tokens;
    final l10n = context.l10n;
    final canCopy = list != null && !list.isEmpty;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(44),
              foregroundColor: t.text,
            ),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: HudLabel(
                    l10n.planWeekRange(_week),
                    color: healthNumberColor(t),
                  ),
                ),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.groceryTitle,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.titleLarge!
                          .copyWith(color: t.text),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: OutlinedButton.icon(
              onPressed: canCopy ? () => _copy(list) : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                backgroundColor: t.surface,
              ),
              icon: const Icon(Icons.content_copy_rounded, size: 16),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.groceryCopy, maxLines: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, GroceryList list) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final planned = list.buy.isNotEmpty || list.cook.isNotEmpty;
    final note = list.from == _plan.today.value
        ? l10n.groceryNoteToday(l10n.planWeekday(list.to))
        : l10n.groceryNoteWeek(
            l10n.planWeekday(list.from),
            l10n.planWeekday(list.to),
          );
    return ReadableListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        if (!planned)
          _EmptyWeek(
            onOpenPlan: () => context.go(
              Routes.mealPlanAt(
                list.week.monday.isBefore(_plan.today.value)
                    ? _plan.today.value
                    : list.week.monday,
              ),
            ),
          ),
        if (list.buy.isNotEmpty) ...[
          _SectionHeading(title: l10n.groceryToBuy, lines: list.buy),
          _LinesCard(
            children: [
              for (final line in list.buy)
                _GroceryRow(
                  key: ValueKey(line.key),
                  line: line,
                  trailing: _Amount(l10n.groceryAmount(line.amount!)),
                  onTick: () => _tick(line),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (list.cook.isNotEmpty) ...[
          _SectionHeading(title: l10n.groceryToCook, lines: list.cook),
          _LinesCard(
            children: [
              for (final line in list.cook)
                _GroceryRow(
                  key: ValueKey(line.key),
                  line: line,
                  trailing: Text(
                    l10n.groceryMeals(line.times),
                    style: text.bodySmall!.copyWith(
                      fontSize: 13,
                      color: t.text2,
                    ),
                  ),
                  onTick: () => _tick(line),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _SectionHeading(title: l10n.groceryMine, lines: list.mine),
        _LinesCard(
          children: [
            for (final line in list.mine)
              _GroceryRow(
                key: ValueKey(line.key),
                line: line,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (line.note case final note? when note.isNotEmpty)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 96),
                        child: Text(
                          note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: text.bodySmall!.copyWith(
                            fontSize: 13,
                            color: t.text2,
                          ),
                        ),
                      ),
                    IconButton(
                      tooltip: l10n.groceryRemove(line.name),
                      onPressed: () => _remove(line),
                      color: t.muted,
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(44),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                onTick: () => _tick(line),
              ),
            _AddRow(
              name: _name,
              amount: _amount,
              nameFocus: _nameFocus,
              busy: _adding,
              onAdd: _add,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (planned)
          Text(
            note,
            textAlign: TextAlign.center,
            style: text.bodySmall!.copyWith(fontSize: 12, color: t.muted),
          ),
      ],
    );
  }
}

/// "This week" and "Next week" as one segmented control.
class _WeekToggle extends StatelessWidget {
  const _WeekToggle({
    required this.thisWeek,
    required this.shown,
    required this.onSelect,
  });

  final IsoWeek thisWeek;
  final IsoWeek shown;
  final ValueChanged<IsoWeek> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    Widget segment(String label, IsoWeek week) {
      final selected = week == shown;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: Material(
            color: selected ? t.surface : Colors.transparent,
            elevation: 0,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => onSelect(week),
              borderRadius: BorderRadius.circular(20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: selected ? Border.all(color: t.line) : null,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.labelLarge!
                              .copyWith(
                                fontSize: 13,
                                color: selected ? t.text : t.text2,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                        ),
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.raised,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Row(
            children: [
              segment(l10n.groceryThisWeek, thisWeek),
              segment(l10n.groceryNextWeek, thisWeek.next),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section's HUD heading, with how many of its lines are ticked.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.lines});

  final String title;
  final List<GroceryLine> lines;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final ticked = lines.where((l) => l.checked).length;
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: AppSpacing.sm),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: 2,
        children: [
          Semantics(header: true, child: HudLabel(title, color: t.text2)),
          if (lines.isNotEmpty)
            Text(
              l10n.groceryTicked(ticked, lines.length),
              style: Theme.of(context).textTheme.bodySmall!
                  .copyWith(fontSize: 12, color: t.muted),
            ),
        ],
      ),
    );
  }
}

/// Lines in one rounded card, divided by hairlines.
class _LinesCard extends StatelessWidget {
  const _LinesCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// One line: a tick box, the name (struck through once ticked) and what
/// goes with it on the right. The whole row ticks.
class _GroceryRow extends StatelessWidget {
  const _GroceryRow({
    super.key,
    required this.line,
    required this.trailing,
    required this.onTick,
  });

  final GroceryLine line;
  final Widget trailing;
  final VoidCallback onTick;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final checked = line.checked;
    return MergeSemantics(
      child: InkWell(
        onTap: onTick,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(6, 2, 10, 2),
            child: Row(
              children: [
                Checkbox(
                  value: checked,
                  onChanged: (_) => onTick(),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  fillColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? t.areaHealth
                        : Colors.transparent,
                  ),
                  side: BorderSide(color: t.muted, width: 1.5),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    line.name,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontSize: 15,
                      color: checked ? t.muted : t.text,
                      decoration: checked ? TextDecoration.lineThrough : null,
                      decorationColor: t.muted,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                DefaultTextStyle.merge(
                  style: TextStyle(color: checked ? t.muted : null),
                  child: trailing,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An amount to buy, right-aligned in the stat face ("× 6", "1.5 L").
class _Amount extends StatelessWidget {
  const _Amount(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color;
    return Text(
      text,
      textAlign: TextAlign.end,
      style: context.textStyles.stat.copyWith(
        fontSize: 14,
        color: color ?? context.tokens.text,
      ),
    );
  }
}

/// Adds an item of the person's own: its name and an optional amount.
class _AddRow extends StatelessWidget {
  const _AddRow({
    required this.name,
    required this.amount,
    required this.nameFocus,
    required this.busy,
    required this.onAdd,
  });

  final TextEditingController name;
  final TextEditingController amount;
  final FocusNode nameFocus;
  final bool busy;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    InputDecoration plain(String hint) => InputDecoration(
      hintText: hint,
      isDense: true,
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 2, 4, 2),
      child: Row(
        children: [
          Icon(Icons.add_rounded, size: 20, color: healthNumberColor(t)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: name,
              focusNode: nameFocus,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                LengthLimitingTextInputFormatter(MealPlanLimits.maxNameLength),
              ],
              decoration: plain(l10n.groceryAddHint),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 84,
            child: TextField(
              controller: amount,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(
                  MealPlanLimits.maxAmountLength,
                ),
              ],
              decoration: plain(l10n.groceryAmountHint),
              onSubmitted: (_) => onAdd(),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: name,
            builder: (context, value, _) => IconButton(
              tooltip: l10n.groceryAdd,
              onPressed: busy || value.text.trim().isEmpty ? null : onAdd,
              color: healthNumberColor(t),
              style: IconButton.styleFrom(minimumSize: const Size.square(44)),
              icon: const Icon(Icons.arrow_upward_rounded, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nothing planned in the week: say so, and offer the meal plan.
class _EmptyWeek extends StatelessWidget {
  const _EmptyWeek({required this.onOpenPlan});

  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.md),
          Icon(Icons.shopping_basket_outlined, size: 32, color: t.muted),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.groceryEmpty,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: t.text2),
          ),
          TextButton(
            onPressed: onOpenPlan,
            style: TextButton.styleFrom(
              foregroundColor: healthNumberColor(t),
              minimumSize: const Size(0, 44),
            ),
            child: Text(l10n.planInviteAction),
          ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xxl),
    child: Align(
      alignment: Alignment.topCenter,
      child: CircularProgressIndicator(
        semanticsLabel: context.l10n.groceryLoading,
      ),
    ),
  );
}
