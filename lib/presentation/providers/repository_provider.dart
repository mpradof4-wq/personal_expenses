import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/expense_local_datasource.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/create_expense_usecase.dart';
import '../../domain/usecases/delete_expense_usecase.dart';
import '../../domain/usecases/get_expense_totals_usecase.dart';
import '../../domain/usecases/get_expenses_by_category_usecase.dart';
import '../../domain/usecases/get_expenses_by_period_usecase.dart';
import '../../domain/usecases/update_expense_usecase.dart';

final datasourceProvider = Provider<ExpenseLocalDatasource>(
  (_) => ExpenseLocalDatasource(),
);

final repositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepositoryImpl(ref.watch(datasourceProvider));
});

final createExpenseProvider = Provider((ref) =>
    CreateExpenseUseCase(ref.watch(repositoryProvider)));

final updateExpenseProvider = Provider((ref) =>
    UpdateExpenseUseCase(ref.watch(repositoryProvider)));

final deleteExpenseProvider = Provider((ref) =>
    DeleteExpenseUseCase(ref.watch(repositoryProvider)));

final getByPeriodProvider = Provider((ref) =>
    GetExpensesByPeriodUseCase(ref.watch(repositoryProvider)));

final getByCategoryProvider = Provider((ref) =>
    GetExpensesByCategoryUseCase(ref.watch(repositoryProvider)));

final getTotalsProvider = Provider((ref) =>
    GetExpenseTotalsUseCase(ref.watch(repositoryProvider)));
