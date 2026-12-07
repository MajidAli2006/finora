import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:finora_transactions/src/data/models/transaction_dto.dart';
import 'package:finora_transactions/src/data/repositories/transaction_repository_impl.dart';
import 'package:finora_transactions/src/data/sources/transaction_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockSource extends Mock implements TransactionDataSource {}

void main() {
  late _MockSource source;
  late InMemoryKeyValueStore store;
  late FakeLogger logger;
  late TransactionRepositoryImpl repository;

  final dto = TransactionDto.fromEntity(transaction());

  setUpAll(() {
    registerFallbackValue(TransactionFilter.none);
    registerFallbackValue(const PageRequest.first());
    registerFallbackValue(DateRange.lastDays(1, now: clock.now()));
  });

  setUp(() {
    source = _MockSource();
    store = InMemoryKeyValueStore();
    logger = FakeLogger();
    repository = TransactionRepositoryImpl(
      source: source,
      cache: CacheStore<List<TransactionDto>>(
        store: store,
        converter: JsonConverter.listOf(
          JsonConverter<TransactionDto>(
            toJson: (d) => d.toJson(),
            fromJson: (j) =>
                TransactionDto.fromJson(j! as Map<String, Object?>),
          ),
        ),
        clock: clock,
        policy: const CachePolicy.indefinite(),
      ),
      logger: logger,
    );
  });

  void stubPage(Object outcome) {
    final call = when(
      () => source.fetchPage(
        any(),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    );
    if (outcome is Exception) {
      call.thenThrow(outcome);
    } else {
      call.thenAnswer((_) async => outcome as Page<TransactionDto>);
    }
  }

  test('successful unfiltered first page is returned and cached', () async {
    stubPage(Page(items: [dto], offset: 0, totalCount: 1));
    final result = await repository.fetchPage(
      TransactionFilter.none,
      const PageRequest.first(),
    );
    expect(result.valueOrNull?.items.single.id, 'txn-1');
    expect(await store.keys(), isNotEmpty);
  });

  test('falls back to the cached first page when the source fails', () async {
    stubPage(Page(items: [dto], offset: 0, totalCount: 1));
    await repository.fetchPage(
      TransactionFilter.none,
      const PageRequest.first(),
    );
    stubPage(const OfflineException());

    final result = await repository.fetchPage(
      TransactionFilter.none,
      const PageRequest.first(),
    );
    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull?.items.single.id, 'txn-1');
    expect(logger.messagesAt(LogLevel.info), contains(contains('cached')));
  });

  test('filtered requests never use the cache and map failures', () async {
    stubPage(Page(items: [dto], offset: 0, totalCount: 1));
    await repository.fetchPage(
      TransactionFilter.none,
      const PageRequest.first(),
    );
    stubPage(const OfflineException());

    final result = await repository.fetchPage(
      const TransactionFilter(query: 'x'),
      const PageRequest.first(),
    );
    expect(result.failureOrNull, isA<OfflineFailure>());
    expect(logger.messagesAt(LogLevel.warning), isNotEmpty);
  });

  test(
    'a cancelled request is reported as CancelledFailure without logging',
    () async {
      stubPage(const RequestCancelledException());
      final result = await repository.fetchPage(
        TransactionFilter.none,
        const PageRequest.first(),
      );
      expect(result.failureOrNull, isA<CancelledFailure>());
      expect(logger.entries, isEmpty);
    },
  );

  test('fetchById maps 404 to NotFoundFailure', () async {
    when(() => source.fetchById('x')).thenThrow(
      const HttpStatusException(statusCode: 404, path: '/transactions/x'),
    );
    expect(
      (await repository.fetchById('x')).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });

  test('fetchInRange maps simulated failures and unexpected errors', () async {
    when(
      () => source.fetchInRange(
        any(),
        accountId: any(named: 'accountId'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenThrow(
      const SimulatedFailureException(NetworkFailure(message: 'sim')),
    );
    final range = DateRange.lastDays(7, now: clock.now());
    expect(
      (await repository.fetchInRange(range)).failureOrNull,
      isA<NetworkFailure>(),
    );

    when(
      () => source.fetchInRange(
        any(),
        accountId: any(named: 'accountId'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenThrow(StateError('boom'));
    expect(
      (await repository.fetchInRange(range)).failureOrNull,
      isA<UnexpectedFailure>(),
    );
  });
}
