import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_app/src/config/environments.dart';
import 'package:finora_app/src/di/composition_root.dart';
import 'package:finora_app/src/session/session_controller.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_authentication/src/data/sources/auth_data_source.dart';
import 'package:finora_authentication/src/data/sources/mock_auth_data_source.dart';
import 'package:finora_authentication/src/data/sources/remote_auth_data_source.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_notifications/finora_notifications.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/finora_settings.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  // Mock sources read their fixtures through the asset bundle.
  TestWidgetsFlutterBinding.ensureInitialized();
  late GetIt getIt;

  setUp(() => getIt = GetIt.asNewInstance());
  tearDown(() => getIt.reset());

  Future<GetIt> configure(AppEnvironment environment) =>
      CompositionRoot.configure(
        environment,
        container: getIt,
        keyValueStore: InMemoryKeyValueStore(),
        secureStore: InMemorySecureStore(),
        biometrics: const UnsupportedBiometricAuthenticator(),
      );

  test('the demo graph resolves every repository on mock data', () async {
    await configure(Environments.demo);

    expect(getIt<AuthDataSource>(), isA<MockAuthDataSource>());
    expect(getIt<AuthRepository>(), isNotNull);
    expect(getIt<AccountRepository>(), isNotNull);
    expect(getIt<AccountPreferencesRepository>(), isNotNull);
    expect(getIt<TransactionRepository>(), isNotNull);
    expect(getIt<SavingsGoalRepository>(), isNotNull);
    expect(getIt<NotificationRepository>(), isNotNull);
    expect(getIt<PreferencesRepository>(), isNotNull);
    expect(getIt<SessionController>(), isNotNull);
    expect(getIt<NotificationsCubit>(), same(getIt<NotificationsCubit>()));
    expect(getIt<SessionManager>().policy, const SessionPolicy());
  });

  test('demo flags are loaded and can be overridden', () async {
    await configure(Environments.demo);
    final flags = getIt<FeatureFlags>();
    expect(flags.isEnabled(FinoraFlags.spendingForecast), isTrue);
    expect(flags.supportsOverrides, isTrue);
    expect(
      flags.resolve(FinoraFlags.spendingForecast).origin,
      FlagValueOrigin.environment,
    );
  });

  test('production uses remote sources and forbids flag overrides', () async {
    await configure(Environments.production);
    expect(getIt<AuthDataSource>(), isA<RemoteAuthDataSource>());
    expect(getIt<ApiClient>(), isNotNull);
    final flags = getIt<FeatureFlags>();
    expect(flags.supportsOverrides, isFalse);
    expect(flags.isEnabled(FinoraFlags.spendingForecast), isFalse);
  });

  test('the demo account signs in end to end through the real graph', () async {
    await configure(Environments.demo);
    final result = await getIt<AuthRepository>().signIn(
      Environments.demoCredentials,
    );
    expect(result.failureOrNull, isNull);
    expect(result.valueOrNull?.displayName, 'Alex Morgan');
    expect(getIt<SessionManager>().currentSession, isNotNull);
  });
}
