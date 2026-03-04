import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/grocery_item.dart';

class GroceryListModel extends GroceryList {
  const GroceryListModel({
    required super.id,
    required super.userId,
    required super.name,
    required super.createdAt,
    super.isCompleted,
  });

  factory GroceryListModel.fromDomain(GroceryList list) {
    return GroceryListModel(
      id: list.id,
      userId: list.userId,
      name: list.name,
      createdAt: list.createdAt,
      isCompleted: list.isCompleted,
    );
  }

  factory GroceryListModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document data is null for GroceryList');
    }
    return GroceryListModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      isCompleted: data['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'createdAt': Timestamp.fromDate(createdAt),
      'isCompleted': isCompleted,
    };
  }
}
