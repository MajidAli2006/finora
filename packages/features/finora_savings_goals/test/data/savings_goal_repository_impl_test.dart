import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_savings_goals/src/data/models/savings_goal_dto.dart';
import 'package:finora_savings_goals/src/data/repositories/savings_goal_repository_impl.dart';
import 'package:finora_savings_goals/src/data/sources/savings_goal_data_source.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockSource extends Mock implements SavingsGoalDataSource {}

void main() {
  late _MockSource source;
  late FakeLogger logger;
  late SavingsGoalRepositoryImpl repository;

  setUp(() {
    source = _MockSource();
    logger = FakeLogger();
    repository = SavingsGoalRepositoryImpl(source: source, logger: logger);
  });

  test('dto round-trips through json and the entity', () {
    final original = goal();
    final restored = SavingsGoalDto.fromJson(
      SavingsGoalDto.fromEntity(original).toJson(),
    ).toEntity();
    expect(restored, original);
  });

  test(
    'fetchAll maps rows and translates failures with one log line',
    () async {
      when(
        () => source.fetchAll(cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => [SavingsGoalDto.fromEntity(goal())]);
      expect((await repository.fetchAll()).valueOrNull, [goal()]);

      when(
        () => source.fetchAll(cancelToken: any(named: 'cancelToken')),
      ).thenThrow(const OfflineException());
      final failed = await repository.fetchAll();
      expect(failed.failureOrNull, isA<OfflineFailure>());
      expect(logger.messagesAt(LogLevel.warning), hasLength(1));
    },
  );

  test(
    'contribute rejects non-positive amounts before touching the source',
    () async {
      final result = await repository.contribute('a', gbp(0));
      expect(result.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => source.contribute(any(), any()));
    },
  );

  test('contribute and delete pass through', () async {
    when(
      () => source.contribute('a', 500),
    ).thenAnswer((_) async => SavingsGoalDto.fromEntity(goal(savedMinor: 500)));
    when(() => source.delete('a')).thenAnswer((_) async {});

    expect(
      (await repository.contribute('a', gbp(500))).valueOrNull?.saved,
      gbp(500),
    );
    expect((await repository.delete('a')).isSuccess, isTrue);
  });
}
