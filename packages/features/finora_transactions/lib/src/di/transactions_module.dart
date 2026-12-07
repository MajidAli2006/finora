import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_transactions/src/data/models/transaction_dto.dart';
import 'package:finora_transactions/src/data/repositories/transaction_repository_impl.dart';
import 'package:finora_transactions/src/data/sources/mock_transaction_data_source.dart';
import 'package:finora_transactions/src/data/sources/remote_transaction_data_source.dart';
import 'package:finora_transactions/src/data/sources/transaction_data_source.dart';
import 'package:finora_transactions/src/domain/repositories/transaction_repository.dart';
import 'package:get_it/get_it.dart';

/// Registers the feature's data layer. Expects the composition root to have
/// registered [AppEnvironment], [Clock], [Logger], [ApiClient], a
/// [KeyValueStore] for caches beforehand.
void registerTransactionsModule(GetIt getIt) {
  getIt
    ..registerLazySingleton<TransactionDataSource>(() {
      final environment = getIt<AppEnvironment>();
      if (environment.useMockData) {
        return MockTransactionDataSource(
          fixtures: const AssetFixtureReader(package: 'finora_transactions'),
          simulator: LatencySimulator(environment.simulation),
          clock: getIt<Clock>(),
        );
      }
      return RemoteTransactionDataSource(getIt<ApiClient>());
    })
    ..registerLazySingleton<TransactionRepository>(
      () => TransactionRepositoryImpl(
        source: getIt<TransactionDataSource>(),
        cache: getIt<SessionScopedStores>().register(
          CacheStore<List<TransactionDto>>(
            store: PrefixedKeyValueStore(
              delegate: getIt<KeyValueStore>(),
              prefix: 'transactions',
            ),
            converter: JsonConverter.listOf(
              JsonConverter<TransactionDto>(
                toJson: (dto) => dto.toJson(),
                fromJson: (json) =>
                    TransactionDto.fromJson(json! as Map<String, Object?>),
              ),
            ),
            clock: getIt<Clock>(),
            policy: const CachePolicy(timeToLive: Duration(hours: 12)),
          ),
        ),
        logger: getIt<Logger>(),
      ),
    );
}
