import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/order.dart';
import 'demo_data.dart';

typedef Json = Map<String, dynamic>;

/// The demo's database, kept on the phone.
///
/// The sample data is built fresh on every start, so "2 min ago" stays true. Only what was added, changed or
/// deleted is stored, and it goes on top.
class LocalDb {
  LocalDb(this._prefs) {
    for (final MapEntry(key: table, value: docs) in _samples().entries) {
      _tables[table] = {for (final MapEntry(key: id, value: doc) in docs.entries) id: _plain(doc)};
    }
    _load();
  }

  static const storageKey = 'demo_db_v1';

  final SharedPreferences _prefs;
  final _tables = <String, Map<String, Json>>{};

  /// "table/id" to the whole document, or null when it was deleted.
  final _changes = <String, Json?>{};
  final _changed = StreamController<void>.broadcast();
  var _lastId = 0;

  void _load() {
    try {
      final saved = jsonDecode(_prefs.getString(storageKey) ?? '{}') as Map;
      for (final MapEntry(:key, :value) in saved.entries) {
        _put(key as String, value == null ? null : Json.from(value as Map));
      }
    } catch (_) {
      // Unreadable: carry on with the sample data.
    }
  }

  void _put(String path, Json? doc) {
    final slash = path.indexOf('/');
    final table = _tables.putIfAbsent(path.substring(0, slash), () => {});
    final id = path.substring(slash + 1);
    doc == null ? table.remove(id) : table[id] = doc;
    _changes[path] = doc;
  }

  /// Only what JSON can hold: dates become milliseconds, which the models read back.
  static Json _plain(Json doc) => Json.from(
    jsonDecode(
          jsonEncode(
            doc,
            toEncodable: (v) => switch (v) {
              Timestamp t => t.millisecondsSinceEpoch,
              DateTime d => d.millisecondsSinceEpoch,
              _ => throw ArgumentError('Cannot store $v'),
            },
          ),
        )
        as Map,
  );

  bool has(String table, String id) => _tables[table]?.containsKey(id) ?? false;

  LocalDoc doc(String table, String id) => LocalDoc(id, _tables[table]?[id]);

  List<LocalDoc> all(String table) => [
    for (final MapEntry(key: id, value: doc) in (_tables[table] ?? const <String, Json>{}).entries) LocalDoc(id, doc),
  ];

  String newId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastId = now > _lastId ? now : _lastId + 1;
    return 'local$_lastId';
  }

  /// Writes several documents at once. Null deletes one; otherwise the fields are merged into what is there.
  Future<void> write(Map<(String table, String id), Json?> docs) async {
    for (final MapEntry(key: (table, id), value: doc) in docs.entries) {
      _put('$table/$id', doc == null ? null : {...?_tables[table]?[id], ..._plain(doc)});
    }
    _changed.add(null);
    await _prefs.setString(storageKey, jsonEncode(_changes));
  }

  /// What [read] returns, now and after every change.
  Stream<T> watch<T>(T Function() read) => Stream.multi((out) {
    out.add(read());
    final sub = _changed.stream.listen((_) => out.add(read()));
    out.onCancel = sub.cancel;
  });

  void dispose() => _changed.close();

  static Map<String, Map<String, Json>> _samples() => {
    'settings': {'restaurant': DemoData.settings.toMap()},
    'categories': {for (final c in DemoData.categories) c.id: c.toMap()},
    'foods': {for (final f in DemoData.foods) f.id: f.toMap()},
    'offers': {for (final o in DemoData.offers) o.id: o.toMap()},
    'users': {
      for (final u in [...DemoData.customers, DemoData.admin]) u.uid: _user(u),
    },
    'orders': {for (final o in DemoData.orders) o.id: _order(o)},
    addressesOf(DemoData.customer.uid): {for (final a in DemoData.addresses) a.id: a.toMap()},
    favoritesOf(DemoData.customer.uid): {for (final id in DemoData.favoriteIds) id: const {}},
  };

  static String addressesOf(String uid) => 'addresses:$uid';
  static String favoritesOf(String uid) => 'favorites:$uid';

  static Json _user(AppUser u) => {
    'name': u.name,
    'phone': u.phone,
    'email': u.email,
    'avatar': u.avatar,
    'role': u.role.name,
    'isBlocked': u.isBlocked,
    'orderCount': u.orderCount,
    'createdAt': u.createdAt,
  };

  static Json _order(AppOrder o) => {
    'orderNumber': o.orderNumber,
    'userId': o.userId,
    'customerName': o.customerName,
    'customerPhone': o.customerPhone,
    'address': o.address.toOrderMap(),
    'items': [for (final i in o.items) i.toMap()],
    'subtotal': o.subtotal,
    'discount': o.discount,
    'deliveryFee': o.deliveryFee,
    'serviceFee': o.serviceFee,
    'promoCode': o.promoCode,
    'total': o.total,
    'paymentMethod': o.paymentMethod,
    'status': o.status.value,
    'statusHistory': [
      for (final h in o.statusHistory) {'status': h.status.value, 'at': h.at},
    ],
    'note': o.note,
    'cancelReason': o.cancelReason,
    'createdAt': o.createdAt,
  };
}

// ignore: subtype_of_sealed_class
/// Lets the models read a local document the way they read one from Firestore.
class LocalDoc implements DocumentSnapshot<Json> {
  const LocalDoc(this.id, this._data);

  @override
  final String id;
  final Json? _data;

  @override
  bool get exists => _data != null;

  @override
  Json? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
