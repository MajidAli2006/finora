import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_transactions/src/data/models/transaction_dto.dart';
import 'package:finora_transactions/src/data/sources/transaction_data_source.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';
import 'package:finora_transactions/src/domain/repositories/transaction_repository.dart';

/// Network-first with a cached fallback for the unfiltered first page, which
/// is what the dashboard and the list show before the user does anything.
/// Filtered and paginated requests always go to the source.
final class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl({
    required this._source,
    required this._cache,
    required this._logger,
  });

  static const _firstPageKey = 'first-page';
  static const _tag = 'transactions';

  final TransactionDataSource _source;
  final CacheStore<List<TransactionDto>> _cache;
  final Logger _logger;

  @override
  Future<Result<Page<Transaction>>> fetchPage(
    TransactionFilter filter,
    PageRequest page, {
    CancellationToken? cancelToken,
  }) async {
    final cacheable = filter.isEmpty && page.offset == 0;
    try {
      final result = await _source.fetchPage(
        filter,
        page,
        cancelToken: cancelToken,
      );
      if (cacheable) await _cache.write(_firstPageKey, result.items);
      return Result.success(result.map((dto) => dto.toEntity()));
    } on Object catch (error, stackTrace) {
      final failure = _toFailure(error, stackTrace);
      if (cacheable && failure is! CancelledFailure) {
        final cached = await _cache.read(_firstPageKey);
        if (cached != null) {
          _logger.info('Serving cached first page after failure', tag: _tag);
          return Result.success(
            Page(
              items: cached.value.map((d) => d.toEntity()).toList(),
              offset: 0,
              totalCount: cached.value.length,
            ),
          );
        }
      }
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<Transaction>> fetchById(String id) async {
    try {
      return Result.success((await _source.fetchById(id)).toEntity());
    } on Object catch (error, stackTrace) {
      return Result.failure(_toFailure(error, stackTrace));
    }
  }

  @override
  Future<Result<List<Transaction>>> fetchInRange(
    DateRange range, {
    String? accountId,
    CancellationToken? cancelToken,
  }) async {
    try {
      final rows = await _source.fetchInRange(
        range,
        accountId: accountId,
        cancelToken: cancelToken,
      );
      return Result.success(
        rows.map((d) => d.toEntity()).toList(growable: false),
      );
    } on Object catch (error, stackTrace) {
      return Result.failure(_toFailure(error, stackTrace));
    }
  }

  Failure _toFailure(Object error, StackTrace stackTrace) {
    final failure = switch (error) {
      NetworkException() => error.toFailure(),
      SimulatedFailureException() => error.failure,
      StorageException() => CacheFailure(message: error.message, cause: error),
      _ => UnexpectedFailure(
        message: 'Transactions request failed',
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
    return failure;
  }
}
