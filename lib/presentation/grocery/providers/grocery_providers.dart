import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../domain/entities/grocery_item.dart';

final groceryListsProvider = StreamProvider<List<GroceryList>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value([]);
  }
  final repository = ref.watch(groceryRepositoryProvider);
  return repository.watchGroceryLists(user.id);
});

// A family provider to get items for a specific list
final groceryListItemsProvider =
    StreamProvider.family<List<GroceryItem>, String>((ref, listId) {
      final repository = ref.watch(groceryRepositoryProvider);
      return repository.watchGroceryItems(listId);
    });

// We can create a merged provider for the UI that combines lists and items
// But since streams don't merge perfectly in Riverpod easily without manual async behavior,
// a simpler approach is to read lists, and let individual list cards read their own items.
// I'll adjust the UI in grocery_lists_screen.dart to use this approach.
