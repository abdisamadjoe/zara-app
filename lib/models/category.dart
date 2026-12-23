import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/firestore_x.dart';

class FoodCategory {
  const FoodCategory({
    required this.id,
    required this.name,
    this.imageUrl = '',
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String imageUrl;
  final int sortOrder;
  final bool isActive;

  factory FoodCategory.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return FoodCategory(
      id: doc.id,
      name: d['name'] as String? ?? '',
      imageUrl: d['imageUrl'] as String? ?? '',
      sortOrder: readInt(d['sortOrder']),
      isActive: d['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {'name': name, 'imageUrl': imageUrl, 'sortOrder': sortOrder, 'isActive': isActive};
}
