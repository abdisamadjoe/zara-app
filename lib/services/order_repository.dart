import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/address.dart';
import '../models/order.dart';

class OrderRepository {
  OrderRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _orders => _db.collection('orders');

  /// Writes the order with the client's prices. The onOrderCreated function re-prices it
  /// from the menu, assigns the order number, and cancels it if it breaks a rule.
  Future<String> placeOrder({
    required String userId,
    required String customerName,
    required String customerPhone,
    required Address address,
    required List<OrderItem> items,
    required int subtotal,
    required int discount,
    required int deliveryFee,
    required int serviceFee,
    required String promoCode,
    required String paymentMethod,
    required String note,
  }) async {
    final ref = _orders.doc();
    await ref.set({
      'userId': userId,
      'customerName': customerName.trim(),
      'customerPhone': customerPhone.trim(),
      'address': address.toOrderMap(),
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'deliveryFee': deliveryFee,
      'serviceFee': serviceFee,
      'promoCode': promoCode,
      'total': subtotal - discount + deliveryFee + serviceFee,
      'paymentMethod': paymentMethod,
      'status': OrderStatus.placed.value,
      'statusHistory': <Map<String, dynamic>>[],
      'note': note.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<AppOrder?> watchOrder(String id) =>
      _orders.doc(id).snapshots().map((s) => s.exists ? AppOrder.fromDoc(s) : null);

  Stream<List<AppOrder>> watchUserOrders(String uid) => _orders
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((s) => s.docs.map(AppOrder.fromDoc).toList());

  Future<void> cancelByCustomer(String id) =>
      _orders.doc(id).update({'status': OrderStatus.cancelled.value, 'cancelReason': AppOrder.byCustomer});

  // Admin

  Stream<List<AppOrder>> watchOrders({OrderStatus? status, int limit = 100}) {
    Query<Map<String, dynamic>> q = _orders;
    if (status != null) q = q.where('status', isEqualTo: status.value);
    return q
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs.map(AppOrder.fromDoc).toList());
  }

  Stream<List<AppOrder>> watchCustomerOrders(String uid) => watchUserOrders(uid);

  Future<void> setStatus(String id, OrderStatus status, {String? reason}) =>
      _orders.doc(id).update({'status': status.value, 'cancelReason': ?reason});
}
