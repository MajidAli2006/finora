import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  final now = clock.now();

  group('monthsLeft', () {
    test('counts a partial month as a whole one', () {
      // 15 June -> 2 November: 4 whole months plus a partial = 5.
      final g = goal();
      expect(ContributionPlanner.monthsLeft(g, now: now), 5);
    });

    test('never reports less than one month for a future deadline', () {
      expect(
        ContributionPlanner.monthsLeft(goal(deadlineDaysAhead: 3), now: now),
        1,
      );
    });

    test('is zero once the deadline has passed and null without one', () {
      expect(
        ContributionPlanner.monthsLeft(goal(deadlineDaysAhead: -1), now: now),
        0,
      );
      expect(
        ContributionPlanner.monthsLeft(goal(deadlineDaysAhead: null), now: now),
        isNull,
      );
    });
  });

  group('suggestMonthly', () {
    test('splits the remainder evenly, rounding up to the minor unit', () {
      // £1,625.00 left over 5 months = £325.00.
      expect(
        ContributionPlanner.suggestMonthly(goal(), now: now),
        gbp(32500),
      );
      // £10.00 left over 3 months rounds 333.33p up to 334p.
      final uneven = goal(
        targetMinor: 2000,
        savedMinor: 1000,
        deadlineDaysAhead: 75,
      );
      expect(ContributionPlanner.suggestMonthly(uneven, now: now), gbp(334));
    });

    test('has nothing to suggest when funded, undated or overdue', () {
      expect(
        ContributionPlanner.suggestMonthly(
          goal(savedMinor: 450000),
          now: now,
        ),
        isNull,
      );
      expect(
        ContributionPlanner.suggestMonthly(
          goal(deadlineDaysAhead: null),
          now: now,
        ),
        isNull,
      );
      expect(
        ContributionPlanner.suggestMonthly(
          goal(deadlineDaysAhead: -10),
          now: now,
        ),
        isNull,
      );
    });
  });

  group('pace', () {
    test('compares progress with the share of time elapsed', () {
      // Created 95 days ago, due in 140: 40% of the time has passed.
      expect(
        ContributionPlanner.pace(goal(), now: now),
        GoalPace.ahead, // 64% saved
      );
      expect(
        ContributionPlanner.pace(goal(savedMinor: 180000), now: now),
        GoalPace.onTrack, // 40% saved
      );
      expect(
        ContributionPlanner.pace(goal(savedMinor: 90000), now: now),
        GoalPace.behind, // 20% saved
      );
    });

    test('funded and undated goals are reported as such', () {
      expect(
        ContributionPlanner.pace(goal(savedMinor: 450000), now: now),
        GoalPace.funded,
      );
      expect(
        ContributionPlanner.pace(goal(deadlineDaysAhead: null), now: now),
        GoalPace.noDeadline,
      );
    });
  });
}
