import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/restaurant_settings.dart';
import '../models/stats.dart';

class SettingsRepository {
  SettingsRepository(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> get _doc => _db.collection('settings').doc('restaurant');

  Stream<RestaurantSettings> watch() => _doc.snapshots().map(RestaurantSettings.fromDoc);

  Future<void> save(RestaurantSettings s) => _doc.set(s.toMap(), SetOptions(merge: true));

  Future<void> setOpen(bool open) => _doc.set({'isOpen': open}, SetOptions(merge: true));
}

class StatsRepository {
  StatsRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _stats => _db.collection('stats');

  Stream<StatsSummary> watchSummary() => _stats.doc('summary').snapshots().map(StatsSummary.fromDoc);

  Stream<DailyStats> watchDay(String key) =>
      _stats.doc('daily_$key').snapshots().map((s) => s.exists ? DailyStats.fromDoc(s) : DailyStats(dateKey: key));

  /// Daily docs between two yyyyMMdd keys, inclusive. Days with no orders have no document.
  Future<List<DailyStats>> dailyRange(String fromKey, String toKey) async {
    final snap = await _stats
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: 'daily_$fromKey')
        .where(FieldPath.documentId, isLessThanOrEqualTo: 'daily_$toKey')
        .get();
    return snap.docs.map(DailyStats.fromDoc).toList();
  }
}
