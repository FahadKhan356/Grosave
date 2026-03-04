import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/pantry_item.dart';

class PantryItemModel extends PantryItem {
  const PantryItemModel({
    required super.id,
    required super.userId,
    required super.name,
    super.category,
    super.quantity,
    super.unit,
    super.expiryDate,
    required super.addedDate,
    super.imageUrl,
    super.barcode,
  });

  factory PantryItemModel.fromDomain(PantryItem item) {
    return PantryItemModel(
      id: item.id,
      userId: item.userId,
      name: item.name,
      category: item.category,
      quantity: item.quantity,
      unit: item.unit,
      expiryDate: item.expiryDate,
      addedDate: item.addedDate,
      imageUrl: item.imageUrl,
      barcode: item.barcode,
    );
  }

  factory PantryItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Document data is null for PantryItem');
    }
    return PantryItemModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      category: ItemCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => ItemCategory.other,
      ),
      quantity: (data['quantity'] ?? 1.0).toDouble(),
      unit: data['unit'] ?? 'pcs',
      expiryDate: data['expiryDate'] != null
          ? (data['expiryDate'] as Timestamp).toDate()
          : null,
      addedDate: data['addedDate'] != null
          ? (data['addedDate'] as Timestamp).toDate()
          : DateTime.now(),
      imageUrl: data['imageUrl'],
      barcode: data['barcode'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'category': category.name,
      'quantity': quantity,
      'unit': unit,
      'expiryDate': expiryDate != null ? Timestamp.fromDate(expiryDate!) : null,
      'addedDate': Timestamp.fromDate(addedDate),
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (barcode != null) 'barcode': barcode,
    };
  }
}
