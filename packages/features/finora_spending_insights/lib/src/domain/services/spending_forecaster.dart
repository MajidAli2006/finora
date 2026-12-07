import 'package:finora_core/finora_core.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_summary.dart';

/// Projects month-end spending from the pace so far.
abstract final class SpendingForecaster {
  /// Fewer elapsed days than this and the pace is noise, not a trend.
  static const minimumElapsedDays = 3;

  /// Null when the range is not the month containing [now], when the month
  /// is already over, or when too few days have elapsed to extrapolate.
  static Money? forecastMonthEnd(
    SpendingSummary summary, {
    required DateTime now,
  }) {
    final month = Month.of(now);
    if (summary.range.start != month.start || summary.range.end != month.end) {
      return null;
    }
    final elapsedDays = now.day;
    if (elapsedDays < minimumElapsedDays) return null;
    final daysInMonth = month.end.difference(month.start).inDays;
    if (elapsedDays >= daysInMonth) return summary.totalSpent;
    return summary.totalSpent * (daysInMonth / elapsedDays);
  }
}
