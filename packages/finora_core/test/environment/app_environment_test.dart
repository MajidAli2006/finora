import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  const base = AppEnvironment(
    flavor: EnvironmentFlavor.demo,
    appName: 'Finora Demo',
    apiBaseUrl: 'https://demo.invalid',
    useMockData: true,
    firebaseEnabled: false,
    logLevel: LogLevel.info,
  );

  group('AppEnvironment', () {
    test('exactly one flavour predicate holds for each flavour', () {
      for (final flavor in EnvironmentFlavor.values) {
        final environment = AppEnvironment(
          flavor: flavor,
          appName: base.appName,
          apiBaseUrl: base.apiBaseUrl,
          useMockData: base.useMockData,
          firebaseEnabled: base.firebaseEnabled,
          logLevel: base.logLevel,
        );
        final predicates = [
          environment.isDemo,
          environment.isDevelopment,
          environment.isProduction,
        ];
        expect(
          predicates.where((p) => p).length,
          1,
          reason: '$flavor must match one predicate',
        );
        expect(environment.isDemo, flavor == EnvironmentFlavor.demo);
        expect(
          environment.isDevelopment,
          flavor == EnvironmentFlavor.development,
        );
        expect(
          environment.isProduction,
          flavor == EnvironmentFlavor.production,
        );
      }
    });

    test('compares by value, so a copy with one changed field differs', () {
      const same = AppEnvironment(
        flavor: EnvironmentFlavor.demo,
        appName: 'Finora Demo',
        apiBaseUrl: 'https://demo.invalid',
        useMockData: true,
        firebaseEnabled: false,
        logLevel: LogLevel.info,
      );
      const differentTimeout = AppEnvironment(
        flavor: EnvironmentFlavor.demo,
        appName: 'Finora Demo',
        apiBaseUrl: 'https://demo.invalid',
        useMockData: true,
        firebaseEnabled: false,
        logLevel: LogLevel.info,
        receiveTimeout: Duration(seconds: 5),
      );
      expect(base, same);
      expect(base, isNot(differentTimeout));
    });

    test('defaults are conservative: no developer tools, instant-free '
        'simulation and bounded timeouts', () {
      expect(base.showDeveloperTools, isFalse);
      expect(base.simulation, const SimulationConfig());
      expect(base.connectTimeout, const Duration(seconds: 15));
      expect(base.receiveTimeout, const Duration(seconds: 20));
    });
  });
}
