import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/firestore_x.dart';
import 'address.dart';
import 'cart_item.dart';

enum OrderStatus {
  placed('placed', 'Placed', 'The restaurant has your order'),
  preparing('preparing', 'Preparing', 'The kitchen is making your food'),
  onTheWay('on_the_way', 'On the way', 'The rider is bringing your food'),
  delivered('delivered', 'Delivered', 'This order is complete'),
  cancelled('cancelled', 'Cancelled', 'This order was cancelled');

  const OrderStatus(this.value, this.label, this.sentence);

  final String value;
  final String label;

  /// What the status means for the customer.
  final String sentence;

  static OrderStatus parse(Object? v) =>
      OrderStatus.values.firstWhere((s) => s.value == v, orElse: () => OrderStatus.placed);

  /// The happy path, in order. Cancelled is not part of it.
  static const flow = [placed, preparing, onTheWay, delivered];

  bool get isFinal => this == delivered || this == cancelled;
  bool get isActive => !isFinal;

  OrderStatus? get next => switch (this) {
    placed => preparing,
    preparing => onTheWay,
    onTheWay => delivered,
    _ => null,
  };

  String get nextActionLabel => switch (this) {
    placed => 'Start preparing',
    preparing => 'Send out for delivery',
    onTheWay => 'Mark as delivered',
    _ => '',
  };
}

class OrderItem {
  const OrderItem({
    required this.foodId,
    required this.name,
    required this.price,
    required this.qty,
    this.size = '',
    this.extras = const [],
    this.imageUrl = '',
  });

  final String foodId;
  final String name;
  final String size;
  final List<String> extras;

  /// Unit price in cents with its size and extras, before offer discounts.
  final int price;
  final int qty;
  final String imageUrl;

  int get lineTotal => price * qty;
  String get choices => choicesText(size, extras);

  factory OrderItem.fromMap(Map<String, dynamic> d) => OrderItem(
    foodId: d['foodId'] as String? ?? '',
    name: d['name'] as String? ?? '',
    price: readInt(d['price']),
    qty: readInt(d['qty'], 1),
    size: d['size'] as String? ?? '',
    extras: readStrings(d['extras']),
    imageUrl: d['imageUrl'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'foodId': foodId,
    'name': name,
    'price': price,
    'qty': qty,
    'size': size,
    'extras': extras,
    'imageUrl': imageUrl,
  };
}

class StatusEntry {
  const StatusEntry(this.status, this.at);
  final OrderStatus status;
  final DateTime? at;

  factory StatusEntry.fromMap(Map<String, dynamic> d) => StatusEntry(OrderStatus.parse(d['status']), readDate(d['at']));
}

class AppOrder {
  const AppOrder({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.status,
    this.orderNumber,
    this.statusHistory = const [],
    this.note = '',
    this.cancelReason = '',
    this.serviceFee = 0,
    this.promoCode = '',
    this.createdAt,
  });

  final String id;
  final int? orderNumber;
  final String userId;
  final String customerName;
  final String customerPhone;
  final Address address;
  final List<OrderItem> items;
  final int subtotal;
  final int deliveryFee;
  final int discount;
  final int serviceFee;
  final int total;
  final String paymentMethod;
  final OrderStatus status;
  final List<StatusEntry> statusHistory;
  final String note;
  final String cancelReason;

  /// What is stored when the customer cancels. The restaurant reads it as it is.
  static const byCustomer = 'Cancelled by customer';

  /// Why the order stopped, in words for the customer.
  String get cancelledBecause => switch (cancelReason) {
    byCustomer => 'You cancelled this order.',
    '' => status.sentence,
    _ => cancelReason,
  };
  final String promoCode;
  final DateTime? createdAt;

  /// "#1025" once the server has assigned a number. Reads after the word "Order".
  String get displayNumber => orderNumber == null ? 'being confirmed' : '#$orderNumber';

  int get itemCount => items.fold(0, (total, i) => total + i.qty);

  /// "2 × Bariis, 1 × Pizza (Large)"
  String get itemsLine =>
      items.map((i) => '${i.qty}\u00A0×\u00A0${i.name}${i.choices.isEmpty ? '' : ' (${i.choices})'}').join(', ');

  bool get canCustomerCancel => status == OrderStatus.placed;

  DateTime? timeOf(OrderStatus s) {
    for (final e in statusHistory.reversed) {
      if (e.status == s) return e.at;
    }
    return null;
  }

  factory AppOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final items = (d['items'] as List? ?? const [])
        .whereType<Map>()
        .map((m) => OrderItem.fromMap(Map<String, dynamic>.from(m)))
        .toList();
    final history = (d['statusHistory'] as List? ?? const [])
        .whereType<Map>()
        .map((m) => StatusEntry.fromMap(Map<String, dynamic>.from(m)))
        .toList();
    final number = d['orderNumber'];
    return AppOrder(
      id: doc.id,
      orderNumber: number == null ? null : readInt(number),
      userId: d['userId'] as String? ?? '',
      customerName: d['customerName'] as String? ?? '',
      customerPhone: d['customerPhone'] as String? ?? '',
      address: Address.fromMap(Map<String, dynamic>.from(d['address'] as Map? ?? const {})),
      items: items,
      subtotal: readInt(d['subtotal']),
      deliveryFee: readInt(d['deliveryFee']),
      discount: readInt(d['discount']),
      serviceFee: readInt(d['serviceFee']),
      promoCode: d['promoCode'] as String? ?? '',
      total: readInt(d['total']),
      paymentMethod: d['paymentMethod'] as String? ?? 'cash',
      status: OrderStatus.parse(d['status']),
      statusHistory: history,
      note: d['note'] as String? ?? '',
      cancelReason: d['cancelReason'] as String? ?? '',
      createdAt: readDate(d['createdAt']),
    );
  }
}
