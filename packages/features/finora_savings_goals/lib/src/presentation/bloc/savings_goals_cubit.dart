import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/src/domain/entities/new_savings_goal.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';
import 'package:finora_savings_goals/src/domain/repositories/savings_goal_repository.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the goal list and every mutation to it.
///
/// Mutations return the failure (or null) so the sheet that triggered them
/// can give feedback in place; the list updates from the repository's
/// answer rather than optimistically, because a goal's balance is money the
/// user will act on.
final class SavingsGoalsCubit extends Cubit<SavingsGoalsState> {
  SavingsGoalsCubit({
    required this._repository,
    required this._analytics,
    this.homeCurrency = Currency.gbp,
  }) : super(const SavingsGoalsState());

  final SavingsGoalRepository _repository;
  final AnalyticsTracker _analytics;
  final Currency homeCurrency;

  CancellationToken? _inFlight;
  int _requestNumber = 0;

  Future<void> load() async {
    emit(
      state.copyWith(status: SavingsGoalsStatus.loading, failure: () => null),
    );
    await _fetch();
  }

  Future<void> refresh() async {
    if (state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));
    await _fetch();
  }

  Future<Failure?> createGoal(NewSavingsGoal goal) => _mutate(
    () => _repository.create(goal),
    onSuccess: (created) {
      _analytics.track(
        AnalyticsEvent(
          'goal_created',
          parameters: {
            'icon': goal.icon.key,
            'has_deadline': goal.deadline != null,
          },
        ),
      );
      _replaceGoals([...state.goals, created]);
    },
  );

  Future<Failure?> contribute(SavingsGoal goal, Money amount) => _mutate(
    () => _repository.contribute(goal.id, amount),
    onSuccess: (updated) {
      _analytics.track(
        AnalyticsEvent(
          'goal_contribution_added',
          parameters: {'funded': updated.isFunded},
        ),
      );
      _replaceGoals([
        for (final existing in state.goals)
          if (existing.id == updated.id) updated else existing,
      ]);
    },
  );

  Future<Failure?> deleteGoal(SavingsGoal goal) => _mutate(
    () => _repository.delete(goal.id),
    onSuccess: (_) {
      _analytics.track(AnalyticsEvent('goal_deleted'));
      _replaceGoals(state.goals.where((g) => g.id != goal.id).toList());
    },
  );

  Future<Failure?> _mutate<T>(
    Future<Result<T>> Function() action, {
    required void Function(T value) onSuccess,
  }) async {
    if (state.isSaving) return null;
    emit(state.copyWith(isSaving: true));
    final result = await action();
    if (isClosed) return result.failureOrNull;
    switch (result) {
      case Success(:final value):
        onSuccess(value);
        emit(state.copyWith(isSaving: false));
        return null;
      case FailureResult(:final failure):
        emit(state.copyWith(isSaving: false));
        return failure;
    }
  }

  Future<void> _fetch() async {
    _inFlight?.cancel();
    final token = _inFlight = CancellationToken();
    final request = ++_requestNumber;
    final result = await _repository.fetchAll(cancelToken: token);
    if (isClosed || request != _requestNumber) return;
    switch (result) {
      case Success(:final value):
        _replaceGoals(
          value,
          status: SavingsGoalsStatus.success,
          isRefreshing: false,
        );
      case FailureResult(failure: CancelledFailure()):
        break;
      case FailureResult(:final failure):
        emit(
          state.copyWith(
            status: state.goals.isEmpty
                ? SavingsGoalsStatus.failure
                : SavingsGoalsStatus.success,
            isRefreshing: false,
            failure: () => failure,
          ),
        );
    }
  }

  void _replaceGoals(
    List<SavingsGoal> goals, {
    SavingsGoalsStatus? status,
    bool? isRefreshing,
  }) {
    final sorted = goals.toList()..sort(_displayOrder);
    final inHome = sorted.where((g) => g.currency == homeCurrency);
    emit(
      state.copyWith(
        status: status,
        goals: sorted,
        totalSaved: () => inHome.map((g) => g.saved).sum(homeCurrency),
        totalTarget: () => inHome.map((g) => g.target).sum(homeCurrency),
        isRefreshing: isRefreshing,
        failure: () => null,
      ),
    );
  }

  /// Active goals first, soonest deadline first, goals without a deadline
  /// after those; funded goals last, newest first.
  static int _displayOrder(SavingsGoal a, SavingsGoal b) {
    if (a.isFunded != b.isFunded) return a.isFunded ? 1 : -1;
    if (a.isFunded) return b.createdAt.compareTo(a.createdAt);
    final da = a.deadline;
    final db = b.deadline;
    if (da == null && db == null) return b.createdAt.compareTo(a.createdAt);
    if (da == null) return 1;
    if (db == null) return -1;
    return da.compareTo(db);
  }

  @override
  Future<void> close() {
    _inFlight?.cancel();
    return super.close();
  }
}
