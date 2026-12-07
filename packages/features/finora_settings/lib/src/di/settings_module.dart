import 'package:finora_settings/src/data/repositories/local_preferences_repository.dart';
import 'package:finora_settings/src/domain/repositories/preferences_repository.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:get_it/get_it.dart';

/// Registers preference persistence. Expects a [KeyValueStore] already
/// registered by the composition root.
void registerSettingsModule(GetIt getIt) {
  getIt.registerLazySingleton<PreferencesRepository>(
    () => LocalPreferencesRepository(
      PrefixedKeyValueStore(
        delegate: getIt<KeyValueStore>(),
        prefix: 'settings',
      ),
    ),
    dispose: (repository) async {
      await repository.dispose();
    },
  );
}
