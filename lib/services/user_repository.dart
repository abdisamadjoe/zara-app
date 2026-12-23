import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/address.dart';
import '../models/app_user.dart';

class UserRepository {
  UserRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> _addresses(String uid) => _users.doc(uid).collection('addresses');
  CollectionReference<Map<String, dynamic>> _favorites(String uid) => _users.doc(uid).collection('favorites');

  Stream<AppUser?> watchUser(String uid) =>
      _users.doc(uid).snapshots().map((s) => s.exists ? AppUser.fromDoc(s) : null);

  Future<void> createCustomer(AppUser user) => _users.doc(user.uid).set(user.toNewCustomerMap());

  Future<void> updateProfile(String uid, {required String name, required String phone, required String email}) =>
      _users.doc(uid).update({'name': name.trim(), 'phone': phone.trim(), 'email': email.trim()});

  Future<void> setAvatar(String uid, String avatar) => _users.doc(uid).update({'avatar': avatar});

  Future<void> addFcmToken(String uid, String token) => _users.doc(uid).update({
    'fcmTokens': FieldValue.arrayUnion([token]),
  });

  Future<void> removeFcmToken(String uid, String token) => _users.doc(uid).update({
    'fcmTokens': FieldValue.arrayRemove([token]),
  });

  // Addresses

  Stream<List<Address>> watchAddresses(String uid) => _addresses(uid).snapshots().map((s) {
    final list = s.docs.map(Address.fromDoc).toList();
    list.sort((a, b) => (b.isDefault ? 1 : 0) - (a.isDefault ? 1 : 0));
    return list;
  });

  /// Saves an address; when it is the default (or the first one), every other address stops being default.
  Future<String> saveAddress(String uid, Address address) async {
    final existing = await _addresses(uid).get();
    final makeDefault = address.isDefault || existing.docs.isEmpty;
    final ref = address.id.isEmpty ? _addresses(uid).doc() : _addresses(uid).doc(address.id);
    final batch = _db.batch();
    if (makeDefault) {
      for (final d in existing.docs) {
        if (d.id != ref.id && (d.data()['isDefault'] as bool? ?? false)) {
          batch.update(d.reference, {'isDefault': false});
        }
      }
    }
    batch.set(ref, {...address.toMap(), 'isDefault': makeDefault});
    await batch.commit();
    return ref.id;
  }

  Future<void> deleteAddress(String uid, String id) => _addresses(uid).doc(id).delete();

  // Favorites

  Stream<Set<String>> watchFavoriteIds(String uid) =>
      _favorites(uid).snapshots().map((s) => s.docs.map((d) => d.id).toSet());

  Future<void> setFavorite(String uid, String foodId, bool favorite) => favorite
      ? _favorites(uid).doc(foodId).set({'addedAt': FieldValue.serverTimestamp()})
      : _favorites(uid).doc(foodId).delete();

  // Admin

  Stream<List<AppUser>> watchCustomers() => _users.where('role', isEqualTo: 'customer').snapshots().map((s) {
    final list = s.docs.map(AppUser.fromDoc).toList();
    list.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    return list;
  });

  Future<void> setBlocked(String uid, bool blocked) => _users.doc(uid).update({'isBlocked': blocked});
}
