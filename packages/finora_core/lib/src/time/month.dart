import 'package:equatable/equatable.dart';

/// A calendar month, the natural bucket for budgets and spend trends.
final class Month extends Equatable implements Comparable<Month> {
  const Month(this.year, this.month)
    : assert(month >= 1 && month <= 12, 'month must be 1..12');

  factory Month.of(DateTime date) => Month(date.year, date.month);

  final int year;
  final int month;

  DateTime get start => DateTime(year, month);

  /// First instant of the following month; use with `isBefore`.
  DateTime get end => DateTime(year, month + 1);

  int get daysInMonth => DateTime(year, month + 1, 0).day;

  Month get previous =>
      month == 1 ? Month(year - 1, 12) : Month(year, month - 1);

  Month get next => month == 12 ? Month(year + 1, 1) : Month(year, month + 1);

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);

  /// Months from this one back to [count] - 1 months earlier, oldest first.
  List<Month> lastMonths(int count) {
    final months = <Month>[];
    var cursor = this;
    for (var i = 0; i < count; i++) {
      months.insert(0, cursor);
      cursor = cursor.previous;
    }
    return months;
  }

  @override
  int compareTo(Month other) => year != other.year
      ? year.compareTo(other.year)
      : month.compareTo(other.month);

  @override
  List<Object?> get props => [year, month];

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}
