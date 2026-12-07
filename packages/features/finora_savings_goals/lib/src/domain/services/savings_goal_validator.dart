import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';

/// Field-level errors for the goal form; null means valid.
final class GoalFormErrors extends Equatable {
  const GoalFormErrors({this.name, this.target, this.deadline});

  final ValidationError? name;
  final ValidationError? target;
  final ValidationError? deadline;

  bool get isValid => name == null && target == null && deadline == null;

  @override
  List<Object?> get props => [name, target, deadline];
}

/// Validation rules for creating a goal, shared by the form and its tests.
abstract final class SavingsGoalValidator {
  static const maxNameLength = 40;

  static GoalFormErrors validate({
    required String? name,
    required String? targetText,
    required DateTime? deadline,
    required Currency currency,
    required DateTime now,
  }) => GoalFormErrors(
    name: InputValidators.required(name, maxLength: maxNameLength),
    target: InputValidators.amount(targetText, currency: currency),
    deadline: deadline == null
        ? null
        : InputValidators.futureDate(deadline, now: now),
  );
}
