import '../../core/enums/expense_category.dart';
import '../../core/enums/recurrence_period.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/expense.dart';

class ExpenseModel {
  final String id;
  final double amount;
  final String category;
  final String description;
  final String date;
  final String period;

  const ExpenseModel({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.period,
  });

  factory ExpenseModel.fromEntity(Expense e) => ExpenseModel(
        id:          e.id,
        amount:      e.amount,
        category:    e.category.name,
        description: e.description,
        date:        AppDateUtils.toIso(e.date),
        period:      e.period.name,
      );

  factory ExpenseModel.fromMap(Map<String, dynamic> map) => ExpenseModel(
        id:          map['id'] as String,
        amount:      (map['amount'] as num).toDouble(),
        category:    map['category'] as String,
        description: map['description'] as String,
        date:        map['date'] as String,
        period:      map['period'] as String,
      );

  Map<String, dynamic> toMap() => {
        'id':          id,
        'amount':      amount,
        'category':    category,
        'description': description,
        'date':        date,
        'period':      period,
      };

  Expense toEntity() => Expense(
        id:          id,
        amount:      amount,
        category:    ExpenseCategory.values.firstWhere((c) => c.name == category),
        description: description,
        date:        AppDateUtils.fromIso(date),
        period:      RecurrencePeriod.values.firstWhere((p) => p.name == period),
      );
}
