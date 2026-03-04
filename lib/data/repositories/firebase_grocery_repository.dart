import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/grocery_item.dart';
import '../../domain/repositories/grocery_repository.dart';
import '../models/grocery_list_model.dart';
import '../models/grocery_item_model.dart';

class FirebaseGroceryRepository implements GroceryRepository {
  final FirebaseFirestore _firestore;

  FirebaseGroceryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _listsRef => _firestore.collection('grocery_lists');
  CollectionReference get _itemsRef => _firestore.collection('grocery_items');

  @override
  Stream<List<GroceryList>> watchGroceryLists(String userId) {
    return _listsRef.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final lists = snapshot.docs
          .map((doc) => GroceryListModel.fromFirestore(doc))
          .toList();
      lists.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return lists;
    });
  }

  @override
  Future<GroceryList?> getGroceryList(String listId) async {
    final doc = await _listsRef.doc(listId).get();
    if (doc.exists) {
      return GroceryListModel.fromFirestore(doc);
    }
    return null;
  }

  @override
  Future<void> createGroceryList(GroceryList list) async {
    final model = GroceryListModel.fromDomain(list);
    if (list.id.isEmpty) {
      await _listsRef.add(model.toFirestore());
    } else {
      await _listsRef.doc(list.id).set(model.toFirestore());
    }
  }

  @override
  Future<void> updateGroceryList(GroceryList list) async {
    final model = GroceryListModel.fromDomain(list);
    await _listsRef.doc(list.id).update(model.toFirestore());
  }

  @override
  Future<void> deleteGroceryList(String listId) async {
    // Delete the list
    await _listsRef.doc(listId).delete();
    // Delete all items belonging to this list
    final itemsSnapshot = await _itemsRef
        .where('listId', isEqualTo: listId)
        .get();
    final batch = _firestore.batch();
    for (var doc in itemsSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  @override
  Stream<List<GroceryItem>> watchGroceryItems(String listId) {
    return _itemsRef.where('listId', isEqualTo: listId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .map((doc) => GroceryItemModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<void> addGroceryItem(GroceryItem item) async {
    final model = GroceryItemModel.fromDomain(item);
    if (item.id.isEmpty) {
      await _itemsRef.add(model.toFirestore());
    } else {
      await _itemsRef.doc(item.id).set(model.toFirestore());
    }
  }

  @override
  Future<void> updateGroceryItem(GroceryItem item) async {
    final model = GroceryItemModel.fromDomain(item);
    await _itemsRef.doc(item.id).update(model.toFirestore());
  }

  @override
  Future<void> deleteGroceryItem(String itemId, String listId) async {
    await _itemsRef.doc(itemId).delete();
  }
}
