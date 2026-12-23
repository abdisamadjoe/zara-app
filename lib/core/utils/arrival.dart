/// When an order should arrive, from the time it was placed and the delivery time the owner typed in settings.
/// Null when that text has no number in it, so the app never makes one up.
class Arrival {
  const Arrival(this.from, this.to);
  final DateTime from;
  final DateTime to;

  /// "30-45 min", "About 40 minutes", "1-2 hours". Anything harder to read ("1 h 30 min", "1.5 hours") gives nothing.
  static final _time = RegExp(
    r'^\D*?(\d+)(?:\s*(?:-|–|to)\s*(\d+))?\s*(m|mins?|minutes?|h|hrs?|hours?)?\.?$',
    caseSensitive: false,
  );

  static Arrival? of(DateTime? placed, String deliveryTime) {
    final match = _time.firstMatch(deliveryTime.trim());
    if (placed == null || match == null) return null;
    final unit = (match[3] ?? 'm').toLowerCase().startsWith('h') ? 60 : 1;
    final a = int.parse(match[1]!) * unit;
    final b = match[2] == null ? a : int.parse(match[2]!) * unit;
    if (b < a || b == 0 || b > 24 * 60) return null;
    return Arrival(_upToFive(placed.add(Duration(minutes: a))), _upToFive(placed.add(Duration(minutes: b))));
  }

  bool get isOneTime => from == to;
  bool isPast(DateTime now) => now.isAfter(to);

  /// "16:43" would promise a precision nobody has.
  static DateTime _upToFive(DateTime t) {
    final whole = DateTime(t.year, t.month, t.day, t.hour, t.minute);
    return whole.add(Duration(minutes: (5 - whole.minute % 5) % 5));
  }
}
