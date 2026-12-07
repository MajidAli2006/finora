import 'package:finora_accounts/src/data/models/account_dto.dart';
import 'package:finora_accounts/src/data/repositories/account_repository_impl.dart';
import 'package:finora_accounts/src/data/repositories/local_account_preferences.dart';
import 'package:finora_accounts/src/data/sources/account_data_source.dart';
import 'package:finora_accounts/src/data/sources/mock_account_data_source.dart';
import 'package:finora_accounts/src/data/sources/remote_account_data_source.dart';
import 'package:finora_accounts/src/domain/repositories/account_preferences_repository.dart';
import 'package:finora_accounts/src/domain/repositories/account_repository.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:get_it/get_it.dart';

/// Registers the feature's data layer. Expects the composition root to have
/// registered [AppEnvironment], [Clock], [Logger], [ApiClient], a
/// [KeyValueStore] and the [SessionScopedStores] beforehand.
void registerAccountsModule(GetIt getIt) {
  getIt
    ..registerLazySingleton<AccountDataSource>(() {
      final environment = getIt<AppEnvironment>();
      if (environment.useMockData) {
        return MockAccountDataSource(
          fixtures: const AssetFixtureReader(package: 'finora_accounts'),
          simulator: LatencySimulator(environment.simulation),
          clock: getIt<Clock>(),
        );
      }
      return RemoteAccountDataSource(getIt<ApiClient>());
    })
    ..registerLazySingleton<AccountRepository>(
      () => AccountRepositoryImpl(
        source: getIt<AccountDataSource>(),
        cache: getIt<SessionScopedStores>().register(
          CacheStore<List<AccountDto>>(
            store: PrefixedKeyValueStore(
              delegate: getIt<KeyValueStore>(),
              prefix: 'accounts',
            ),
            converter: JsonConverter.listOf(
              JsonConverter<AccountDto>(
                toJson: (dto) => dto.toJson(),
                fromJson: (json) =>
                    AccountDto.fromJson(json! as Map<String, Object?>),
              ),
            ),
            clock: getIt<Clock>(),
            policy: const CachePolicy(timeToLive: Duration(hours: 24)),
          ),
        ),
        logger: getIt<Logger>(),
      ),
    )
    ..registerLazySingleton<AccountPreferencesRepository>(
      () => LocalAccountPreferences(
        PrefixedKeyValueStore(
          delegate: getIt<KeyValueStore>(),
          prefix: 'accounts-preferences',
        ),
      ),
    );
}
