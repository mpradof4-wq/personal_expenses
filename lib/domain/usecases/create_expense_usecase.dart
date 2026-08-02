import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class CreateExpenseUseCase {
  final ExpenseRepository _repository;
  const CreateExpenseUseCase(this._repository);

  Future<void> call(Expense expense) => _repository.addExpense(expense);
}
