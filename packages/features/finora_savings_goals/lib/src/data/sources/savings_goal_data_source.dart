import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/src/data/models/savings_goal_dto.dart';
import 'package:finora_savings_goals/src/domain/entities/new_savings_goal.dart';

/// Where goals live. Implementations throw `NetworkException`,
/// `SimulatedFailureException` or `StorageException`; the repository maps
/// them to failures.
abstract interface class SavingsGoalDataSource {
  Future<List<SavingsGoalDto>> fetchAll({CancellationToken? cancelToken});

  Future<SavingsGoalDto> create(NewSavingsGoal goal);

  Future<SavingsGoalDto> contribute(String goalId, int amountMinor);

  Future<void> delete(String goalId);
}
