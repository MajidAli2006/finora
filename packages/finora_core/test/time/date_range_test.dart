import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10, 30);

  test('month covers the whole calendar month', () {
    final range = DateRange.month(now);
    expect(range.start, DateTime(2026, 6));
    expect(range.end, DateTime(2026, 7));
  });

  test('lastDays includes today and the preceding days', () {
    final range = DateRange.lastDays(7, now: now);
    expect(range.start, DateTime(2026, 6, 9));
    expect(range.end, DateTime(2026, 6, 16));
    expect(range.contains(now), isTrue);
    expect(range.contains(DateTime(2026, 6, 8, 23)), isFalse);
  });

  test('lastMonths spans whole months ending with the current one', () {
    final range = DateRange.lastMonths(3, now: now);
    expect(range.start, DateTime(2026, 4));
    expect(range.end, DateTime(2026, 7));
    expect(range.months, [
      const Month(2026, 4),
      const Month(2026, 5),
      const Month(2026, 6),
    ]);
  });

  test('previousPeriod has equal length immediately before', () {
    final range = DateRange(
      start: DateTime(2026, 6, 10),
      end: DateTime(2026, 6, 20),
    );
    final previous = range.previousPeriod;
    expect(previous.start, DateTime(2026, 5, 31));
    expect(previous.end, DateTime(2026, 6, 10));
    expect(previous.duration, range.duration);
  });

  test('rejects end before start', () {
    expect(
      () => DateRange(start: DateTime(2026, 3), end: DateTime(2026, 2)),
      throwsA(isA<AssertionError>()),
    );
  });
}
