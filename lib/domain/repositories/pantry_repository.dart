import '../entities/pantry_item.dart';

abstract class PantryRepository {
  /// Stream of all pantry items for the current user
  Stream<List<PantryItem>> watchPantryItems(String userId);

  /// Get a single pantry item
  Future<PantryItem?> getPantryItem(String itemId);

  /// Add a new item to the pantry
  Future<void> addPantryItem(PantryItem item);

  /// Update an existing item
  Future<void> updatePantryItem(PantryItem item);

  /// Remove an item from the pantry
  Future<void> deletePantryItem(String itemId);

  /// Check if a barcode already exists in the pantry
  Future<PantryItem?> findByBarcode(String barcode, String userId);
}
