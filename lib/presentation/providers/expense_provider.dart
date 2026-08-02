import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/enums/expense_category.dart';
import '../../core/enums/recurrence_period.dart';
import '../../domain/entities/expense.dart';
import '../../domain/usecases/get_expense_totals_usecase.dart';
import 'repository_provider.dart';

// ── Selected period (drives list + chart) ──────────────────────────────────
final selectedPeriodProvider =
    StateProvider<RecurrencePeriod>((_) => RecurrencePeriod.monthly);

// ── Selected category filter (null = all) ──────────────────────────────────
final selectedCategoryProvider =
    StateProvider<ExpenseCategory?>((_) => null);

// ── Expense list notifier ──────────────────────────────────────────────────
class ExpenseListNotifier extends AsyncNotifier<List<Expense>> {
  @override
  Future<List<Expense>> build() => _load();

  Future<List<Expense>> _load() {
    final period = ref.watch(selectedPeriodProvider);
    return ref.read(getByPeriodProvider).call(period);
  }

  Future<void> add(Expense expense) async {
    await ref.read(createExpenseProvider).call(expense);
    ref.invalidateSelf();
  }

  Future<void> edit(Expense expense) async {
    await ref.read(updateExpenseProvider).call(expense);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await ref.read(deleteExpenseProvider).call(id);
    ref.invalidateSelf();
  }

  Expense buildNew({
    required double amount,
    required ExpenseCategory category,
    required String description,
    required DateTime date,
    required RecurrencePeriod period,
  }) {
    return Expense(
      id:          const Uuid().v4(),
      amount:      amount,
      category:    category,
      description: description,
      date:        date,
      period:      period,
    );
  }
}

final expenseListProvider =
    AsyncNotifierProvider<ExpenseListNotifier, List<Expense>>(
  ExpenseListNotifier.new,
);

// ── Derived: filtered by category ─────────────────────────────────────────
final filteredExpensesProvider = Provider<AsyncValue<List<Expense>>>((ref) {
  final listAsync = ref.watch(expenseListProvider);
  final category  = ref.watch(selectedCategoryProvider);
  return listAsync.whenData(
    (list) => category == null
        ? list
        : list.where((e) => e.category == category).toList(),
  );
});

// ── Derived: totals for current period ────────────────────────────────────
final periodTotalsProvider = FutureProvider<ExpenseTotals>((ref) {
  final period = ref.watch(selectedPeriodProvider);
  return ref.watch(getTotalsProvider).call(period);
});

// ── All expenses (for summary screen, unfiltered) ─────────────────────────
final allExpensesProvider = FutureProvider<List<Expense>>((ref) {
  // Re-fetch whenever the list notifier invalidates.
  ref.watch(expenseListProvider);
  return ref.read(repositoryProvider).getAllExpenses();
});

final allTotalsProvider = FutureProvider<ExpenseTotals>((ref) {
  ref.watch(expenseListProvider);
  return ref.watch(getTotalsProvider).forAll();
});
