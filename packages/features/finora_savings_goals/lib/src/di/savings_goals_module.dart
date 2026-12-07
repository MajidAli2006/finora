import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_savings_goals/src/data/repositories/savings_goal_repository_impl.dart';
import 'package:finora_savings_goals/src/data/sources/local_savings_goal_data_source.dart';
import 'package:finora_savings_goals/src/data/sources/remote_savings_goal_data_source.dart';
import 'package:finora_savings_goals/src/data/sources/savings_goal_data_source.dart';
import 'package:finora_savings_goals/src/domain/repositories/savings_goal_repository.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:get_it/get_it.dart';

/// Registers the feature's data layer. Expects the composition root to have
/// registered [AppEnvironment], [Clock], [Logger], [IdGenerator],
/// [ApiClient] and a [KeyValueStore] beforehand.
void registerSavingsGoalsModule(GetIt getIt) {
  getIt
    ..registerLazySingleton<SavingsGoalDataSource>(() {
      final environment = getIt<AppEnvironment>();
      if (environment.useMockData) {
        return LocalSavingsGoalDataSource(
          fixtures: const AssetFixtureReader(package: 'finora_savings_goals'),
          store: PrefixedKeyValueStore(
            delegate: getIt<KeyValueStore>(),
            prefix: 'savings-goals',
          ),
          simulator: LatencySimulator(environment.simulation),
          clock: getIt<Clock>(),
          ids: getIt<IdGenerator>(),
        );
      }
      return RemoteSavingsGoalDataSource(getIt<ApiClient>());
    })
    ..registerLazySingleton<SavingsGoalRepository>(
      () => SavingsGoalRepositoryImpl(
        source: getIt<SavingsGoalDataSource>(),
        logger: getIt<Logger>(),
      ),
    );
}
