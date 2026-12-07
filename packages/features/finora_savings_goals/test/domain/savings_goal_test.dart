import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  group('SavingsGoal', () {
    test('progress is the saved share of the target, clamped to one', () {
      expect(goal(targetMinor: 1000, savedMinor: 250).progress, 0.25);
      expect(goal(targetMinor: 1000, savedMinor: 1500).progress, 1);
      expect(goal(targetMinor: 1000, savedMinor: 1500).isFunded, isTrue);
    });

    test('remaining never goes negative', () {
      expect(goal(targetMinor: 1000, savedMinor: 250).remaining, gbp(750));
      expect(goal(targetMinor: 1000, savedMinor: 1500).remaining, gbp(0));
    });
  });

  group('GoalIcon', () {
    test('falls back to other for unknown keys', () {
      expect(GoalIcon.fromKey('flight'), GoalIcon.flight);
      expect(GoalIcon.fromKey('yacht'), GoalIcon.other);
    });
  });

  group('SavingsGoalValidator', () {
    final now = clock.now();

    test('accepts a complete, sensible form', () {
      final errors = SavingsGoalValidator.validate(
        name: 'Trip',
        targetText: '1,200.50',
        deadline: DateTime(2027),
        currency: Currency.gbp,
        now: now,
      );
      expect(errors.isValid, isTrue);
    });

    test('reports each field independently', () {
      final errors = SavingsGoalValidator.validate(
        name: '',
        targetText: '0',
        deadline: DateTime(2026, 6, 15),
        currency: Currency.gbp,
        now: now,
      );
      expect(errors.name, ValidationError.required);
      expect(errors.target, ValidationError.amountNotPositive);
      expect(errors.deadline, ValidationError.dateNotInFuture);
      expect(errors.isValid, isFalse);
    });

    test('a missing deadline is allowed and long names are not', () {
      final errors = SavingsGoalValidator.validate(
        name: 'x' * 41,
        targetText: 'abc',
        deadline: null,
        currency: Currency.gbp,
        now: now,
      );
      expect(errors.name, ValidationError.tooLong);
      expect(errors.target, ValidationError.invalidAmount);
      expect(errors.deadline, isNull);
    });
  });
}
