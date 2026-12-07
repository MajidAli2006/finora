import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_transactions/src/data/models/transaction_dto.dart';
import 'package:finora_transactions/src/data/sources/transaction_data_source.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';

/// REST implementation against `/transactions`.
final class RemoteTransactionDataSource implements TransactionDataSource {
  const RemoteTransactionDataSource(this._client);

  final ApiClient _client;

  static const _path = '/transactions';

  @override
  Future<Page<TransactionDto>> fetchPage(
    TransactionFilter filter,
    PageRequest page, {
    CancellationToken? cancelToken,
  }) async {
    final json = await _client.getObject(
      _path,
      query: {
        'offset': page.offset,
        'limit': page.limit,
        ..._queryOf(filter),
      },
      cancelToken: cancelToken,
    );
    final items = (json['items']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .map(TransactionDto.fromJson)
        .toList(growable: false);
    return Page(
      items: items,
      offset: page.offset,
      totalCount: (json['total']! as num).toInt(),
    );
  }

  @override
  Future<TransactionDto> fetchById(String id) async =>
      TransactionDto.fromJson(await _client.getObject('$_path/$id'));

  @override
  Future<List<TransactionDto>> fetchInRange(
    DateRange range, {
    String? accountId,
    CancellationToken? cancelToken,
  }) async {
    final rows = await _client.getList(
      _path,
      query: {
        'from': range.start.toIso8601String(),
        'to': range.end.toIso8601String(),
        'accountId': ?accountId,
      },
      cancelToken: cancelToken,
    );
    return rows.map(TransactionDto.fromJson).toList(growable: false);
  }

  static Map<String, Object?> _queryOf(TransactionFilter filter) => {
    if (filter.accountId != null) 'accountId': filter.accountId,
    if (filter.query.isNotEmpty) 'q': filter.query,
    if (filter.direction != TransactionDirection.all)
      'direction': filter.direction.name,
    if (filter.categories.isNotEmpty)
      'categories': filter.categories.map((c) => c.name).join(','),
    if (filter.range != null) 'from': filter.range!.start.toIso8601String(),
    if (filter.range != null) 'to': filter.range!.end.toIso8601String(),
  };
}
