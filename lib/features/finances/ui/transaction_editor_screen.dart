import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_spacing.dart';
import '../data/money_transaction.dart';
import '../domain/finance_framework.dart';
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

  TransactionType _type = TransactionType.expense;
  TransactionCategory _category = TransactionCategory.food;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _onTypeChanged(TransactionType type) {
    setState(() {
      _type = type;
      // Reset to the first category valid for the new type.
      _category = TransactionCategory.forType(type).first;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final transaction = MoneyTransaction(
      amount: double.tryParse(_amount.text.trim()) ?? 0,
      type: _type,
      category: _category,
      note: _note.text.trim(),
    );
    await _controller.addTransaction(transaction);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = TransactionCategory.forType(_type);
    return Scaffold(
      appBar: AppBar(title: const Text('Add transaction')),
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
            SegmentedButton<TransactionType>(
              segments: [
                for (final t in TransactionType.values)
                  ButtonSegment(
                    value: t,
                    label: Text(t.title),
                    icon: Icon(t.icon),
                  ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => _onTypeChanged(s.first),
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
                  ChoiceChip(
                    label: Text(c.title),
                    avatar: Icon(c.icon, size: 16),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. Lunch with team',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: const Text('Add to log')),
          ],
        ),
      ),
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
