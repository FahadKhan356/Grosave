import '../entities/expense.dart';

abstract class ExpenseRepository {
  /// Stream of all expenses for a user
  Stream<List<Expense>> watchExpenses(String userId);

  /// Stream of expenses for a user within a specific date range
  Stream<List<Expense>> watchExpensesByDateRange(
    String userId,
    DateTime start,
    DateTime end,
  );

  /// Add a new expense
  Future<void> addExpense(Expense expense);

  /// Update an existing expense
  Future<void> updateExpense(Expense expense);

  /// Delete an expense
  Future<void> deleteExpense(String expenseId);
}
