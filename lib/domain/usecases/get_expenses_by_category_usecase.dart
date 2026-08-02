import '../entities/expense.dart';
import '../repositories/expense_repository.dart';
import '../../core/enums/expense_category.dart';

class GetExpensesByCategoryUseCase {
  final ExpenseRepository _repository;
  const GetExpensesByCategoryUseCase(this._repository);

  Future<List<Expense>> call(ExpenseCategory category) =>
      _repository.getExpensesByCategory(category);
}
