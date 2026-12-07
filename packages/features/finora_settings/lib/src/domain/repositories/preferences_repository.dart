import 'package:finora_settings/src/domain/entities/app_preferences.dart';

/// Persists [AppPreferences] and broadcasts every change so the app root
/// can re-theme and re-localise live.
abstract interface class PreferencesRepository {
  Future<AppPreferences> load();

  Future<void> save(AppPreferences preferences);

  Stream<AppPreferences> get changes;

  /// Releases the change stream; called once by the composition root.
  Future<void> dispose();
}
