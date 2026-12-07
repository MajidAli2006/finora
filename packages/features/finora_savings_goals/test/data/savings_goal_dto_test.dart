import 'package:finora_savings_goals/src/data/models/savings_goal_dto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  group('SavingsGoalDto', () {
    test('round-trips through json and the entity', () {
      final original = goal();
      final restored = SavingsGoalDto.fromJson(
        SavingsGoalDto.fromEntity(original).toJson(),
      ).toEntity();
      expect(restored, original);
    });

    test('rejects an unknown currency code rather than coercing it', () {
      final json = {
        ...SavingsGoalDto.fromEntity(goal()).toJson(),
        'currency': 'XYZ',
      };
      expect(SavingsGoalDto.fromJson(json).toEntity, throwsFormatException);
    });
  });
}
