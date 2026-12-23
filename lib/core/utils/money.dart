import 'package:intl/intl.dart';

/// All amounts are integers in the smallest currency unit (cents).
abstract final class Money {
  static String _currency = 'USD';
  static NumberFormat _format = NumberFormat.simpleCurrency(name: 'USD');

  static String get currency => _currency;

  static void setCurrency(String code) {
    if (code == _currency || code.isEmpty) return;
    _currency = code;
    _format = NumberFormat.simpleCurrency(name: code);
  }

  static String format(int cents) => _format.format(cents / 100);

  /// Short form for chart axes: $400, $1.5K.
  static String compact(int cents) => cents == 0
      ? NumberFormat.simpleCurrency(name: _currency, decimalDigits: 0).format(0)
      : NumberFormat.compactSimpleCurrency(name: _currency).format(cents / 100);

  /// "12.5" -> 1250. Returns null for anything that is not a non-negative amount.
  static int? parse(String input) {
    final cleaned = input.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || value < 0) return null;
    return (value * 100).round();
  }

  /// 1250 -> "12.50", for prefilling text fields.
  static String toInput(int cents) => (cents / 100).toStringAsFixed(2);
}
