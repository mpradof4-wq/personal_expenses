import '../../core/enums/expense_category.dart';
import '../../core/enums/recurrence_period.dart';

class Expense {
  final String id;
  final double amount;
  final ExpenseCategory category;
  final String description;
  final DateTime date;
  final RecurrencePeriod period;

  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.period,
  });

  Expense copyWith({
    String? id,
    double? amount,
    ExpenseCategory? category,
    String? description,
    DateTime? date,
    RecurrencePeriod? period,
  }) {
    return Expense(
      id:          id          ?? this.id,
      amount:      amount      ?? this.amount,
      category:    category    ?? this.category,
      description: description ?? this.description,
      date:        date        ?? this.date,
      period:      period      ?? this.period,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Expense && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
