import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/src/domain/entities/app_preferences.dart';
import 'package:finora_settings/src/domain/repositories/preferences_repository.dart';
import 'package:finora_settings/src/presentation/bloc/settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Why a biometric toggle did not take effect, or that it did.
enum BiometricToggleOutcome {
  changed,
  unavailable,
  notEnrolled,
  cancelled,
  failed,
  lockedOut,
}

/// Preferences editing. Every change is persisted immediately; the app root
/// listens to the repository to apply theme and locale.
final class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required this._preferences,
    required this._biometrics,
    required this._analytics,
  }) : super(const SettingsState());

  final PreferencesRepository _preferences;
  final BiometricAuthenticator _biometrics;
  final AnalyticsTracker _analytics;

  Future<void> load() async {
    final results = await Future.wait<Object>([
      _preferences.load(),
      _biometrics.availability(),
    ]);
    if (isClosed) return;
    emit(
      state.copyWith(
        status: SettingsStatus.ready,
        preferences: results[0] as AppPreferences,
        biometrics: results[1] as BiometricAvailability,
      ),
    );
  }

  Future<void> setTheme(ThemePreference theme) => _save(
    state.preferences.copyWith(theme: theme),
    event: AnalyticsEvent('theme_changed', parameters: {'theme': theme.key}),
  );

  Future<void> setLanguage(LanguagePreference language) => _save(
    state.preferences.copyWith(language: language),
    event: AnalyticsEvent(
      'language_changed',
      parameters: {'language': language.key},
    ),
  );

  Future<void> setHaptics({required bool enabled}) => _save(
    state.preferences.copyWith(hapticsEnabled: enabled),
    event: AnalyticsEvent('haptics_changed', parameters: {'enabled': enabled}),
  );

  /// Turning biometric unlock on requires a successful biometric check
  /// first, so the user proves the device can actually do it before the
  /// lock screen depends on it. Turning it off needs no check.
  Future<BiometricToggleOutcome> setBiometricUnlock({
    required bool enabled,
  }) async {
    if (!enabled) {
      await _save(
        state.preferences.copyWith(biometricUnlockEnabled: false),
        event: AnalyticsEvent(
          'biometric_unlock_changed',
          parameters: const {'enabled': false},
        ),
      );
      return BiometricToggleOutcome.changed;
    }
    switch (state.biometrics) {
      case BiometricAvailability.unsupported:
        return BiometricToggleOutcome.unavailable;
      case BiometricAvailability.notEnrolled:
        return BiometricToggleOutcome.notEnrolled;
      case BiometricAvailability.available:
        break;
    }
    emit(state.copyWith(isVerifyingBiometrics: true));
    final result = await _biometrics.authenticate(
      reason: 'Confirm it is you to turn on biometric unlock',
    );
    if (isClosed) return BiometricToggleOutcome.cancelled;
    emit(state.copyWith(isVerifyingBiometrics: false));
    switch (result) {
      case BiometricResult.success:
        await _save(
          state.preferences.copyWith(biometricUnlockEnabled: true),
          event: AnalyticsEvent(
            'biometric_unlock_changed',
            parameters: const {'enabled': true},
          ),
        );
        return BiometricToggleOutcome.changed;
      case BiometricResult.cancelled:
        return BiometricToggleOutcome.cancelled;
      case BiometricResult.lockedOut:
        return BiometricToggleOutcome.lockedOut;
      case BiometricResult.failed:
      case BiometricResult.unavailable:
        return BiometricToggleOutcome.failed;
    }
  }

  Future<void> _save(
    AppPreferences preferences, {
    required AnalyticsEvent event,
  }) async {
    if (preferences == state.preferences) return;
    // Written before it is shown: the app root re-themes from the
    // repository's change stream, so showing an unsaved choice here would
    // leave the page and the app disagreeing.
    await _preferences.save(preferences);
    if (isClosed) return;
    emit(state.copyWith(preferences: preferences));
    _analytics.track(event);
  }
}
