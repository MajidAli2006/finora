import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/src/domain/entities/goal_icon.dart';

/// Money being set aside for a purpose, with an optional deadline.
final class SavingsGoal extends Equatable {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.icon,
    required this.target,
    required this.saved,
    required this.createdAt,
    required this.colorIndex,
    this.deadline,
  });

  final String id;
  final String name;
  final GoalIcon icon;
  final Money target;
  final Money saved;
  final DateTime createdAt;
  final int colorIndex;
  final DateTime? deadline;

  Currency get currency => target.currency;

  /// Share of the target reached, clamped so over-saving reads as complete.
  double get progress => saved.ratioOf(target).clamp(0, 1).toDouble();

  bool get isFunded => saved >= target;

  /// Never negative: an over-funded goal has nothing left to save.
  Money get remaining => isFunded ? Money.zero(currency) : target - saved;

  SavingsGoal copyWith({Money? saved}) => SavingsGoal(
    id: id,
    name: name,
    icon: icon,
    target: target,
    saved: saved ?? this.saved,
    createdAt: createdAt,
    colorIndex: colorIndex,
    deadline: deadline,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    target,
    saved,
    createdAt,
    colorIndex,
    deadline,
  ];
}
