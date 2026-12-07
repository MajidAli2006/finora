import 'package:finora_settings/finora_settings.dart';
import 'package:finora_settings/src/data/repositories/local_preferences_repository.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryKeyValueStore store;
  late LocalPreferencesRepository repository;

  setUp(() {
    store = InMemoryKeyValueStore();
    repository = LocalPreferencesRepository(store);
  });

  tearDown(() => repository.dispose());

  test('returns defaults when nothing is stored', () async {
    expect(await repository.load(), AppPreferences.defaults);
  });

  test('persists, round-trips and broadcasts changes', () async {
    const prefs = AppPreferences(
      theme: ThemePreference.dark,
      language: LanguagePreference.arabic,
      biometricUnlockEnabled: true,
      hapticsEnabled: false,
    );
    final emitted = expectLater(repository.changes, emits(prefs));
    await repository.save(prefs);
    await emitted;
    expect(await LocalPreferencesRepository(store).load(), prefs);
  });

  test('tolerates unknown or missing stored values', () async {
    await store.write(LocalPreferencesRepository.storageKey, {
      'theme': 'sepia',
      'haptics': null,
    });
    final loaded = await repository.load();
    expect(loaded.theme, ThemePreference.system);
    expect(loaded.language, LanguagePreference.system);
    expect(loaded.hapticsEnabled, isTrue);
    expect(loaded.biometricUnlockEnabled, isFalse);
  });
}
