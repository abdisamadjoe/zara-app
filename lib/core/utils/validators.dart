abstract final class Validators {
  static String? required(String? v, [String label = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    return v.length < 6 ? 'Use at least 6 characters' : null;
  }

  /// Expects international format, e.g. +252612345678.
  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone number is required';
    final ok = RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(v.replaceAll(' ', ''));
    return ok ? null : 'Start with the country code, like +252612345678';
  }

  static String? optionalPhone(String? v) => (v == null || v.trim().isEmpty) ? null : phone(v);

  static String? money(String? v) {
    if (v == null || v.trim().isEmpty) return 'Amount is required';
    final value = double.tryParse(v.trim().replaceAll(',', ''));
    return (value == null || value < 0) ? 'Enter a valid amount' : null;
  }

  static String? optionalMoney(String? v) => (v == null || v.trim().isEmpty) ? null : money(v);

  static String? optionalRating(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.trim());
    return (n == null || n < 0 || n > 5) ? 'Enter 0 to 5' : null;
  }

  static String? optionalWhole(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = int.tryParse(v.trim());
    return (n == null || n < 0) ? 'Enter a whole number' : null;
  }

  static String? percent(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    return (n == null || n < 1 || n > 90) ? 'Enter 1 to 90' : null;
  }
}
