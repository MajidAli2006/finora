import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_notifications/src/data/sources/notification_data_source.dart';
import 'package:finora_notifications/src/domain/entities/app_notification.dart';
import 'package:finora_notifications/src/domain/repositories/notification_repository.dart';
import 'package:finora_storage/finora_storage.dart';

final class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({
    required this._source,
    required this._logger,
  });

  static const _tag = 'notifications';

  final NotificationDataSource _source;
  final Logger _logger;

  @override
  Future<Result<List<AppNotification>>> fetchAll({
    CancellationToken? cancelToken,
  }) => _guard(() async {
    final rows = await _source.fetchAll(cancelToken: cancelToken);
    return rows.map((dto) => dto.toEntity()).toList(growable: false);
  });

  @override
  Future<Result<void>> markRead(String id) =>
      _guard(() => _source.markRead(id));

  @override
  Future<Result<void>> markAllRead() => _guard(_source.markAllRead);

  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Result.success(await body());
    } on Object catch (error, stackTrace) {
      final failure = switch (error) {
        NetworkException() => error.toFailure(),
        SimulatedFailureException() => error.failure,
        StorageException() => CacheFailure(
          message: error.message,
          cause: error,
        ),
        _ => UnexpectedFailure(
          message: 'Notifications request failed',
          cause: error,
        ),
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
      return Result.failure(failure);
    }
  }
}
