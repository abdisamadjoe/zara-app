import 'package:intl/intl.dart';

abstract final class Dates {
  static String dayKey(DateTime d) => DateFormat('yyyyMMdd').format(d);
  static String short(DateTime d) => DateFormat('d MMM, HH:mm').format(d);
  static String day(DateTime d) => DateFormat('d MMM yyyy').format(d);
  static String time(DateTime d) => DateFormat('HH:mm').format(d);

  /// Time alone today, with the day otherwise.
  static String stamp(DateTime d) => dayKey(d) == dayKey(DateTime.now()) ? time(d) : short(d);

  static String relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return short(d);
  }
}
