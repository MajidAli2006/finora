import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';

abstract interface class TransactionRepository {
  /// One page of transactions, newest first.
  Future<Result<Page<Transaction>>> fetchPage(
    TransactionFilter filter,
    PageRequest page, {
    CancellationToken? cancelToken,
  });

  Future<Result<Transaction>> fetchById(String id);

  /// Every transaction inside [range], newest first. Used by analytics
  /// features that need a complete window rather than a page.
  Future<Result<List<Transaction>>> fetchInRange(
    DateRange range, {
    String? accountId,
    CancellationToken? cancelToken,
  });
}
