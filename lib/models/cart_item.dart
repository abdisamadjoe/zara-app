import '../core/utils/firestore_x.dart';

/// "Large, cheese, bacon": what was chosen on a line, for the cart, the order and the kitchen.
String choicesText(String size, List<String> extras) => [if (size.isNotEmpty) size, ...extras].join(', ');

/// A line in the local cart. The price here is a snapshot for display;
/// checkout re-prices every line from the live menu, and the server re-prices again.
class CartItem {
  const CartItem({
    required this.foodId,
    required this.name,
    required this.unitPrice,
    required this.qty,
    this.size = '',
    this.extras = const [],
    this.imageUrl = '',
  });

  final String foodId;
  final String name;
  final int unitPrice;
  final int qty;

  /// Name of the chosen size. Empty for the normal size of a dish that has none.
  final String size;

  /// Names of the chosen extras, in menu order.
  final List<String> extras;
  final String imageUrl;

  /// The same dish with other choices is another line.
  String get key => keyFor(foodId, size, extras);
  static String keyFor(String foodId, String size, List<String> extras) =>
      [foodId, size, ...extras.toList()..sort()].join('|');

  String get choices => choicesText(size, extras);

  CartItem copyWith({int? qty, int? unitPrice}) => CartItem(
    foodId: foodId,
    name: name,
    unitPrice: unitPrice ?? this.unitPrice,
    qty: qty ?? this.qty,
    size: size,
    extras: extras,
    imageUrl: imageUrl,
  );

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
    foodId: j['foodId'] as String,
    name: j['name'] as String? ?? '',
    unitPrice: readInt(j['unitPrice']),
    qty: readInt(j['qty'], 1),
    size: j['size'] as String? ?? '',
    extras: readStrings(j['extras']),
    imageUrl: j['imageUrl'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'foodId': foodId,
    'name': name,
    'unitPrice': unitPrice,
    'qty': qty,
    'size': size,
    'extras': extras,
    'imageUrl': imageUrl,
  };
}
