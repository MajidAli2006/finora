import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  test('start and end bound the month as a half-open interval', () {
    const m = Month(2026, 2);
    expect(m.start, DateTime(2026, 2));
    expect(m.end, DateTime(2026, 3));
    expect(m.contains(DateTime(2026, 2, 28, 23, 59)), isTrue);
    expect(m.contains(DateTime(2026, 3)), isFalse);
    expect(m.daysInMonth, 28);
    expect(const Month(2028, 2).daysInMonth, 29);
  });

  test('previous and next wrap across years', () {
    expect(const Month(2026, 1).previous, const Month(2025, 12));
    expect(const Month(2026, 12).next, const Month(2027, 1));
  });

  test('lastMonths returns oldest first including itself', () {
    expect(const Month(2026, 2).lastMonths(3), [
      const Month(2025, 12),
      const Month(2026, 1),
      const Month(2026, 2),
    ]);
  });

  test('compareTo orders chronologically', () {
    expect(const Month(2025, 12).compareTo(const Month(2026, 1)), lessThan(0));
    expect(const Month(2026, 3).compareTo(const Month(2026, 3)), 0);
  });
}
