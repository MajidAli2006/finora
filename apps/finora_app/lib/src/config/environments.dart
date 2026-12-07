import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';

/// The three build flavours, resolved once per `main_*.dart` entrypoint.
///
/// Production values that must not be committed (the API host, Firebase
/// options) arrive through `--dart-define`; the defaults here are safe
/// placeholders that make a misconfigured build obvious rather than silent.
abstract final class Environments {
  static const demo = AppEnvironment(
    flavor: EnvironmentFlavor.demo,
    appName: 'Finora Demo',
    apiBaseUrl: 'https://demo.invalid',
    useMockData: true,
    firebaseEnabled: false,
    logLevel: LogLevel.info,
    showDeveloperTools: true,
  );

  static const development = AppEnvironment(
    flavor: EnvironmentFlavor.development,
    appName: 'Finora Dev',
    apiBaseUrl: String.fromEnvironment(
      'FINORA_API_URL',
      defaultValue: 'http://localhost:8080/v1',
    ),
    useMockData: bool.fromEnvironment('FINORA_USE_MOCKS', defaultValue: true),
    firebaseEnabled: bool.fromEnvironment('FINORA_FIREBASE'),
    logLevel: LogLevel.debug,
    simulation: SimulationConfig(
      minLatency: Duration(milliseconds: 400),
      maxLatency: Duration(milliseconds: 1200),
      failureRate: 0.08,
    ),
    showDeveloperTools: true,
  );

  /// What a production build points at when `FINORA_API_URL` was not
  /// defined. `bootstrap` refuses to start on it, so a misconfigured
  /// release fails on launch instead of sending every request to a
  /// reserved host.
  static const placeholderApiUrl = 'https://api.finora.invalid/v1';

  static const production = AppEnvironment(
    flavor: EnvironmentFlavor.production,
    appName: 'Finora',
    apiBaseUrl: String.fromEnvironment(
      'FINORA_API_URL',
      defaultValue: placeholderApiUrl,
    ),
    useMockData: false,
    firebaseEnabled: bool.fromEnvironment('FINORA_FIREBASE'),
    logLevel: LogLevel.warning,
    simulation: SimulationConfig.instant,
  );

  /// The account bundled in the users fixture. Only offered when the
  /// environment runs on mock data.
  static const demoCredentials = Credentials(
    email: 'demo@finora.app',
    password: 'Finora123',
  );

  /// Shown in settings; CI stamps the real build number.
  static const appVersion = String.fromEnvironment(
    'FINORA_VERSION',
    defaultValue: '1.0.0',
  );
}
