import 'package:bloc_test/bloc_test.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements SavingsGoalRepository {}

void main() {
  late _MockRepository repository;
  late RecordingAnalyticsTracker analytics;

  final funded = goal(id: 'funded', savedMinor: 450000, createdDaysAgo: 200);
  final soon = goal(id: 'soon', deadlineDaysAhead: 30);
  final later = goal(id: 'later', deadlineDaysAhead: 300);
  final undated = goal(id: 'undated', deadlineDaysAhead: null);

  setUpAll(() {
    registerFallbackValue(
      NewSavingsGoal(
        name: '',
        icon: GoalIcon.other,
        target: gbp(1),
        colorIndex: 0,
      ),
    );
    registerFallbackValue(gbp(1));
  });

  setUp(() {
    repository = _MockRepository();
    analytics = RecordingAnalyticsTracker();
  });

  SavingsGoalsCubit build() =>
      SavingsGoalsCubit(repository: repository, analytics: analytics);

  void stubAll(Result<List<SavingsGoal>> result) => when(
    () => repository.fetchAll(cancelToken: any(named: 'cancelToken')),
  ).thenAnswer((_) async => result);

  blocTest<SavingsGoalsCubit, SavingsGoalsState>(
    'load sorts active goals by deadline, undated next, funded last',
    build: build,
    setUp: () => stubAll(Result.success([funded, undated, later, soon])),
    act: (cubit) => cubit.load(),
    expect: () => [
      const SavingsGoalsState(status: SavingsGoalsStatus.loading),
      isA<SavingsGoalsState>()
          .having((s) => s.status, 'status', SavingsGoalsStatus.success)
          .having((s) => s.goals.map((g) => g.id), 'order', [
            'soon',
            'later',
            'undated',
            'funded',
          ])
          .having((s) => s.totalSaved, 'saved', gbp(287500 * 3 + 450000))
          .having((s) => s.totalTarget, 'target', gbp(450000 * 4)),
    ],
  );

  blocTest<SavingsGoalsCubit, SavingsGoalsState>(
    'load failure with no goals is a failure status',
    build: build,
    setUp: () => stubAll(const Result.failure(NetworkFailure())),
    act: (cubit) => cubit.load(),
    expect: () => [
      const SavingsGoalsState(status: SavingsGoalsStatus.loading),
      const SavingsGoalsState(
        status: SavingsGoalsStatus.failure,
        failure: NetworkFailure(),
      ),
    ],
  );

  test('createGoal appends the created goal and tracks it', () async {
    stubAll(Result.success([soon]));
    final created = goal(id: 'new', savedMinor: 0, deadlineDaysAhead: 10);
    when(() => repository.create(any())).thenAnswer(
      (_) async => Result.success(created),
    );
    final cubit = build();
    await cubit.load();

    final failure = await cubit.createGoal(
      NewSavingsGoal(
        name: 'New',
        icon: GoalIcon.bike,
        target: gbp(1000),
        colorIndex: 2,
      ),
    );

    expect(failure, isNull);
    expect(cubit.state.goals.map((g) => g.id), ['new', 'soon']);
    expect(cubit.state.isSaving, isFalse);
    expect(analytics.events.single.name, 'goal_created');
    expect(analytics.events.single.parameters, {
      'icon': 'bike',
      'has_deadline': false,
    });
    await cubit.close();
  });

  test(
    'contribute replaces the goal and reports a failure to the caller',
    () async {
      stubAll(Result.success([soon]));
      when(() => repository.contribute('soon', any())).thenAnswer(
        (_) async => Result.success(soon.copyWith(saved: gbp(450000))),
      );
      final cubit = build();
      await cubit.load();

      expect(await cubit.contribute(soon, gbp(162500)), isNull);
      expect(cubit.state.goals.single.isFunded, isTrue);
      expect(analytics.events.single.parameters, {'funded': true});

      when(() => repository.contribute('soon', any())).thenAnswer(
        (_) async => const Result.failure(OfflineFailure()),
      );
      expect(await cubit.contribute(soon, gbp(1)), const OfflineFailure());
      expect(cubit.state.isSaving, isFalse);
      await cubit.close();
    },
  );

  test('deleteGoal removes the goal', () async {
    stubAll(Result.success([soon, later]));
    when(
      () => repository.delete('soon'),
    ).thenAnswer((_) async => const Result.success(null));
    final cubit = build();
    await cubit.load();

    expect(await cubit.deleteGoal(soon), isNull);
    expect(cubit.state.goals.map((g) => g.id), ['later']);
    expect(cubit.state.totalTarget, gbp(450000));
    await cubit.close();
  });

  test('a second mutation while one is saving is ignored', () async {
    stubAll(Result.success([soon]));
    when(() => repository.delete('soon')).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return const Result.success(null);
    });
    final cubit = build();
    await cubit.load();

    final first = cubit.deleteGoal(soon);
    final second = cubit.deleteGoal(soon);
    await Future.wait([first, second]);

    verify(() => repository.delete('soon')).called(1);
    await cubit.close();
  });
}
