import 'dart:async';

import 'package:finora_settings/src/domain/entities/app_preferences.dart';
import 'package:finora_settings/src/domain/repositories/preferences_repository.dart';
import 'package:finora_storage/finora_storage.dart';

/// Stores preferences as one JSON object. Missing or unknown values fall
/// back to defaults so an older install upgrades without migration.
final class LocalPreferencesRepository implements PreferencesRepository {
  LocalPreferencesRepository(this._store);

  static const storageKey = 'preferences';

  final KeyValueStore _store;
  final _changes = StreamController<AppPreferences>.broadcast();

  @override
  Stream<AppPreferences> get changes => _changes.stream;

  @override
  Future<AppPreferences> load() async {
    final raw = await _store.read(storageKey);
    if (raw is! Map<Object?, Object?>) return AppPreferences.defaults;
    return AppPreferences(
      theme: ThemePreference.fromKey(raw['theme'] as String?),
      language: LanguagePreference.fromKey(raw['language'] as String?),
      biometricUnlockEnabled: raw['biometricUnlock'] == true,
      hapticsEnabled: raw['haptics'] != false,
    );
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    await _store.write(storageKey, {
      'theme': preferences.theme.key,
      'language': preferences.language.key,
      'biometricUnlock': preferences.biometricUnlockEnabled,
      'haptics': preferences.hapticsEnabled,
    });
    _changes.add(preferences);
  }

  @override
  Future<void> dispose() => _changes.close();
}
