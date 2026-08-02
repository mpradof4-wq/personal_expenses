import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/enums/expense_category.dart';
import '../../core/enums/recurrence_period.dart';
import '../../domain/entities/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/category_icon_label.dart';

class AddEditExpenseScreen extends ConsumerStatefulWidget {
  final Expense? expense;
  const AddEditExpenseScreen({super.key, this.expense});

  @override
  ConsumerState<AddEditExpenseScreen> createState() =>
      _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends ConsumerState<AddEditExpenseScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _amountCtrl     = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  late ExpenseCategory    _category;
  late RecurrencePeriod   _period;
  late DateTime           _date;
  bool _saving = false;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _category    = e?.category    ?? ExpenseCategory.others;
    _period      = e?.period      ?? ref.read(selectedPeriodProvider);
    _date        = e?.date        ?? DateTime.now();
    if (e != null) {
      _amountCtrl.text      = e.amount.toStringAsFixed(2);
      _descriptionCtrl.text = e.description;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final notifier = ref.read(expenseListProvider.notifier);
    final amount   = double.parse(_amountCtrl.text.replaceAll(',', '.'));

    try {
      if (_isEditing) {
        await notifier.edit(widget.expense!.copyWith(
          amount:      amount,
          category:    _category,
          description: _descriptionCtrl.text.trim(),
          date:        _date,
          period:      _period,
        ));
      } else {
        await notifier.add(notifier.buildNew(
          amount:      amount,
          category:    _category,
          description: _descriptionCtrl.text.trim(),
          date:        _date,
          period:      _period,
        ));
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context:      context,
      initialDate:  _date,
      firstDate:    DateTime(2000),
      lastDate:     DateTime(2100),
      builder:      (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
            primary: AppColors.primary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Expense' : 'New Expense'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Amount ──────────────────────────────────────────────
            TextFormField(
              controller:  _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText:   'Amount',
                prefixText:  '\$ ',
                prefixStyle: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter an amount';
                final parsed = double.tryParse(v.replaceAll(',', '.'));
                if (parsed == null || parsed <= 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // ── Description ─────────────────────────────────────────
            TextFormField(
              controller:  _descriptionCtrl,
              decoration:  const InputDecoration(labelText: 'Description (optional)'),
              textCapitalization: TextCapitalization.sentences,
              maxLength:   100,
            ),
            const SizedBox(height: 4),

            // ── Category picker ─────────────────────────────────────
            Text('Category', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ExpenseCategory.values.map((cat) {
                return CategoryBadge(
                  category: cat,
                  selected: cat == _category,
                  onTap:    () => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ── Period ──────────────────────────────────────────────
            Text('Period', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: RecurrencePeriod.values.map((p) {
                final selected = p == _period;
                return ChoiceChip(
                  label:    Text(p.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _period = p),
                  selectedColor:     AppColors.primary,
                  labelStyle: TextStyle(
                    color:      selected ? Colors.white : null,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ── Date ────────────────────────────────────────────────
            Text('Date', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            InkWell(
              onTap:        _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color:        theme.inputDecorationTheme.fillColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.brightness == Brightness.light
                        ? Colors.grey.shade200
                        : const Color(0xFF3A3D55),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Text(
                      DateFormat('MMMM d, y').format(_date),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),

            // ── Submit ──────────────────────────────────────────────
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width:  22,
                      child:  CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(_isEditing ? 'Save Changes' : 'Add Expense'),
            ),
          ],
        ),
      ),
    );
  }
}
