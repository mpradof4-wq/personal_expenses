import '../entities/expense.dart';
import '../repositories/expense_repository.dart';
import '../../core/enums/expense_category.dart';
import '../../core/enums/recurrence_period.dart';

class ExpenseTotals {
  final double total;
  final Map<ExpenseCategory, double> byCategory;

  const ExpenseTotals({required this.total, required this.byCategory});
}

class GetExpenseTotalsUseCase {
  final ExpenseRepository _repository;
  const GetExpenseTotalsUseCase(this._repository);

  Future<ExpenseTotals> call(RecurrencePeriod period) async {
    final expenses = await _repository.getExpensesByPeriod(period);
    return _compute(expenses);
  }

  Future<ExpenseTotals> forAll() async {
    final expenses = await _repository.getAllExpenses();
    return _compute(expenses);
  }

  ExpenseTotals _compute(List<Expense> expenses) {
    final byCategory = <ExpenseCategory, double>{};
    double total = 0;
    for (final e in expenses) {
      total += e.amount;
      byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
    }
    return ExpenseTotals(total: total, byCategory: byCategory);
  }
}
