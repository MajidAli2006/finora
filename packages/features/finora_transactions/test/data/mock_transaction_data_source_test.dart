import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:finora_transactions/src/data/sources/mock_transaction_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  late MockTransactionDataSource source;

  setUp(() {
    source = MockTransactionDataSource(
      fixtures: MapFixtureReader({
        MockTransactionDataSource.fixtureName: [
          fixtureRow(id: 't1', daysAgo: 0, hour: 9),
          fixtureRow(id: 't2', daysAgo: 0, hour: 18, merchant: 'Pret'),
          fixtureRow(
            id: 't3',
            daysAgo: 2,
            amountMinor: 5000,
            category: 'income',
          ),
          fixtureRow(id: 't4', daysAgo: 40, accountId: 'acc-savings'),
        ],
      }),
      simulator: LatencySimulator(SimulationConfig.instant),
      clock: clock,
    );
  });

  test('pages are newest first and report the total', () async {
    final first = await source.fetchPage(
      TransactionFilter.none,
      const PageRequest(offset: 0, limit: 2),
    );
    expect(first.items.map((d) => d.id), ['t2', 't1']);
    expect(first.totalCount, 4);
    expect(first.hasMore, isTrue);
    final last = await source.fetchPage(
      TransactionFilter.none,
      const PageRequest(offset: 2, limit: 2),
    );
    expect(last.items.map((d) => d.id), ['t3', 't4']);
    expect(last.hasMore, isFalse);
  });

  test('filters apply before paging', () async {
    final page = await source.fetchPage(
      const TransactionFilter(direction: TransactionDirection.income),
      const PageRequest.first(),
    );
    expect(page.items.single.id, 't3');
    expect(page.totalCount, 1);
  });

  test('fetchById throws a 404 for unknown ids', () async {
    expect((await source.fetchById('t4')).accountId, 'acc-savings');
    await expectLater(
      source.fetchById('nope'),
      throwsA(
        isA<HttpStatusException>().having(
          (e) => e.isNotFound,
          'notFound',
          true,
        ),
      ),
    );
  });

  test('fetchInRange honours the window and account scope', () async {
    final rows = await source.fetchInRange(
      DateRange.lastDays(7, now: clock.now()),
    );
    expect(rows.map((d) => d.id), ['t2', 't1', 't3']);
    final savings = await source.fetchInRange(
      DateRange.lastDays(60, now: clock.now()),
      accountId: 'acc-savings',
    );
    expect(savings.single.id, 't4');
  });

  test('simulated failures surface as exceptions', () async {
    final failing = MockTransactionDataSource(
      fixtures: const MapFixtureReader({
        MockTransactionDataSource.fixtureName: <Object?>[],
      }),
      simulator: LatencySimulator(
        const SimulationConfig(
          minLatency: Duration.zero,
          maxLatency: Duration.zero,
          failureRate: 1,
        ),
      ),
      clock: clock,
    );
    await expectLater(
      failing.fetchPage(TransactionFilter.none, const PageRequest.first()),
      throwsA(isA<SimulatedFailureException>()),
    );
  });
}
