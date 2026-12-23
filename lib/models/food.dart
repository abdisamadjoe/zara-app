import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/firestore_x.dart';

/// A size or an extra on a dish, and what it adds to the dish price in cents.
/// A dish's first size is the normal one and adds nothing.
class FoodOption {
  const FoodOption(this.name, [this.adds = 0]);
  final String name;
  final int adds;

  Map<String, dynamic> toMap() => {'name': name, 'adds': adds};

  static List<FoodOption> listFrom(Object? v) => [
    if (v is List)
      for (final m in v.whereType<Map>())
        if (m['name'] is String && (m['name'] as String).isNotEmpty)
          FoodOption(m['name'] as String, readInt(m['adds'])),
  ];
}

class Food {
  const Food({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.categoryId,
    this.discountPrice,
    this.imageUrl = '',
    this.isAvailable = true,
    this.isPopular = false,
    this.rating = 0,
    this.calories = 0,
    this.sizes = const [],
    this.extras = const [],
    this.createdAt,
  });

  final String id;
  final String name;
  final String description;

  /// Cents.
  final int price;

  /// Cents. When set and lower than [price], this is what the customer pays.
  final int? discountPrice;
  final String categoryId;
  final String imageUrl;
  final bool isAvailable;
  final bool isPopular;
  final double rating;

  /// Per serving. 0 when the restaurant has not said.
  final int calories;

  /// Empty when the dish comes in one size.
  final List<FoodOption> sizes;
  final List<FoodOption> extras;
  final DateTime? createdAt;

  bool get hasDiscountPrice => discountPrice != null && discountPrice! < price;

  /// Price of the normal size before any offer is applied.
  int get basePrice => hasDiscountPrice ? discountPrice! : price;

  /// The size a dish gets when the customer has not picked one. Empty when it has no sizes.
  String get normalSize => sizes.isEmpty ? '' : sizes.first.name;

  factory Food.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final discount = d['discountPrice'];
    return Food(
      id: doc.id,
      name: d['name'] as String? ?? '',
      description: d['description'] as String? ?? '',
      price: readInt(d['price']),
      discountPrice: discount == null ? null : readInt(discount),
      categoryId: d['categoryId'] as String? ?? '',
      imageUrl: d['imageUrl'] as String? ?? '',
      isAvailable: d['isAvailable'] as bool? ?? true,
      isPopular: d['isPopular'] as bool? ?? false,
      rating: readDouble(d['rating']),
      calories: readInt(d['calories']),
      sizes: FoodOption.listFrom(d['sizes']),
      extras: FoodOption.listFrom(d['extras']),
      createdAt: readDate(d['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'nameLower': name.toLowerCase(),
    'description': description,
    'price': price,
    'discountPrice': discountPrice,
    'categoryId': categoryId,
    'imageUrl': imageUrl,
    'isAvailable': isAvailable,
    'isPopular': isPopular,
    'rating': rating,
    'calories': calories,
    'sizes': [for (final s in sizes) s.toMap()],
    'extras': [for (final e in extras) e.toMap()],
  };
}
