import 'package:finora_accounts/src/data/models/account_dto.dart';
import 'package:finora_accounts/src/data/sources/account_data_source.dart';
import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_accounts/src/domain/repositories/account_repository.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';

/// Network-first with a cached fallback. Balances are the first thing the
/// user sees, so a stale list beats an error screen when offline; the cache
/// entry's age is available to callers that want to show it.
final class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl({
    required this._source,
    required this._cache,
    required this._logger,
  });

  static const _allKey = 'all';
  static const _tag = 'accounts';

  final AccountDataSource _source;
  final CacheStore<List<AccountDto>> _cache;
  final Logger _logger;

  @override
  Future<Result<List<Account>>> fetchAll({
    CancellationToken? cancelToken,
  }) async {
    try {
      final rows = await _source.fetchAll(cancelToken: cancelToken);
      await _cache.write(_allKey, rows);
      return Result.success(_toEntities(rows));
    } on Object catch (error, stackTrace) {
      final failure = _toFailure(error, stackTrace);
      if (failure is CancelledFailure) return Result.failure(failure);
      final cached = await _cache.read(_allKey);
      if (cached == null) return Result.failure(failure);
      _logger.info('Serving cached accounts after failure', tag: _tag);
      return Result.success(_toEntities(cached.value));
    }
  }

  @override
  Future<Result<Account>> fetchById(
    String id, {
    CancellationToken? cancelToken,
  }) async {
    try {
      final dto = await _source.fetchById(id, cancelToken: cancelToken);
      return Result.success(dto.toEntity());
    } on Object catch (error, stackTrace) {
      final failure = _toFailure(error, stackTrace);
      if (failure is CancelledFailure || failure is NotFoundFailure) {
        return Result.failure(failure);
      }
      final cached = await _cache.read(_allKey);
      final match = cached?.value.where((dto) => dto.id == id).firstOrNull;
      if (match == null) return Result.failure(failure);
      _logger.info('Serving cached account $id after failure', tag: _tag);
      return Result.success(match.toEntity());
    }
  }

  static List<Account> _toEntities(List<AccountDto> rows) =>
      rows.map((dto) => dto.toEntity()).toList(growable: false);

  Failure _toFailure(Object error, StackTrace stackTrace) {
    final failure = switch (error) {
      NetworkException() => error.toFailure(),
      SimulatedFailureException() => error.failure,
      StorageException() => CacheFailure(message: error.message, cause: error),
      _ => UnexpectedFailure(message: 'Accounts request failed', cause: error),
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
