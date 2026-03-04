import 'package:equatable/equatable.dart';
import 'pantry_item.dart';

class GroceryItem extends Equatable {
  final String id;
  final String listId; // Which list it belongs to
  final String name;
  final ItemCategory category;
  final double quantity;
  final bool isBought;
  final double? estimatedPrice;

  const GroceryItem({
    required this.id,
    required this.listId,
    required this.name,
    this.category = ItemCategory.other,
    this.quantity = 1.0,
    this.isBought = false,
    this.estimatedPrice,
  });

  GroceryItem copyWith({
    String? id,
    String? listId,
    String? name,
    ItemCategory? category,
    double? quantity,
    bool? isBought,
    double? estimatedPrice,
  }) {
    return GroceryItem(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      isBought: isBought ?? this.isBought,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
    );
  }

  @override
  List<Object?> get props => [
    id,
    listId,
    name,
    category,
    quantity,
    isBought,
    estimatedPrice,
  ];
}

class GroceryList extends Equatable {
  final String id;
  final String userId;
  final String name;
  final DateTime createdAt;
  final bool isCompleted;

  const GroceryList({
    required this.id,
    required this.userId,
    required this.name,
    required this.createdAt,
    this.isCompleted = false,
  });

  GroceryList copyWith({
    String? id,
    String? userId,
    String? name,
    DateTime? createdAt,
    bool? isCompleted,
  }) {
    return GroceryList(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [id, userId, name, createdAt, isCompleted];
}
