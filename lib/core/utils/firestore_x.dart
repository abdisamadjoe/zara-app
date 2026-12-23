import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? readDate(Object? v) => switch (v) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  int ms => DateTime.fromMillisecondsSinceEpoch(ms),
  _ => null,
};

int readInt(Object? v, [int fallback = 0]) => switch (v) {
  int i => i,
  num n => n.round(),
  _ => fallback,
};

double readDouble(Object? v, [double fallback = 0]) => v is num ? v.toDouble() : fallback;

List<String> readStrings(Object? v) => v is List ? v.whereType<String>().toList() : const [];
