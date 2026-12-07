import 'dart:async';

import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/finora_settings.dart';
import 'package:finora_settings/src/data/repositories/local_preferences_repository.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockBiometrics extends Mock implements BiometricAuthenticator {}

class _MockPreferences extends Mock implements PreferencesRepository {}

void main() {
  late InMemoryKeyValueStore store;
  late LocalPreferencesRepository preferences;
  late _MockBiometrics biometrics;
  late RecordingAnalyticsTracker analytics;

  setUpAll(() {
    registerFallbackValue(AppPreferences.defaults);
  });

  setUp(() {
    store = InMemoryKeyValueStore();
    preferences = LocalPreferencesRepository(store);
    biometrics = _MockBiometrics();
    analytics = RecordingAnalyticsTracker();
  });

  tearDown(() => preferences.dispose());

  SettingsCubit build() => SettingsCubit(
    preferences: preferences,
    biometrics: biometrics,
    analytics: analytics,
  );

  void stubAvailability(BiometricAvailability availability) => when(
    () => biometrics.availability(),
  ).thenAnswer((_) async => availability);

  test('load reads preferences and probes biometrics once', () async {
    await preferences.save(const AppPreferences(theme: ThemePreference.dark));
    stubAvailability(BiometricAvailability.available);
    final cubit = build();
    await cubit.load();
    expect(cubit.state.status, SettingsStatus.ready);
    expect(cubit.state.preferences.theme, ThemePreference.dark);
    expect(cubit.state.biometrics, BiometricAvailability.available);
    verify(() => biometrics.availability()).called(1);
    await cubit.close();
  });

  test('theme and language changes persist and are tracked', () async {
    stubAvailability(BiometricAvailability.unsupported);
    final cubit = build();
    await cubit.load();
    await cubit.setTheme(ThemePreference.light);
    await cubit.setLanguage(LanguagePreference.arabic);
    await cubit.setLanguage(LanguagePreference.arabic); // no-op

    final stored = await LocalPreferencesRepository(store).load();
    expect(stored.theme, ThemePreference.light);
    expect(stored.language, LanguagePreference.arabic);
    expect(analytics.events.map((e) => e.name), [
      'theme_changed',
      'language_changed',
    ]);
    await cubit.close();
  });

  group('biometric unlock', () {
    test('cannot be enabled when the device does not support it', () async {
      stubAvailability(BiometricAvailability.unsupported);
      final cubit = build();
      await cubit.load();
      expect(
        await cubit.setBiometricUnlock(enabled: true),
        BiometricToggleOutcome.unavailable,
      );
      expect(cubit.state.preferences.biometricUnlockEnabled, isFalse);
      verifyNever(() => biometrics.authenticate(reason: any(named: 'reason')));
      await cubit.close();
    });

    test('requires a successful check before enabling', () async {
      stubAvailability(BiometricAvailability.available);
      when(
        () => biometrics.authenticate(reason: any(named: 'reason')),
      ).thenAnswer((_) async => BiometricResult.cancelled);
      final cubit = build();
      await cubit.load();

      expect(
        await cubit.setBiometricUnlock(enabled: true),
        BiometricToggleOutcome.cancelled,
      );
      expect(cubit.state.preferences.biometricUnlockEnabled, isFalse);
      expect(cubit.state.isVerifyingBiometrics, isFalse);

      when(
        () => biometrics.authenticate(reason: any(named: 'reason')),
      ).thenAnswer((_) async => BiometricResult.success);
      expect(
        await cubit.setBiometricUnlock(enabled: true),
        BiometricToggleOutcome.changed,
      );
      expect(
        (await LocalPreferencesRepository(store).load()).biometricUnlockEnabled,
        isTrue,
      );
      expect(analytics.events.single.parameters, {'enabled': true});
      await cubit.close();
    });

    test('disabling never prompts', () async {
      await preferences.save(
        const AppPreferences(biometricUnlockEnabled: true),
      );
      stubAvailability(BiometricAvailability.available);
      final cubit = build();
      await cubit.load();
      expect(
        await cubit.setBiometricUnlock(enabled: false),
        BiometricToggleOutcome.changed,
      );
      verifyNever(() => biometrics.authenticate(reason: any(named: 'reason')));
      expect(cubit.state.preferences.biometricUnlockEnabled, isFalse);
      await cubit.close();
    });
  });

  test('a save that lands after the cubit closes neither emits nor throws', () {
    return runZonedGuarded(
      () async {
        final repository = _MockPreferences();
        when(repository.load).thenAnswer((_) async => AppPreferences.defaults);
        final pending = Completer<void>();
        when(
          () => repository.save(any()),
        ).thenAnswer((_) => pending.future);
        stubAvailability(BiometricAvailability.unsupported);
        final cubit = SettingsCubit(
          preferences: repository,
          biometrics: biometrics,
          analytics: analytics,
        );
        await cubit.load();

        final saving = cubit.setTheme(ThemePreference.light);
        await cubit.close();
        pending.complete();
        await saving;

        expect(
          cubit.state.preferences.theme,
          ThemePreference.system,
          reason: 'the state is not changed after close',
        );
        expect(analytics.events, isEmpty, reason: 'no event after close');
      },
      (error, _) => fail('a late save must not throw: $error'),
    );
  });
}
