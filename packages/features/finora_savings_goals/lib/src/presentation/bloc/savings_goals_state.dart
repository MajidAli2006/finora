import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';

enum SavingsGoalsStatus { initial, loading, success, failure }

final class SavingsGoalsState extends Equatable {
  const SavingsGoalsState({
    this.status = SavingsGoalsStatus.initial,
    this.goals = const [],
    this.totalSaved,
    this.totalTarget,
    this.isRefreshing = false,
    this.isSaving = false,
    this.failure,
  });

  final SavingsGoalsStatus status;

  /// Display order: active goals by nearest deadline, then funded goals.
  final List<SavingsGoal> goals;

  /// Totals in the home currency; null until the first successful load.
  final Money? totalSaved;
  final Money? totalTarget;
  final bool isRefreshing;

  /// A create, contribute or delete is in flight; forms disable their
  /// submit button on this.
  final bool isSaving;
  final Failure? failure;

  SavingsGoal? goalById(String id) =>
      goals.where((goal) => goal.id == id).firstOrNull;

  double get overallProgress {
    final saved = totalSaved;
    final target = totalTarget;
    if (saved == null || target == null) return 0;
    return saved.ratioOf(target).clamp(0, 1).toDouble();
  }

  SavingsGoalsState copyWith({
    SavingsGoalsStatus? status,
    List<SavingsGoal>? goals,
    Money? Function()? totalSaved,
    Money? Function()? totalTarget,
    bool? isRefreshing,
    bool? isSaving,
    Failure? Function()? failure,
  }) => SavingsGoalsState(
    status: status ?? this.status,
    goals: goals ?? this.goals,
    totalSaved: totalSaved != null ? totalSaved() : this.totalSaved,
    totalTarget: totalTarget != null ? totalTarget() : this.totalTarget,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    isSaving: isSaving ?? this.isSaving,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    goals,
    totalSaved,
    totalTarget,
    isRefreshing,
    isSaving,
    failure,
  ];
}
