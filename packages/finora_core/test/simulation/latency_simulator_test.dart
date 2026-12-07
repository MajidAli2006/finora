import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  test('instant config runs the body with no wait', () async {
    final waits = <Duration>[];
    final simulator = LatencySimulator(
      SimulationConfig.instant,
      wait: (d) async => waits.add(d),
    );
    expect(await simulator.run(() => 42), 42);
    expect(waits, isEmpty);
  });

  test('waits within the configured latency window', () async {
    final waits = <Duration>[];
    final simulator = LatencySimulator(
      const SimulationConfig(
        minLatency: Duration(milliseconds: 100),
        maxLatency: Duration(milliseconds: 200),
      ),
      wait: (d) async => waits.add(d),
    );
    for (var i = 0; i < 20; i++) {
      await simulator.run(() => null);
    }
    expect(waits, hasLength(20));
    for (final wait in waits) {
      expect(wait.inMilliseconds, inInclusiveRange(100, 199));
    }
  });

  test('a failure rate of 1 always throws a network failure', () async {
    final simulator = LatencySimulator(
      const SimulationConfig(
        minLatency: Duration.zero,
        maxLatency: Duration.zero,
        failureRate: 1,
      ),
    );
    await expectLater(
      simulator.run(() => 1),
      throwsA(
        isA<SimulatedFailureException>().having(
          (e) => e.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ),
    );
  });

  test('the same seed reproduces the same failure sequence', () async {
    Future<List<bool>> outcomes() async {
      final simulator = LatencySimulator(
        const SimulationConfig(
          minLatency: Duration.zero,
          maxLatency: Duration.zero,
          failureRate: 0.5,
          seed: 7,
        ),
      );
      final results = <bool>[];
      for (var i = 0; i < 10; i++) {
        try {
          await simulator.run(() => null);
          results.add(true);
        } on SimulatedFailureException {
          results.add(false);
        }
      }
      return results;
    }

    expect(await outcomes(), await outcomes());
  });
}
