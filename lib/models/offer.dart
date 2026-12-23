import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/firestore_x.dart';
import 'food.dart';

class Offer {
  const Offer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.discountPercent,
    required this.startsAt,
    required this.endsAt,
    this.imageUrl = '',
    this.foodIds = const [],
    this.categoryId,
    this.code = '',
    this.isActive = true,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final int discountPercent;
  final List<String> foodIds;
  final String? categoryId;

  /// When set, customers get the offer only after typing this in the cart. Always upper case.
  final String code;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool isActive;

  bool isLive([DateTime? at]) {
    final now = at ?? DateTime.now();
    return isActive && !now.isBefore(startsAt) && now.isBefore(endsAt);
  }

  static String cleanCode(String typed) => typed.replaceAll(RegExp(r'\s'), '').toUpperCase();

  /// A code with no dishes and no category works on the whole menu.
  bool appliesTo(Food food) =>
      foodIds.contains(food.id) ||
      (categoryId != null && categoryId == food.categoryId) ||
      (code.isNotEmpty && categoryId == null && foodIds.isEmpty);

  factory Offer.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final cat = d['categoryId'] as String?;
    return Offer(
      id: doc.id,
      title: d['title'] as String? ?? '',
      subtitle: d['subtitle'] as String? ?? '',
      imageUrl: d['imageUrl'] as String? ?? '',
      discountPercent: readInt(d['discountPercent']),
      foodIds: readStrings(d['foodIds']),
      categoryId: (cat == null || cat.isEmpty) ? null : cat,
      code: cleanCode(d['code'] as String? ?? ''),
      startsAt: readDate(d['startsAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      endsAt: readDate(d['endsAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      isActive: d['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'subtitle': subtitle,
    'imageUrl': imageUrl,
    'discountPercent': discountPercent,
    'foodIds': foodIds,
    'categoryId': categoryId,
    'code': code,
    'startsAt': Timestamp.fromDate(startsAt),
    'endsAt': Timestamp.fromDate(endsAt),
    'isActive': isActive,
  };
}
