import 'package:cloud_firestore/cloud_firestore.dart';

class Address {
  const Address({
    required this.id,
    required this.label,
    required this.details,
    this.landmark = '',
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String details;
  final String landmark;
  final bool isDefault;

  String get oneLine => landmark.isEmpty ? details : '$details, $landmark';

  factory Address.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Address.fromMap(doc.data() ?? const {}, doc.id);

  factory Address.fromMap(Map<String, dynamic> d, [String id = '']) => Address(
    id: id,
    label: d['label'] as String? ?? 'Address',
    details: d['details'] as String? ?? '',
    landmark: d['landmark'] as String? ?? '',
    isDefault: d['isDefault'] as bool? ?? false,
  );

  Map<String, dynamic> toMap() => {'label': label, 'details': details, 'landmark': landmark, 'isDefault': isDefault};

  /// The copy stored on an order.
  Map<String, dynamic> toOrderMap() => {'label': label, 'details': details, 'landmark': landmark};
}
