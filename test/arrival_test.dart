import 'package:flutter_test/flutter_test.dart';
import 'package:zara/core/utils/arrival.dart';

void main() {
  final placed = DateTime(2026, 12, 23, 16, 13, 40);

  test('a range gives a window, rounded up to five minutes', () {
    final a = Arrival.of(placed, '30-45 min')!;
    expect(a.from, DateTime(2026, 12, 23, 16, 45));
    expect(a.to, DateTime(2026, 12, 23, 17));
    expect(a.isOneTime, isFalse);
  });

  test('one number gives one time', () {
    final a = Arrival.of(placed, 'About 40 minutes')!;
    expect(a.isOneTime, isTrue);
    expect(a.to, DateTime(2026, 12, 23, 16, 55));
  });

  test('hours are read as hours', () {
    expect(Arrival.of(placed, '1-2 hours')!.to, DateTime(2026, 12, 23, 18, 15));
    expect(Arrival.of(placed, '1h')!.to, DateTime(2026, 12, 23, 17, 15));
  });

  test('it can run past midnight', () {
    expect(Arrival.of(DateTime(2026, 12, 23, 23, 50), '30 min')!.to, DateTime(2026, 12, 24, 0, 20));
  });

  test('text without a usable time gives nothing', () {
    for (final text in ['', 'Fast', '0 min', '45-30 min', '1 h 30 min', '1.5 hours', '3000 min']) {
      expect(Arrival.of(placed, text), isNull, reason: text);
    }
    expect(Arrival.of(null, '30-45 min'), isNull);
  });

  test('the window is past once its end is', () {
    final a = Arrival.of(placed, '30-45 min')!;
    expect(a.isPast(DateTime(2026, 12, 23, 17)), isFalse);
    expect(a.isPast(DateTime(2026, 12, 23, 17, 1)), isTrue);
  });
}
