import 'package:equatable/equatable.dart';

enum ItemCategory {
  produce,
  dairy,
  meat,
  pantry,
  frozen,
  bakery,
  beverages,
  snacks,
  other,
}

class PantryItem extends Equatable {
  final String id;
  final String userId;
  final String name;
  final ItemCategory category;
  final double quantity;
  final String unit; // 'kg', 'pcs', 'liters', etc.
  final DateTime? expiryDate;
  final DateTime addedDate;
  final String? imageUrl;
  final String? barcode;

  const PantryItem({
    required this.id,
    required this.userId,
    required this.name,
    this.category = ItemCategory.other,
    this.quantity = 1.0,
    this.unit = 'pcs',
    this.expiryDate,
    required this.addedDate,
    this.imageUrl,
    this.barcode,
  });

  PantryItem copyWith({
    String? id,
    String? userId,
    String? name,
    ItemCategory? category,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    DateTime? addedDate,
    String? imageUrl,
    String? barcode,
  }) {
    return PantryItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expiryDate: expiryDate ?? this.expiryDate,
      addedDate: addedDate ?? this.addedDate,
      imageUrl: imageUrl ?? this.imageUrl,
      barcode: barcode ?? this.barcode,
    );
  }

  int get daysUntilExpiry {
    if (expiryDate == null) return 999;
    final now = DateTime.now();
    final dateOnly = DateTime(now.year, now.month, now.day);
    final expiryOnly = DateTime(
      expiryDate!.year,
      expiryDate!.month,
      expiryDate!.day,
    );
    return expiryOnly.difference(dateOnly).inDays;
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    category,
    quantity,
    unit,
    expiryDate,
    addedDate,
    imageUrl,
    barcode,
  ];
}
