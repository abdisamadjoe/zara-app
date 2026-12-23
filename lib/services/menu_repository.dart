import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category.dart';
import '../models/food.dart';
import '../models/offer.dart';

class MenuRepository {
  MenuRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _categories => _db.collection('categories');
  CollectionReference<Map<String, dynamic>> get _foods => _db.collection('foods');
  CollectionReference<Map<String, dynamic>> get _offers => _db.collection('offers');

  // Categories

  Stream<List<FoodCategory>> watchCategories() =>
      _categories.orderBy('sortOrder').snapshots().map((s) => s.docs.map(FoodCategory.fromDoc).toList());

  Future<void> saveCategory(FoodCategory c) async {
    if (c.id.isEmpty) {
      final count = (await _categories.count().get()).count ?? 0;
      await _categories.add({...c.toMap(), 'sortOrder': count});
    } else {
      await _categories.doc(c.id).set(c.toMap(), SetOptions(merge: true));
    }
  }

  Future<void> reorderCategories(List<FoodCategory> ordered) {
    final batch = _db.batch();
    for (var i = 0; i < ordered.length; i++) {
      batch.update(_categories.doc(ordered[i].id), {'sortOrder': i});
    }
    return batch.commit();
  }

  Future<void> deleteCategory(String id) async {
    final used = await _foods.where('categoryId', isEqualTo: id).limit(1).get();
    if (used.docs.isNotEmpty) {
      throw Exception('Move or delete the foods in this category first.');
    }
    await _categories.doc(id).delete();
  }

  // Foods

  /// Every food, for the admin.
  Stream<List<Food>> watchAllFoods() =>
      _foods.orderBy('name').snapshots().map((s) => s.docs.map(Food.fromDoc).toList());

  /// What customers can order. Category and search filtering happen on the device:
  /// one restaurant's menu is small enough to load whole.
  Stream<List<Food>> watchAvailableFoods() => _foods
      .where('isAvailable', isEqualTo: true)
      .snapshots()
      .map((s) => s.docs.map(Food.fromDoc).toList()..sort((a, b) => a.name.compareTo(b.name)));

  Stream<Food?> watchFood(String id) => _foods.doc(id).snapshots().map((s) => s.exists ? Food.fromDoc(s) : null);

  Future<void> saveFood(Food f) async {
    if (f.id.isEmpty) {
      await _foods.add({...f.toMap(), 'createdAt': FieldValue.serverTimestamp()});
    } else {
      await _foods.doc(f.id).set(f.toMap(), SetOptions(merge: true));
    }
  }

  Future<void> setFoodAvailable(String id, bool available) => _foods.doc(id).update({'isAvailable': available});

  Future<void> deleteFood(String id) => _foods.doc(id).delete();

  // Offers

  Stream<List<Offer>> watchOffers() =>
      _offers.orderBy('endsAt', descending: true).snapshots().map((s) => s.docs.map(Offer.fromDoc).toList());

  Future<void> saveOffer(Offer o) =>
      o.id.isEmpty ? _offers.add(o.toMap()) : _offers.doc(o.id).set(o.toMap(), SetOptions(merge: true));

  Future<void> deleteOffer(String id) => _offers.doc(id).delete();
}
