import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../domain/finance_framework.dart';
import '../state/finances_controller.dart';

/// Add income, an expense, or a transfer into savings / investments.
class TransactionEditorScreen extends StatefulWidget {
  const TransactionEditorScreen({super.key});

  @override
  State<TransactionEditorScreen> createState() =>
      _TransactionEditorScreenState();
}

class _TransactionEditorScreenState extends State<TransactionEditorScreen> {
  bool _saving = false;
  final FinancesController _controller = JustDi.get<FinancesController>();
  final _formKey = GlobalKey<FormState>();

  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _customTag = TextEditingController();

  TransactionKind _kind = TransactionKind.expense;
  FinanceCategory _category = FinanceCategory.food;
  String? _subcategory;
  final Set<String> _selectedTags = <String>{};
  bool _kindInitialized = false;

  String get _currency => _controller.currencyCode.value;

  @override
  void initState() {
    super.initState();
    _applyKind(_kind);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize the kind from the route query (?kind=income|expense|transfer).
    if (!_kindInitialized) {
      _kindInitialized = true;
      final param = GoRouterState.of(context).uri.queryParameters['kind'];
      final kind = TransactionKind.tryParse(param);
      if (kind != null) _applyKind(kind);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _customTag.dispose();
    super.dispose();
  }

  /// Switches the kind and resets the category to the first unlocked one for
  /// it, so an income is never saved under an expense category.
  void _applyKind(TransactionKind kind) {
    _kind = kind;
    final all = FinanceCategory.forKind(kind);
    _category = all.firstWhere(
      _controller.isCategoryUnlocked,
      orElse: () => all.first,
    );
    _syncSelectionForCategory();
  }

  void _syncSelectionForCategory() {
    final subcategories = _controller.subcategoriesFor(_category);
    if (subcategories.isEmpty) {
      _subcategory = null;
    } else if (_subcategory == null || !subcategories.contains(_subcategory)) {
      _subcategory = subcategories.first;
    }
  }

  void _addCustomTag() {
    final tag = _customTag.text.trim().replaceAll('#', '');
    if (tag.isEmpty) return;
    setState(() {
      _selectedTags.add(tag);
      _customTag.clear();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _submit();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = Money.tryParse(_amount.text, _currency)!;
    final isLocked = !_controller.isCategoryUnlocked(_category);
    final wouldExceedCap =
        _kind == TransactionKind.expense &&
        _controller.wouldExceedCap(_category, amount);

    // Soft guard: logging is always allowed, but flag what hurts the level.
    if (isLocked || wouldExceedCap) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => _CapWarningDialog(
          controller: _controller,
          isLocked: isLocked,
          category: _category,
        ),
      );
      if (proceed != true) return;
    }

    await _controller.addTransaction(
      category: _category,
      amount: amount,
      subcategory: _subcategory ?? '',
      tags: _selectedTags.toList(growable: false),
      note: _note.text.trim(),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = FinanceCategory.forKind(_kind);
    final subcategories = _controller.subcategoriesFor(_category);
    final popularTags = _controller.popularTagsFor(_category);
    final digits = CurrencyUnits.minorDigits(_currency);
    final l10n = context.l10n;
    return Scaffold(
      appBar: CustomAppBar(title: l10n.financeAddTransactionTitle),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            96,
          ),
          children: [
            SegmentedButton<TransactionKind>(
              segments: [
                for (final kind in TransactionKind.values)
                  ButtonSegment(
                    value: kind,
                    label: Text(kind.title),
                    icon: Icon(kind.icon),
                  ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _applyKind(s.first)),
            ),
            if (_kind == TransactionKind.transfer) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.financeTransferExplainer,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _amount,
              keyboardType: TextInputType.numberWithOptions(
                decimal: digits > 0,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
              ],
              decoration: InputDecoration(
                labelText: l10n.financeAmountLabel,
                prefixText: '${_controller.currencySymbol} ',
                helperText: _currency,
              ),
              validator: (v) {
                final money = Money.tryParse(v ?? '', _currency);
                if (money == null) {
                  return digits == 0
                      ? l10n.financeAmountWholeError
                      : l10n.financeAmountDecimalsError(digits);
                }
                if (!money.isPositive) return l10n.financeAmountPositiveError;
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            FieldLabel(l10n.financeCategoryLabel),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final c in categories)
                  _CategoryChip(
                    category: c,
                    unlocked: _controller.isCategoryUnlocked(c),
                    minLevel: _controller.minLevelFor(c),
                    selected: _category == c,
                    onTap: () => setState(() {
                      _category = c;
                      _syncSelectionForCategory();
                    }),
                  ),
              ],
            ),
            if (subcategories.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                key: ValueKey(_category),
                initialValue: _subcategory,
                decoration: InputDecoration(
                  labelText: l10n.financeSubcategoryLabel,
                ),
                items: [
                  for (final sub in subcategories)
                    DropdownMenuItem(value: sub, child: Text(sub)),
                ],
                onChanged: (value) => setState(() => _subcategory = value),
              ),
            ],
            if (popularTags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              FieldLabel(l10n.financePopularTags),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final tag in popularTags)
                    FilterChip(
                      label: Text(tag),
                      selected: _selectedTags.contains(tag),
                      onSelected: (selected) => setState(() {
                        if (selected) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _customTag,
                    maxLength: 24,
                    decoration: InputDecoration(
                      labelText: l10n.financeCustomTagLabel,
                      hintText: l10n.financeCustomTagHint,
                      counterText: '',
                    ),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _addCustomTag(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: _addCustomTag,
                  child: Text(l10n.commonAdd),
                ),
              ],
            ),
            if (_selectedTags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final tag in _selectedTags)
                    InputChip(
                      label: Text(tag),
                      onDeleted: () =>
                          setState(() => _selectedTags.remove(tag)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _note,
              decoration: InputDecoration(
                labelText: l10n.financeNoteLabel,
                hintText: l10n.financeNoteHint,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: _kind.color,
                foregroundColor: AppColors.onColor,
              ),
              child: Text(switch (_kind) {
                TransactionKind.income => l10n.financeAddIncome,
                TransactionKind.expense => l10n.financeAddExpense,
                TransactionKind.transfer => l10n.financeAddSavings,
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.unlocked,
    required this.minLevel,
    required this.selected,
    required this.onTap,
  });

  final FinanceCategory category;
  final bool unlocked;
  final int minLevel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(category.title),
          if (!unlocked) ...[
            const SizedBox(width: 4),
            const Icon(Icons.lock_rounded, size: 13),
          ],
        ],
      ),
      avatar: Icon(category.icon, size: 16),
      selected: selected,
      tooltip: unlocked
          ? null
          : context.l10n.financeCategoryLockedTooltip(minLevel),
      onSelected: (_) => onTap(),
    );
  }
}

class _CapWarningDialog extends StatelessWidget {
  const _CapWarningDialog({
    required this.controller,
    required this.isLocked,
    required this.category,
  });

  final FinancesController controller;
  final bool isLocked;
  final FinanceCategory category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final level = controller.financeLevel.value;
    final cap = controller.capFor(category);
    final title = isLocked
        ? l10n.financeLockedCategoryTitle(
            category.title,
            controller.minLevelFor(category),
          )
        : l10n.financeCapReachedTitle;
    final body = isLocked
        ? l10n.financeLockedCategoryBody(level)
        : l10n.financeCapReachedBody(
            category.title,
            cap == null ? '—' : controller.format(cap, compact: true),
            level,
          );

    return AlertDialog(
      title: Text(title),
      content: Text(body, style: const TextStyle(height: 1.5)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.financeCapReview),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.financeCapLogAnyway),
        ),
      ],
    );
  }
}
