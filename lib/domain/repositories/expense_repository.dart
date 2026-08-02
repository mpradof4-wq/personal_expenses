import '../entities/expense.dart';
import '../../core/enums/expense_category.dart';
import '../../core/enums/recurrence_period.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getAllExpenses();
  Future<List<Expense>> getExpensesByPeriod(RecurrencePeriod period);
  Future<List<Expense>> getExpensesByCategory(ExpenseCategory category);
  Future<void> addExpense(Expense expense);
  Future<void> updateExpense(Expense expense);
  Future<void> deleteExpense(String id);
}
