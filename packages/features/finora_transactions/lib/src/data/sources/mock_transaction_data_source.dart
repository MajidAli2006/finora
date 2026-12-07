import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_transactions/src/data/models/transaction_dto.dart';
import 'package:finora_transactions/src/data/sources/transaction_data_source.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';

/// Serves the bundled fixture with simulated latency and failures. Fixture
/// dates are anchored to the clock on first load so demo data is current.
final class MockTransactionDataSource implements TransactionDataSource {
  MockTransactionDataSource({
    required this._fixtures,
    required this._simulator,
    required this._clock,
  });

  static const fixtureName = 'transactions.json';

  final FixtureReader _fixtures;
  final LatencySimulator _simulator;
  final Clock _clock;
  List<TransactionDto>? _all;

  Future<List<TransactionDto>> _load() async {
    final cached = _all;
    if (cached != null) return cached;
    final now = _clock.now();
    final raw = await _fixtures.read(fixtureName);
    if (raw is! List<Object?>) {
      throw const FormatException('transactions fixture must be a list');
    }
    final rows =
        raw
            .cast<Map<String, Object?>>()
            .map((row) => TransactionDto.fromFixture(row, now: now))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return _all = rows;
  }

  @override
  Future<Page<TransactionDto>> fetchPage(
    TransactionFilter filter,
    PageRequest page, {
    CancellationToken? cancelToken,
  }) => _simulator.run(() async {
    final matching = (await _load())
        .where((dto) => filter.matches(dto.toEntity()))
        .toList(growable: false);
    final end = (page.offset + page.limit).clamp(0, matching.length);
    final start = page.offset.clamp(0, matching.length);
    return Page(
      items: matching.sublist(start, end),
      offset: page.offset,
      totalCount: matching.length,
    );
  });

  @override
  Future<TransactionDto> fetchById(String id) => _simulator.run(() async {
    final all = await _load();
    return all.firstWhere(
      (dto) => dto.id == id,
      orElse: () => throw HttpStatusException(
        statusCode: 404,
        path: '/transactions/$id',
      ),
    );
  });

  @override
  Future<List<TransactionDto>> fetchInRange(
    DateRange range, {
    String? accountId,
    CancellationToken? cancelToken,
  }) => _simulator.run(() async {
    final filter = TransactionFilter(accountId: accountId, range: range);
    return (await _load())
        .where((dto) => filter.matches(dto.toEntity()))
        .toList(growable: false);
  });
}
