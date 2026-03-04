import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../models/expense_model.dart';

class FirebaseExpenseRepository implements ExpenseRepository {
  final FirebaseFirestore _firestore;

  FirebaseExpenseRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _expensesRef => _firestore.collection('expenses');

  @override
  Stream<List<Expense>> watchExpenses(String userId) {
    return _expensesRef.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final expenses = snapshot.docs
          .map((doc) => ExpenseModel.fromFirestore(doc))
          .toList();
      expenses.sort((a, b) => b.date.compareTo(a.date));
      return expenses;
    });
  }

  @override
  Stream<List<Expense>> watchExpensesByDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return _expensesRef.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final expenses = snapshot.docs
          .map((doc) => ExpenseModel.fromFirestore(doc))
          .where(
            (e) =>
                e.date.isAfter(
                  start.subtract(const Duration(milliseconds: 1)),
                ) &&
                e.date.isBefore(end.add(const Duration(milliseconds: 1))),
          )
          .toList();
      expenses.sort((a, b) => b.date.compareTo(a.date));
      return expenses;
    });
  }

  @override
  Future<void> addExpense(Expense expense) async {
    final model = ExpenseModel.fromDomain(expense);
    if (expense.id.isEmpty) {
      await _expensesRef.add(model.toFirestore());
    } else {
      await _expensesRef.doc(expense.id).set(model.toFirestore());
    }
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final model = ExpenseModel.fromDomain(expense);
    await _expensesRef.doc(expense.id).update(model.toFirestore());
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    await _expensesRef.doc(expenseId).delete();
  }
}
