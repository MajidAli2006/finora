import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  test('instant config has no latency or failures', () {
    expect(SimulationConfig.instant.minLatency, Duration.zero);
    expect(SimulationConfig.instant.failureRate, 0);
  });

  test('copyWith changes only the given fields', () {
    const base = SimulationConfig();
    final changed = base.copyWith(failureRate: 0.5);
    expect(changed.failureRate, 0.5);
    expect(changed.minLatency, base.minLatency);
    expect(changed.seed, base.seed);
  });

  test('rejects a failure rate outside 0..1', () {
    expect(
      () => SimulationConfig(failureRate: 1.5),
      throwsA(isA<AssertionError>()),
    );
  });
}
