import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';

/// How a goal is doing against its deadline.
enum GoalPace { funded, noDeadline, ahead, onTrack, behind }

/// Deadline arithmetic for goals. Pure functions of the goal and the clock.
abstract final class ContributionPlanner {
  /// Whole months left until the deadline, counting a partial month as one
  /// so the suggestion never asks for the full remainder in a few days.
  /// Returns null without a deadline; zero once the deadline has passed.
  static int? monthsLeft(SavingsGoal goal, {required DateTime now}) {
    final deadline = goal.deadline;
    if (deadline == null) return null;
    if (!deadline.isAfter(now)) return 0;
    final wholeMonths =
        (deadline.year - now.year) * 12 + (deadline.month - now.month);
    final partial = deadline.day > now.day ? 1 : 0;
    final months = wholeMonths + partial;
    return months < 1 ? 1 : months;
  }

  /// The equal monthly amount that reaches the target by the deadline.
  /// Null when there is no deadline, nothing left to save, or the deadline
  /// has already passed.
  static Money? suggestMonthly(SavingsGoal goal, {required DateTime now}) {
    if (goal.isFunded) return null;
    final months = monthsLeft(goal, now: now);
    if (months == null || months == 0) return null;
    final remaining = goal.remaining;
    final perMonth = (remaining.minorUnits / months).ceil();
    return Money(minorUnits: perMonth, currency: goal.currency);
  }

  /// Compares progress with the share of time elapsed since creation.
  /// Within five percentage points counts as on track.
  static GoalPace pace(SavingsGoal goal, {required DateTime now}) {
    if (goal.isFunded) return GoalPace.funded;
    final deadline = goal.deadline;
    if (deadline == null) return GoalPace.noDeadline;
    final total = deadline.difference(goal.createdAt).inMinutes;
    if (total <= 0) return GoalPace.behind;
    final elapsed = now.difference(goal.createdAt).inMinutes.clamp(0, total);
    final expected = elapsed / total;
    final delta = goal.progress - expected;
    if (delta > 0.05) return GoalPace.ahead;
    if (delta < -0.05) return GoalPace.behind;
    return GoalPace.onTrack;
  }
}
