import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_notifications/src/data/models/notification_dto.dart';
import 'package:finora_notifications/src/data/repositories/notification_repository_impl.dart';
import 'package:finora_notifications/src/data/sources/notification_data_source.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockSource extends Mock implements NotificationDataSource {}

void main() {
  late _MockSource source;
  late FakeLogger logger;
  late NotificationRepositoryImpl repository;

  setUp(() {
    source = _MockSource();
    logger = FakeLogger();
    repository = NotificationRepositoryImpl(source: source, logger: logger);
  });

  test('dto round-trips and maps to the entity', () {
    final original = notification(id: 'a', hoursAgo: 1, referenceId: 'goal-1');
    final restored = NotificationDto.fromJson(
      NotificationDto.fromEntity(original).toJson(),
    ).toEntity();
    expect(restored, original);
  });

  test('fetchAll maps rows and translates failures', () async {
    when(
      () => source.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer(
      (_) async => [
        NotificationDto.fromEntity(notification(id: 'a', hoursAgo: 1)),
      ],
    );
    expect((await repository.fetchAll()).valueOrNull?.single.id, 'a');

    when(
      () => source.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenThrow(const RequestCancelledException());
    expect(
      (await repository.fetchAll()).failureOrNull,
      isA<CancelledFailure>(),
    );
    expect(logger.messagesAt(LogLevel.warning), isEmpty);
  });

  test('markRead failures are logged once', () async {
    when(() => source.markRead('a')).thenThrow(
      const HttpStatusException(statusCode: 500, path: '/notifications/a'),
    );
    final result = await repository.markRead('a');
    expect(result.failureOrNull, isA<ServerFailure>());
    expect(logger.messagesAt(LogLevel.warning), hasLength(1));
  });
}
