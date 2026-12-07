import 'package:finora_accounts/src/data/sources/mock_account_data_source.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  MockAccountDataSource build({double failureRate = 0}) =>
      MockAccountDataSource(
        fixtures: MapFixtureReader({
          MockAccountDataSource.fixtureName: [
            fixtureRow(id: 'a'),
            fixtureRow(id: 'b', type: 'savings'),
          ],
        }),
        simulator: LatencySimulator(
          SimulationConfig.instant.copyWith(failureRate: failureRate),
        ),
        clock: clock,
      );

  test('fetchAll returns every fixture row', () async {
    final rows = await build().fetchAll();
    expect(rows.map((r) => r.id), ['a', 'b']);
  });

  test('fetchById returns the match and 404s otherwise', () async {
    final source = build();
    expect((await source.fetchById('b')).type, 'savings');
    await expectLater(
      source.fetchById('zzz'),
      throwsA(
        isA<HttpStatusException>().having((e) => e.statusCode, 'status', 404),
      ),
    );
  });

  test('honours the simulated failure rate', () async {
    await expectLater(
      build(failureRate: 1).fetchAll(),
      throwsA(isA<SimulatedFailureException>()),
    );
  });

  test('reads the fixture once', () async {
    var reads = 0;
    final source = MockAccountDataSource(
      fixtures: _CountingReader(() => reads++),
      simulator: LatencySimulator(SimulationConfig.instant),
      clock: clock,
    );
    await source.fetchAll();
    await source.fetchById('a');
    expect(reads, 1);
  });
}

class _CountingReader implements FixtureReader {
  _CountingReader(this._onRead);

  final void Function() _onRead;

  @override
  Future<Object?> read(String name) async {
    _onRead();
    return [fixtureRow(id: 'a')];
  }
}
