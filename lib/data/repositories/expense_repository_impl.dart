import '../../core/enums/expense_category.dart';
import '../../core/enums/recurrence_period.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_local_datasource.dart';
import '../models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDatasource _datasource;
  ExpenseRepositoryImpl(this._datasource);

  @override
  Future<List<Expense>> getAllExpenses() async {
    final models = await _datasource.fetchAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Expense>> getExpensesByPeriod(RecurrencePeriod period) async {
    final all   = await getAllExpenses();
    final range = AppDateUtils.rangeFor(period);
    return all.where((e) => range.contains(e.date)).toList();
  }

  @override
  Future<List<Expense>> getExpensesByCategory(ExpenseCategory category) async {
    final models = await _datasource.fetchByCategory(category.name);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addExpense(Expense expense) =>
      _datasource.insert(ExpenseModel.fromEntity(expense));

  @override
  Future<void> updateExpense(Expense expense) =>
      _datasource.update(ExpenseModel.fromEntity(expense));

  @override
  Future<void> deleteExpense(String id) => _datasource.delete(id);
}
