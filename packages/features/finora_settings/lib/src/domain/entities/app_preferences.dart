import 'package:equatable/equatable.dart';

/// Light, dark or follow the device.
enum ThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const ThemePreference(this.key);

  final String key;

  static ThemePreference fromKey(String? key) => values.firstWhere(
    (value) => value.key == key,
    orElse: () => ThemePreference.system,
  );
}

/// A fixed language, or follow the device.
enum LanguagePreference {
  system('system', null),
  english('en', 'en'),
  arabic('ar', 'ar');

  const LanguagePreference(this.key, this.languageCode);

  final String key;

  /// Null means use the device locale.
  final String? languageCode;

  static LanguagePreference fromKey(String? key) => values.firstWhere(
    (value) => value.key == key,
    orElse: () => LanguagePreference.system,
  );
}

/// Device-local preferences. None of this is account data, so it is never
/// sent to a server and is lost on reinstall by design.
final class AppPreferences extends Equatable {
  const AppPreferences({
    this.theme = ThemePreference.system,
    this.language = LanguagePreference.system,
    this.biometricUnlockEnabled = false,
    this.hapticsEnabled = true,
  });

  static const defaults = AppPreferences();

  final ThemePreference theme;
  final LanguagePreference language;
  final bool biometricUnlockEnabled;
  final bool hapticsEnabled;

  AppPreferences copyWith({
    ThemePreference? theme,
    LanguagePreference? language,
    bool? biometricUnlockEnabled,
    bool? hapticsEnabled,
  }) => AppPreferences(
    theme: theme ?? this.theme,
    language: language ?? this.language,
    biometricUnlockEnabled:
        biometricUnlockEnabled ?? this.biometricUnlockEnabled,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
  );

  @override
  List<Object?> get props => [
    theme,
    language,
    biometricUnlockEnabled,
    hapticsEnabled,
  ];
}
