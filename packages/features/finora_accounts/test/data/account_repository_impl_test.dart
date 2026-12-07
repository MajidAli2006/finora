import 'package:finora_accounts/src/data/models/account_dto.dart';
import 'package:finora_accounts/src/data/repositories/account_repository_impl.dart';
import 'package:finora_accounts/src/data/sources/account_data_source.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockSource extends Mock implements AccountDataSource {}

void main() {
  late _MockSource source;
  late FakeLogger logger;
  late AccountRepositoryImpl repository;

  final dto = AccountDto.fromEntity(account());

  setUp(() {
    source = _MockSource();
    logger = FakeLogger();
    repository = AccountRepositoryImpl(
      source: source,
      cache: CacheStore<List<AccountDto>>(
        store: InMemoryKeyValueStore(),
        converter: JsonConverter.listOf(
          JsonConverter<AccountDto>(
            toJson: (d) => d.toJson(),
            fromJson: (j) => AccountDto.fromJson(j! as Map<String, Object?>),
          ),
        ),
        clock: clock,
        policy: const CachePolicy.indefinite(),
      ),
      logger: logger,
    );
  });

  void stubAll(Object outcome) {
    final call = when(
      () => source.fetchAll(cancelToken: any(named: 'cancelToken')),
    );
    if (outcome is Exception) {
      call.thenThrow(outcome);
    } else {
      call.thenAnswer((_) async => outcome as List<AccountDto>);
    }
  }

  test('fetchAll maps rows to entities and caches them', () async {
    stubAll([dto]);
    final result = await repository.fetchAll();
    expect(result.valueOrNull, [account()]);

    stubAll(const ConnectionException('offline'));
    final fallback = await repository.fetchAll();
    expect(fallback.valueOrNull, [account()]);
    expect(logger.messagesAt(LogLevel.info), isNotEmpty);
  });

  test('fetchAll surfaces a failure when nothing is cached', () async {
    stubAll(const ConnectionException('offline'));
    final result = await repository.fetchAll();
    expect(result.failureOrNull, isA<NetworkFailure>());
    expect(logger.messagesAt(LogLevel.warning), isNotEmpty);
  });

  test('cancellation is not logged and never falls back', () async {
    stubAll([dto]);
    await repository.fetchAll();
    stubAll(const RequestCancelledException());
    final result = await repository.fetchAll();
    expect(result.failureOrNull, isA<CancelledFailure>());
    expect(logger.messagesAt(LogLevel.warning), isEmpty);
  });

  test('fetchById falls back to the cached list but not for 404', () async {
    stubAll([dto]);
    await repository.fetchAll();
    when(
      () => source.fetchById(any(), cancelToken: any(named: 'cancelToken')),
    ).thenThrow(const ConnectionException('offline'));
    expect(
      await repository.fetchById('acc-current'),
      Result.success(account()),
    );
    expect(
      (await repository.fetchById('missing')).failureOrNull,
      isA<NetworkFailure>(),
    );

    when(
      () => source.fetchById(any(), cancelToken: any(named: 'cancelToken')),
    ).thenThrow(
      const HttpStatusException(statusCode: 404, path: '/accounts/x'),
    );
    expect(
      (await repository.fetchById('acc-current')).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });
}
