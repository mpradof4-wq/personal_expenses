import '../entities/expense.dart';
import '../repositories/expense_repository.dart';
import '../../core/enums/recurrence_period.dart';

class GetExpensesByPeriodUseCase {
  final ExpenseRepository _repository;
  const GetExpensesByPeriodUseCase(this._repository);

  Future<List<Expense>> call(RecurrencePeriod period) =>
      _repository.getExpensesByPeriod(period);
}
