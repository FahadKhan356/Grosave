import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/pantry_repository.dart';
import '../../domain/repositories/grocery_repository.dart';
import '../../domain/repositories/expense_repository.dart';

import '../../data/repositories/firebase_pantry_repository.dart';
import '../../data/repositories/firebase_grocery_repository.dart';
import '../../data/repositories/firebase_expense_repository.dart';

import 'firebase_providers.dart';

import '../../data/repositories/firebase_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository(ref.watch(firebaseAuthProvider));
});

final pantryRepositoryProvider = Provider<PantryRepository>((ref) {
  return FirebasePantryRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

final groceryRepositoryProvider = Provider<GroceryRepository>((ref) {
  return FirebaseGroceryRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return FirebaseExpenseRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});
