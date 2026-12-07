import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_notifications/src/data/repositories/notification_repository_impl.dart';
import 'package:finora_notifications/src/data/sources/local_notification_data_source.dart';
import 'package:finora_notifications/src/data/sources/notification_data_source.dart';
import 'package:finora_notifications/src/data/sources/remote_notification_data_source.dart';
import 'package:finora_notifications/src/domain/repositories/notification_repository.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:get_it/get_it.dart';

/// Registers the feature's data layer. Expects [AppEnvironment], [Clock],
/// [Logger], [ApiClient] and a [KeyValueStore] to be registered already.
void registerNotificationsModule(GetIt getIt) {
  getIt
    ..registerLazySingleton<NotificationDataSource>(() {
      final environment = getIt<AppEnvironment>();
      if (environment.useMockData) {
        return LocalNotificationDataSource(
          fixtures: const AssetFixtureReader(package: 'finora_notifications'),
          store: PrefixedKeyValueStore(
            delegate: getIt<KeyValueStore>(),
            prefix: 'notifications',
          ),
          simulator: LatencySimulator(environment.simulation),
          clock: getIt<Clock>(),
        );
      }
      return RemoteNotificationDataSource(getIt<ApiClient>());
    })
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(
        source: getIt<NotificationDataSource>(),
        logger: getIt<Logger>(),
      ),
    );
}
