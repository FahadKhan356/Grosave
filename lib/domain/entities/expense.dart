import 'package:equatable/equatable.dart';

enum ExpenseCategory { groceries, diningOut, delivery, snacks, other }

class Expense extends Equatable {
  final String id;
  final String userId;
  final double amount;
  final DateTime date;
  final ExpenseCategory category;
  final String? description;

  const Expense({
    required this.id,
    required this.userId,
    required this.amount,
    required this.date,
    this.category = ExpenseCategory.groceries,
    this.description,
  });

  Expense copyWith({
    String? id,
    String? userId,
    double? amount,
    DateTime? date,
    ExpenseCategory? category,
    String? description,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => [id, userId, amount, date, category, description];
}
