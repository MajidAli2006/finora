import 'dart:async';
import 'dart:math';

import 'package:finora_core/src/environment/simulation_config.dart';
import 'package:finora_core/src/result/failure.dart';

/// Thrown by [LatencySimulator] when the configured failure rate fires, so
/// mock data sources exercise the same error paths as real ones.
final class SimulatedFailureException implements Exception {
  const SimulatedFailureException(this.failure);

  final Failure failure;

  @override
  String toString() => 'SimulatedFailureException(${failure.message})';
}

/// Adds configurable latency and random failures to mock data sources. The
/// seed makes a demo session reproducible; [SimulationConfig.instant] makes
/// tests fast and deterministic.
final class LatencySimulator {
  LatencySimulator(
    this.config, {
    Future<void> Function(Duration)? wait,
  }) : _random = Random(config.seed),
       _wait = wait ?? Future<void>.delayed;

  final SimulationConfig config;
  final Random _random;
  final Future<void> Function(Duration) _wait;

  /// Waits a random latency within the configured window, then either
  /// throws a [SimulatedFailureException] or returns [body]'s result.
  Future<T> run<T>(FutureOr<T> Function() body) async {
    final span = config.maxLatency - config.minLatency;
    final latency =
        config.minLatency +
        Duration(
          milliseconds: span.inMilliseconds <= 0
              ? 0
              : _random.nextInt(span.inMilliseconds),
        );
    if (latency > Duration.zero) await _wait(latency);
    if (config.failureRate > 0 && _random.nextDouble() < config.failureRate) {
      throw const SimulatedFailureException(
        NetworkFailure(message: 'Simulated network failure'),
      );
    }
    return body();
  }
}
