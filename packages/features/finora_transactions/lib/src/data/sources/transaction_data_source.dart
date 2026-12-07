import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_transactions/src/data/models/transaction_dto.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';

/// Where transactions come from. Implementations throw [NetworkException]
/// or [SimulatedFailureException]; the repository maps them to failures.
abstract interface class TransactionDataSource {
  Future<Page<TransactionDto>> fetchPage(
    TransactionFilter filter,
    PageRequest page, {
    CancellationToken? cancelToken,
  });

  Future<TransactionDto> fetchById(String id);

  Future<List<TransactionDto>> fetchInRange(
    DateRange range, {
    String? accountId,
    CancellationToken? cancelToken,
  });
}
