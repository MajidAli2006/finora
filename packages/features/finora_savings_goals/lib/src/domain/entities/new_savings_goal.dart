import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/src/domain/entities/goal_icon.dart';

/// Everything needed to create a goal; the data layer assigns id, creation
/// time and starting balance.
final class NewSavingsGoal extends Equatable {
  const NewSavingsGoal({
    required this.name,
    required this.icon,
    required this.target,
    required this.colorIndex,
    this.deadline,
  });

  final String name;
  final GoalIcon icon;
  final Money target;
  final int colorIndex;
  final DateTime? deadline;

  @override
  List<Object?> get props => [name, icon, target, colorIndex, deadline];
}
