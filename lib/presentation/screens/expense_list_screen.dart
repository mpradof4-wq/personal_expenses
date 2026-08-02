import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums/expense_category.dart';
import '../providers/expense_provider.dart';
import '../widgets/category_icon_label.dart';
import '../widgets/expense_card.dart';
import '../widgets/period_selector.dart';
import 'add_edit_expense_screen.dart';

class ExpenseListScreen extends ConsumerWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredAsync = ref.watch(filteredExpensesProvider);
    final category      = ref.watch(selectedCategoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          if (category != null)
            IconButton(
              icon:    const Icon(Icons.filter_list_off_rounded),
              tooltip: 'Clear filter',
              onPressed: () =>
                  ref.read(selectedCategoryProvider.notifier).state = null,
            ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 4),
          const PeriodSelector(),
          const SizedBox(height: 12),

          // Category filter chips
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _AllChip(selected: category == null),
                const SizedBox(width: 8),
                ...ExpenseCategory.values.map((cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: CategoryBadge(
                    category: cat,
                    selected: cat == category,
                    onTap: () {
                      final notifier =
                          ref.read(selectedCategoryProvider.notifier);
                      notifier.state = cat == category ? null : cat;
                    },
                  ),
                )),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // List
          Expanded(
            child: filteredAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error:   (e, _) => Center(child: Text('Error: $e')),
              data:    (expenses) {
                if (expenses.isEmpty) {
                  return const _EmptyState();
                }
                return ListView.builder(
                  padding:      const EdgeInsets.only(bottom: 80),
                  itemCount:    expenses.length,
                  itemBuilder:  (_, i) {
                    final expense = expenses[i];
                    return ExpenseCard(
                      expense:  expense,
                      onTap:    () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AddEditExpenseScreen(expense: expense),
                        ),
                      ),
                      onDelete: () => _confirmDelete(context, ref, expense.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AddEditExpenseScreen(),
          ),
        ),
        icon:  const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title:   const Text('Delete expense?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(expenseListProvider.notifier).remove(id);
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _AllChip extends StatelessWidget {
  final bool selected;
  const _AllChip({required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: selected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        'All',
        style: TextStyle(
          color:      selected ? Colors.white : null,
          fontWeight: FontWeight.w600,
          fontSize:   13,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No expenses yet',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + to add your first expense',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
