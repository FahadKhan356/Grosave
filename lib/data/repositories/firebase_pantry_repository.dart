import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/pantry_item.dart';
import '../../domain/repositories/pantry_repository.dart';
import '../models/pantry_item_model.dart';

class FirebasePantryRepository implements PantryRepository {
  final FirebaseFirestore _firestore;

  FirebasePantryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _pantryRef => _firestore.collection('pantry_items');

  @override
  Stream<List<PantryItem>> watchPantryItems(String userId) {
    return _pantryRef.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .map((doc) => PantryItemModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<PantryItem?> getPantryItem(String itemId) async {
    final doc = await _pantryRef.doc(itemId).get();
    if (doc.exists) {
      return PantryItemModel.fromFirestore(doc);
    }
    return null;
  }

  @override
  Future<void> addPantryItem(PantryItem item) async {
    final model = PantryItemModel.fromDomain(item);
    if (item.id.isEmpty) {
      await _pantryRef.add(model.toFirestore());
    } else {
      await _pantryRef.doc(item.id).set(model.toFirestore());
    }
  }

  @override
  Future<void> updatePantryItem(PantryItem item) async {
    final model = PantryItemModel.fromDomain(item);
    await _pantryRef.doc(item.id).update(model.toFirestore());
  }

  @override
  Future<void> deletePantryItem(String itemId) async {
    await _pantryRef.doc(itemId).delete();
  }

  @override
  Future<PantryItem?> findByBarcode(String barcode, String userId) async {
    final snapshot = await _pantryRef
        .where('userId', isEqualTo: userId)
        .where('barcode', isEqualTo: barcode)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return PantryItemModel.fromFirestore(snapshot.docs.first);
    }
    return null;
  }
}
