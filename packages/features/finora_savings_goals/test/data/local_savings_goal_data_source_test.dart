import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_savings_goals/src/data/sources/local_savings_goal_data_source.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  late InMemoryKeyValueStore store;

  setUp(() => store = InMemoryKeyValueStore());

  LocalSavingsGoalDataSource build() => LocalSavingsGoalDataSource(
    fixtures: MapFixtureReader({
      LocalSavingsGoalDataSource.fixtureName: [
        fixtureRow(id: 'a'),
        fixtureRow(id: 'b', deadlineDaysAhead: null),
      ],
    }),
    store: store,
    simulator: LatencySimulator(SimulationConfig.instant),
    clock: clock,
    ids: SequentialIdGenerator(),
  );

  test('seeds from the fixture with deadlines anchored to today', () async {
    final rows = await build().fetchAll();
    expect(rows.map((r) => r.id), ['a', 'b']);
    expect(rows.first.deadline, DateTime(2026, 11, 2));
    expect(rows.first.createdAt, DateTime(2026, 3, 12));
    expect(rows.last.deadline, isNull);
    expect(await store.read(LocalSavingsGoalDataSource.storageKey), isNotNull);
  });

  test('changes persist and are read back by a fresh instance', () async {
    final source = build();
    final created = await source.create(
      NewSavingsGoal(
        name: 'Camera',
        icon: GoalIcon.other,
        target: gbp(80000),
        colorIndex: 3,
      ),
    );
    expect(created.id, 'goal-id-1');
    expect(created.createdAt, clock.now());

    final updated = await source.contribute('a', 2500);
    expect(updated.savedMinor, 290000);
    await source.delete('b');

    final reloaded = await build().fetchAll();
    expect(reloaded.map((r) => r.id), ['a', 'goal-id-1']);
    expect(reloaded.first.savedMinor, 290000);
  });

  test('unknown ids surface as 404s', () async {
    final source = build();
    await expectLater(
      source.contribute('nope', 100),
      throwsA(
        isA<HttpStatusException>().having((e) => e.statusCode, 'status', 404),
      ),
    );
    await expectLater(
      source.delete('nope'),
      throwsA(isA<HttpStatusException>()),
    );
  });
}
