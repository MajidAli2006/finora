import 'package:equatable/equatable.dart';
import 'package:finora_core/src/environment/simulation_config.dart';
import 'package:finora_core/src/logging/log_level.dart';

enum EnvironmentFlavor { demo, development, production }

/// Everything that differs between demo, development and production,
/// resolved once in a `main_*.dart` entrypoint and passed explicitly to the
/// composition root. Nothing reads a global; code that needs a value receives
/// it through its constructor.
final class AppEnvironment extends Equatable {
  const AppEnvironment({
    required this.flavor,
    required this.appName,
    required this.apiBaseUrl,
    required this.useMockData,
    required this.firebaseEnabled,
    required this.logLevel,
    this.simulation = const SimulationConfig(),
    this.showDeveloperTools = false,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 20),
  });

  final EnvironmentFlavor flavor;

  /// Display name; demo and development builds carry a suffix so a tester can
  /// tell them apart on a home screen.
  final String appName;

  final String apiBaseUrl;

  /// When true, repositories are wired to fixture-backed mock data sources
  /// instead of Dio-backed ones.
  final bool useMockData;

  /// Firebase is only initialised when options were provided *and* the
  /// environment asks for it, so the demo never needs credentials.
  final bool firebaseEnabled;

  final LogLevel logLevel;

  final SimulationConfig simulation;

  /// Exposes the feature-flag inspector and simulation controls in settings.
  final bool showDeveloperTools;

  final Duration connectTimeout;
  final Duration receiveTimeout;

  bool get isDemo => flavor == EnvironmentFlavor.demo;
  bool get isDevelopment => flavor == EnvironmentFlavor.development;
  bool get isProduction => flavor == EnvironmentFlavor.production;

  @override
  List<Object?> get props => [
    flavor,
    appName,
    apiBaseUrl,
    useMockData,
    firebaseEnabled,
    logLevel,
    simulation,
    showDeveloperTools,
    connectTimeout,
    receiveTimeout,
  ];
}
