import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/pantry_item.dart';
import '../../domain/entities/grocery_item.dart';

class GroceryItemModel extends GroceryItem {
  const GroceryItemModel({
    required super.id,
    required super.listId,
    required super.name,
    super.category,
    super.quantity,
    super.isBought,
    super.estimatedPrice,
  });

  factory GroceryItemModel.fromDomain(GroceryItem item) {
    return GroceryItemModel(
      id: item.id,
      listId: item.listId,
      name: item.name,
      category: item.category,
      quantity: item.quantity,
      isBought: item.isBought,
      estimatedPrice: item.estimatedPrice,
    );
  }

  factory GroceryItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document data is null for GroceryItem');
    }
    return GroceryItemModel(
      id: doc.id,
      listId: data['listId'] ?? '',
      name: data['name'] ?? '',
      category: ItemCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => ItemCategory.other,
      ),
      quantity: (data['quantity'] ?? 1.0).toDouble(),
      isBought: data['isBought'] ?? false,
      estimatedPrice: data['estimatedPrice'] != null
          ? (data['estimatedPrice'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'listId': listId,
      'name': name,
      'category': category.name,
      'quantity': quantity,
      'isBought': isBought,
      if (estimatedPrice != null) 'estimatedPrice': estimatedPrice,
    };
  }
}
