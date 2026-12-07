import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';

/// Where the goals pages can send the user; implemented by the app router.
abstract interface class SavingsGoalsNavigation {
  void openGoal(SavingsGoal goal);

  /// Leave the goal detail, for example after deleting it.
  void closeGoal();
}
