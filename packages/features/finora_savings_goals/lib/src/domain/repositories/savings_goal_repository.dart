import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/src/domain/entities/new_savings_goal.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';

/// Read and write access to the user's goals.
abstract interface class SavingsGoalRepository {
  Future<Result<List<SavingsGoal>>> fetchAll({CancellationToken? cancelToken});

  Future<Result<SavingsGoal>> create(NewSavingsGoal goal);

  /// Adds [amount] to the goal's saved balance and returns the updated goal.
  Future<Result<SavingsGoal>> contribute(String goalId, Money amount);

  Future<Result<void>> delete(String goalId);
}
