import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';

/// A signed change to a balance at a point in time. Positive is money in.
final class BalanceMovement extends Equatable {
  const BalanceMovement({required this.date, required this.amount});

  final DateTime date;
  final Money amount;

  @override
  List<Object?> get props => [date, amount];
}

/// The balance at the end of [day].
final class BalancePoint extends Equatable {
  const BalancePoint({required this.day, required this.balance});

  final DateTime day;
  final Money balance;

  @override
  List<Object?> get props => [day, balance];
}

/// Rebuilds a daily balance series from the current balance and the
/// movements that produced it.
abstract final class BalanceHistory {
  /// Returns one point per calendar day in [range], oldest first.
  ///
  /// Banks rarely expose historical balances, but every movement is known,
  /// so the series is reconstructed backwards: the balance at the end of a
  /// day is the current balance minus every movement dated after that day.
  /// Movements dated after [range] are subtracted too, since they also
  /// happened after every day in the range.
  static List<BalancePoint> reconstruct({
    required Money currentBalance,
    required Iterable<BalanceMovement> movements,
    required DateRange range,
  }) {
    final newestFirst = movements.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final firstDay = _dateOnly(range.start);
    final lastDay = _dateOnly(
      range.end.subtract(const Duration(microseconds: 1)),
    );

    var running = currentBalance;
    var index = 0;
    final points = <BalancePoint>[];
    for (
      var day = lastDay;
      !day.isBefore(firstDay);
      day = DateTime(day.year, day.month, day.day - 1)
    ) {
      final dayEnd = DateTime(day.year, day.month, day.day + 1);
      while (index < newestFirst.length &&
          !newestFirst[index].date.isBefore(dayEnd)) {
        running -= newestFirst[index].amount;
        index++;
      }
      points.add(BalancePoint(day: day, balance: running));
    }
    return points.reversed.toList(growable: false);
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
