import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_savings_goals/src/data/sources/savings_goal_data_source.dart';
import 'package:finora_savings_goals/src/domain/entities/new_savings_goal.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';
import 'package:finora_savings_goals/src/domain/repositories/savings_goal_repository.dart';
import 'package:finora_storage/finora_storage.dart';

/// Thin mapping layer: the source already persists locally in demo mode and
/// the remote API is the source of truth otherwise, so there is no cache to
/// reconcile here. Failures are translated and logged once.
final class SavingsGoalRepositoryImpl implements SavingsGoalRepository {
  SavingsGoalRepositoryImpl({
    required this._source,
    required this._logger,
  });

  static const _tag = 'savings_goals';

  final SavingsGoalDataSource _source;
  final Logger _logger;

  @override
  Future<Result<List<SavingsGoal>>> fetchAll({
    CancellationToken? cancelToken,
  }) => _guard(() async {
    final rows = await _source.fetchAll(cancelToken: cancelToken);
    return rows.map((dto) => dto.toEntity()).toList(growable: false);
  });

  @override
  Future<Result<SavingsGoal>> create(NewSavingsGoal goal) =>
      _guard(() async => (await _source.create(goal)).toEntity());

  @override
  Future<Result<SavingsGoal>> contribute(String goalId, Money amount) {
    if (!amount.isPositive) {
      return Future.value(
        const Result.failure(
          ValidationFailure(
            message: 'Contribution must be positive',
            errors: {'amount': 'amountNotPositive'},
          ),
        ),
      );
    }
    return _guard(
      () async =>
          (await _source.contribute(goalId, amount.minorUnits)).toEntity(),
    );
  }

  @override
  Future<Result<void>> delete(String goalId) =>
      _guard(() => _source.delete(goalId));

  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Result.success(await body());
    } on Object catch (error, stackTrace) {
      return Result.failure(_toFailure(error, stackTrace));
    }
  }

  Failure _toFailure(Object error, StackTrace stackTrace) {
    final failure = switch (error) {
      NetworkException() => error.toFailure(),
      SimulatedFailureException() => error.failure,
      StorageException() => CacheFailure(message: error.message, cause: error),
      _ => UnexpectedFailure(message: 'Goals request failed', cause: error),
    };
    if (failure is! CancelledFailure) {
      _logger.log(
        LogLevel.warning,
        failure.message,
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
    }
    return failure;
  }
}
