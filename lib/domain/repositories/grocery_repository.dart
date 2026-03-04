import '../entities/grocery_item.dart';

abstract class GroceryRepository {
  /// Stream of all grocery lists for a user
  Stream<List<GroceryList>> watchGroceryLists(String userId);

  /// Get a single grocery list
  Future<GroceryList?> getGroceryList(String listId);

  /// Create a new grocery list
  Future<void> createGroceryList(GroceryList list);

  /// Update a grocery list
  Future<void> updateGroceryList(GroceryList list);

  /// Delete a grocery list and its items
  Future<void> deleteGroceryList(String listId);

  /// Stream of items for a specific list
  Stream<List<GroceryItem>> watchGroceryItems(String listId);

  /// Add a new item to a list
  Future<void> addGroceryItem(GroceryItem item);

  /// Update an existing item (e.g. mark as bought)
  Future<void> updateGroceryItem(GroceryItem item);

  /// Remove an item from a list
  Future<void> deleteGroceryItem(String itemId, String listId);
}
