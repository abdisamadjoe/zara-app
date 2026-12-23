import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart' show StringCharacters;

import '../core/utils/firestore_x.dart';

enum UserRole {
  customer,
  admin;

  static UserRole parse(Object? v) => v == 'admin' ? UserRole.admin : UserRole.customer;
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.avatar = '',
    this.role = UserRole.customer,
    this.isBlocked = false,
    this.orderCount = 0,
    this.fcmTokens = const [],
    this.createdAt,
  });

  final String uid;
  final String name;
  final String phone;
  final String email;

  /// The id of the portrait they chose, or empty for their initials.
  final String avatar;
  final UserRole role;
  final bool isBlocked;
  final int orderCount;
  final List<String> fcmTokens;
  final DateTime? createdAt;

  bool get isAdmin => role == UserRole.admin;

  /// First letters of the first and last name. Empty without a name.
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return [
      if (words.isNotEmpty) words.first.characters.first,
      if (words.length > 1) words.last.characters.first,
    ].join().toUpperCase();
  }

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return AppUser(
      uid: doc.id,
      name: d['name'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      email: d['email'] as String? ?? '',
      avatar: d['avatar'] as String? ?? '',
      role: UserRole.parse(d['role']),
      isBlocked: d['isBlocked'] as bool? ?? false,
      orderCount: readInt(d['orderCount']),
      fcmTokens: readStrings(d['fcmTokens']),
      createdAt: readDate(d['createdAt']),
    );
  }

  /// Only used when the customer creates their own document.
  Map<String, dynamic> toNewCustomerMap() => {
    'name': name,
    'phone': phone,
    'email': email,
    'role': 'customer',
    'isBlocked': false,
    'orderCount': 0,
    'fcmTokens': <String>[],
    'createdAt': FieldValue.serverTimestamp(),
  };
}
