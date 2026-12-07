import 'package:finora_core/finora_core.dart';

/// The windows a user can analyse. Resolved against an injected "now" so
/// tests and the demo stay deterministic.
enum SpendingPeriod {
  thisMonth,
  lastMonth,
  lastThreeMonths;

  DateRange range({required DateTime now}) => switch (this) {
    SpendingPeriod.thisMonth => DateRange.month(now),
    SpendingPeriod.lastMonth => DateRange.month(Month.of(now).previous.start),
    SpendingPeriod.lastThreeMonths => DateRange.lastMonths(3, now: now),
  };

  /// The equivalent window just before [range], aligned to calendar months
  /// so "last month" compares May with April rather than with 30 arbitrary
  /// days.
  DateRange previousRange({required DateTime now}) {
    final current = range(now: now);
    final months = current.months.length;
    final start = Month.of(current.start);
    var cursor = start;
    for (var i = 0; i < months; i++) {
      cursor = cursor.previous;
    }
    return DateRange(start: cursor.start, end: start.start);
  }

  /// Only the current month can be forecast: the others are complete.
  bool get isOpen => this == SpendingPeriod.thisMonth;
}
