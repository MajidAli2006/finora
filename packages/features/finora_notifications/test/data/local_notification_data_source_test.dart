import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_notifications/src/data/sources/local_notification_data_source.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  late InMemoryKeyValueStore store;

  setUp(() => store = InMemoryKeyValueStore());

  LocalNotificationDataSource build() => LocalNotificationDataSource(
    fixtures: MapFixtureReader({
      LocalNotificationDataSource.fixtureName: [
        fixtureRow(id: 'a', hoursAgo: 3),
        fixtureRow(id: 'b', hoursAgo: 9, read: true),
      ],
    }),
    store: store,
    simulator: LatencySimulator(SimulationConfig.instant),
    clock: clock,
  );

  test('seeds from the fixture anchored to the clock', () async {
    final rows = await build().fetchAll();
    expect(rows.map((r) => r.id), ['a', 'b']);
    expect(rows.first.receivedAt, DateTime(2026, 6, 15, 9));
    expect(rows.first.read, isFalse);
  });

  test('read state persists across instances', () async {
    await build().markRead('a');
    final rows = await build().fetchAll();
    expect(rows.every((r) => r.read), isTrue);

    await expectLater(
      build().markRead('zzz'),
      throwsA(isA<HttpStatusException>()),
    );
  });

  test('markAllRead touches every row', () async {
    final source = build();
    await source.markAllRead();
    expect((await source.fetchAll()).every((r) => r.read), isTrue);
  });
}
