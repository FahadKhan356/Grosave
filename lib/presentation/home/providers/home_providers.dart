import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../domain/entities/expense.dart';

// Stream of expenses for the current month
final currentMonthExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value([]);
  }

  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

  final repository = ref.watch(expenseRepositoryProvider);
  return repository.watchExpensesByDateRange(user.id, startOfMonth, endOfMonth);
});

// Calculate total spend this month
final currentMonthTotalSpendProvider = Provider<double>((ref) {
  final expenses = ref.watch(currentMonthExpensesProvider).value ?? [];
  return expenses.fold(0.0, (sum, exp) => sum + exp.amount);
});
