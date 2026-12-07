import 'package:equatable/equatable.dart';

/// Controls how mock data sources behave so the demo feels like a real
/// backend (latency) and so error states can be exercised on demand.
final class SimulationConfig extends Equatable {
  const SimulationConfig({
    this.minLatency = const Duration(milliseconds: 250),
    this.maxLatency = const Duration(milliseconds: 700),
    this.failureRate = 0,
    this.seed = 42,
  }) : assert(
         failureRate >= 0 && failureRate <= 1,
         'failureRate must be 0..1',
       );

  /// No delay and no failures; used by tests and widget previews.
  static const instant = SimulationConfig(
    minLatency: Duration.zero,
    maxLatency: Duration.zero,
  );

  final Duration minLatency;
  final Duration maxLatency;

  /// Probability (0..1) that a simulated remote call fails.
  final double failureRate;

  /// Seed for the deterministic random source behind latency and failures.
  final int seed;

  SimulationConfig copyWith({
    Duration? minLatency,
    Duration? maxLatency,
    double? failureRate,
    int? seed,
  }) => SimulationConfig(
    minLatency: minLatency ?? this.minLatency,
    maxLatency: maxLatency ?? this.maxLatency,
    failureRate: failureRate ?? this.failureRate,
    seed: seed ?? this.seed,
  );

  @override
  List<Object?> get props => [minLatency, maxLatency, failureRate, seed];
}
