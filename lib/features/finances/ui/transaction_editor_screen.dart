import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../data/money_transaction.dart';
import '../domain/finance_framework.dart';
import '../domain/finance_categories.dart';
import '../state/finances_controller.dart';

/// Add an income or expense transaction.
class TransactionEditorScreen extends StatefulWidget {
  const TransactionEditorScreen({super.key});

  @override
  State<TransactionEditorScreen> createState() =>
      _TransactionEditorScreenState();
}

class _TransactionEditorScreenState extends State<TransactionEditorScreen> {
  final FinancesController _controller = JustDi.get<FinancesController>();
  final _formKey = GlobalKey<FormState>();

  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _customTag = TextEditingController();

  TransactionType _type = TransactionType.expense;
  TransactionCategory _category = TransactionCategory.food;
  String? _subcategory;
  final Set<String> _selectedTags = <String>{};
  bool _capWarningShown = false;
  bool _typeInitialized = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _customTag.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _syncSelectionForCategory();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize transaction type from route query parameter after widget is in tree
    if (!_typeInitialized) {
      _typeInitialized = true;
      final queryParams = GoRouterState.of(context).uri.queryParameters;
      final typeParam = queryParams['type'];
      if (typeParam == 'income') {
        _type = TransactionType.income;
        _syncSelectionForCategory();
      } else if (typeParam == 'expense') {
        _type = TransactionType.expense;
        _syncSelectionForCategory();
      }
    }
  }

  void _onTypeChanged(TransactionType type) {
    setState(() {
      _type = type;
      // Reset to the first unlocked category for the new type.
      final all = TransactionCategory.forType(type);
      final level = _controller.financeLevel.value;
      _category = all.firstWhere(
        (c) => FinanceCategoryPolicy.isUnlocked(level, type, c),
        orElse: () => all.first,
      );
      _syncSelectionForCategory();
      _capWarningShown = false;
    });
  }

  void _syncSelectionForCategory() {
    final subcategories = _controller.subcategoriesFor(_category);
    if (subcategories.isEmpty) {
      _subcategory = null;
      return;
    }
    if (_subcategory == null || !subcategories.contains(_subcategory)) {
      _subcategory = subcategories.first;
    }
  }

  void _addCustomTag() {
    final tag = _customTag.text.trim();
    if (tag.isEmpty) return;
    setState(() {
      _selectedTags.add(tag);
      _customTag.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amount.text.trim()) ?? 0;
    final isLocked = !_controller.isCategoryUnlocked(_type, _category);
    final wouldExceedCap =
        _type == TransactionType.expense &&
        _controller.wouldExceedCap(_category, amount);

    // Soft guard: warn about locked category or cap breach before saving.
    if ((isLocked || wouldExceedCap) && !_capWarningShown) {
      _capWarningShown = true;
      if (!mounted) return;
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => _CapWarningDialog(
          isLocked: isLocked,
          wouldExceedCap: wouldExceedCap,
          category: _category,
          level: _controller.financeLevel.value,
        ),
      );
      if (proceed != true) {
        _capWarningShown = false;
        return;
      }
    }

    final transaction = MoneyTransaction(
      amount: amount,
      type: _type,
      category: _category,
      subcategory: _subcategory ?? '',
      tags: _selectedTags.toList(growable: false),
      note: _note.text.trim(),
    );
    await _controller.addTransaction(transaction);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = TransactionCategory.forType(_type);
    final subcategories = _controller.subcategoriesFor(_category);
    final popularTags = _controller.popularTagsFor(
      type: _type,
      category: _category,
    );
    final level = _controller.financeLevel.value;
    return Scaffold(
      appBar: const CustomAppBar(title: 'Add transaction'),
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
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                    onPressed: () => _onTypeChanged(TransactionType.income),
                    icon: const Icon(Icons.trending_up_rounded),
                    label: const Text('Income'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                    ),
                    onPressed: () => _onTypeChanged(TransactionType.expense),
                    icon: const Icon(Icons.trending_down_rounded),
                    label: const Text('Expense'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Amount',
                hintText: 'e.g. 42.50',
              ),
              validator: (v) {
                final parsed = double.tryParse((v ?? '').trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter an amount greater than zero';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            const _Label('Category'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final c in categories)
                  _CategoryChip(
                    category: c,
                    type: _type,
                    level: level,
                    selected: _category == c,
                    onTap: () => setState(() {
                      _category = c;
                      _syncSelectionForCategory();
                      _capWarningShown = false;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            DropdownButtonFormField<String>(
              initialValue: _subcategory,
              decoration: const InputDecoration(
                labelText: 'Subcategory',
                helperText: 'Required',
              ),
              items: [
                for (final sub in subcategories)
                  DropdownMenuItem(value: sub, child: Text(sub)),
              ],
              onChanged: (value) => setState(() => _subcategory = value),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Select a subcategory';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            const _Label('Popular tags'),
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
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _customTag,
                    decoration: const InputDecoration(
                      labelText: 'Custom tag',
                      hintText: 'e.g. team lunch',
                    ),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _addCustomTag(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: _addCustomTag,
                  child: const Text('Add'),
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
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. Lunch with team',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: _type == TransactionType.expense
                    ? AppColors.danger
                    : AppColors.success,
                textStyle: const TextStyle(color: Colors.white),
              ),
              child: const Text('Add Transaction'),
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
    required this.type,
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final TransactionCategory category;
  final TransactionType type;
  final int level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = FinanceCategoryPolicy.isUnlocked(level, type, category);
    final minLevel = FinanceCategoryPolicy.minLevelFor(type, category);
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
      tooltip: unlocked ? null : 'Unlocks at Level $minLevel',
      onSelected: (_) => onTap(),
    );
  }
}

class _CapWarningDialog extends StatelessWidget {
  const _CapWarningDialog({
    required this.isLocked,
    required this.wouldExceedCap,
    required this.category,
    required this.level,
  });

  final bool isLocked;
  final bool wouldExceedCap;
  final TransactionCategory category;
  final int level;

  @override
  Widget build(BuildContext context) {
    final cap = FinanceCategoryPolicy.monthlyCapFor(level, category);
    final minLevel = FinanceCategoryPolicy.minLevelFor(
      TransactionType.expense,
      category,
    );

    final title = isLocked
        ? 'Category locked at level $level'
        : 'Monthly cap reached';
    final body = isLocked
        ? '${category.title} unlocks at Level $minLevel of the '
              'Progressive Financial Framework. Logging here anyway may '
              'work against your current financial objectives.'
        : '${category.title} has a monthly cap of ${cap != null ? cap.round().toString() : 'uncapped'} at level $level. '
              'You\'ve reached or will exceed that this month. Proceeding '
              'is allowed but consider reviewing your spending.';

    return AlertDialog(
      title: Text(title),
      content: Text(body, style: const TextStyle(height: 1.5)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Review'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Log anyway'),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
