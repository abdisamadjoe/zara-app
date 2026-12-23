import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/firestore_x.dart';

class RestaurantSettings {
  const RestaurantSettings({
    this.name = 'Zara',
    this.phone = '',
    this.openingHours = '',
    this.isOpen = false,
    this.deliveryFee = 0,
    this.minOrder = 0,
    this.freeDeliveryFrom = 0,
    this.serviceFee = 0,
    this.deliveryTime = '',
    this.currency = 'USD',
    this.exists = false,
  });

  final String name;
  final String phone;
  final String openingHours;
  final bool isOpen;
  final int deliveryFee;
  final int minOrder;

  /// Food total in cents from which delivery is free. 0 when delivery is never free.
  final int freeDeliveryFrom;
  final int serviceFee;

  /// How long delivery usually takes, in the owner's words: "30-45 min". Hidden when empty.
  final String deliveryTime;
  final String currency;

  /// False until an admin saves settings for the first time. Orders are refused until then.
  final bool exists;

  factory RestaurantSettings.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    if (d == null) return const RestaurantSettings();
    return RestaurantSettings(
      name: d['name'] as String? ?? 'Zara',
      phone: d['phone'] as String? ?? '',
      openingHours: d['openingHours'] as String? ?? '',
      isOpen: d['isOpen'] as bool? ?? false,
      deliveryFee: readInt(d['deliveryFee']),
      minOrder: readInt(d['minOrder']),
      freeDeliveryFrom: readInt(d['freeDeliveryFrom']),
      serviceFee: readInt(d['serviceFee']),
      deliveryTime: d['deliveryTime'] as String? ?? '',
      currency: d['currency'] as String? ?? 'USD',
      exists: true,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'phone': phone,
    'openingHours': openingHours,
    'isOpen': isOpen,
    'deliveryFee': deliveryFee,
    'minOrder': minOrder,
    'freeDeliveryFrom': freeDeliveryFrom,
    'serviceFee': serviceFee,
    'deliveryTime': deliveryTime,
    'currency': currency,
  };
}
