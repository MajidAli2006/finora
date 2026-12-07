import 'package:equatable/equatable.dart';
import 'package:finora_core/src/time/month.dart';

/// Half-open interval `[start, end)` used for filtering and analytics.
final class DateRange extends Equatable {
  DateRange({required this.start, required this.end})
    : assert(!end.isBefore(start), 'end must not be before start');

  /// The whole of the month containing [reference].
  factory DateRange.month(DateTime reference) {
    final month = Month.of(reference);
    return DateRange(start: month.start, end: month.end);
  }

  /// The [days] calendar days ending today (inclusive of today).
  factory DateRange.lastDays(int days, {required DateTime now}) {
    final today = DateTime(now.year, now.month, now.day);
    return DateRange(
      start: today.subtract(Duration(days: days - 1)),
      end: today.add(const Duration(days: 1)),
    );
  }

  /// The [count] months ending with the month containing [now].
  factory DateRange.lastMonths(int count, {required DateTime now}) {
    final current = Month.of(now);
    final months = current.lastMonths(count);
    return DateRange(start: months.first.start, end: current.end);
  }

  /// The calendar year containing [reference].
  factory DateRange.year(DateTime reference) => DateRange(
    start: DateTime(reference.year),
    end: DateTime(reference.year + 1),
  );

  final DateTime start;
  final DateTime end;

  Duration get duration => end.difference(start);

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);

  /// Every month touched by this range, oldest first.
  List<Month> get months {
    final result = <Month>[];
    var cursor = Month.of(start);
    final last = Month.of(end.subtract(const Duration(microseconds: 1)));
    while (cursor.compareTo(last) <= 0) {
      result.add(cursor);
      cursor = cursor.next;
    }
    return result;
  }

  /// The range of equal length immediately before this one, for
  /// "compared with the previous period" insights.
  DateRange get previousPeriod =>
      DateRange(start: start.subtract(duration), end: start);

  @override
  List<Object?> get props => [start, end];
}
