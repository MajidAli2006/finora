import 'package:finora_authentication/src/data/repositories/auth_repository_impl.dart';
import 'package:finora_authentication/src/data/sources/auth_data_source.dart';
import 'package:finora_authentication/src/data/sources/mock_auth_data_source.dart';
import 'package:finora_authentication/src/data/sources/remote_auth_data_source.dart';
import 'package:finora_authentication/src/domain/repositories/auth_repository.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:get_it/get_it.dart';

/// Registers the feature's data layer. Expects [AppEnvironment], [Clock],
/// [Logger], [IdGenerator], [ApiClient] and [SessionManager] to be
/// registered already.
void registerAuthenticationModule(GetIt getIt) {
  getIt
    ..registerLazySingleton<AuthDataSource>(() {
      final environment = getIt<AppEnvironment>();
      if (environment.useMockData) {
        return MockAuthDataSource(
          fixtures: const AssetFixtureReader(package: 'finora_authentication'),
          simulator: LatencySimulator(environment.simulation),
          ids: getIt<IdGenerator>(),
        );
      }
      return RemoteAuthDataSource(getIt<ApiClient>());
    })
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        source: getIt<AuthDataSource>(),
        sessions: getIt<SessionManager>(),
        clock: getIt<Clock>(),
        logger: getIt<Logger>(),
      ),
    );
}
