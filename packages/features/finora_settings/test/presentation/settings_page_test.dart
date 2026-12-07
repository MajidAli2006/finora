import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/finora_settings.dart';
import 'package:finora_settings/src/data/repositories/local_preferences_repository.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockBiometrics extends Mock implements BiometricAuthenticator {}

class _FakeNavigation implements SettingsNavigation {
  int openedFlags = 0;

  @override
  void openFeatureFlags() => openedFlags++;
}

void main() {
  late InMemoryKeyValueStore store;
  late LocalPreferencesRepository preferences;
  late _MockBiometrics biometrics;
  late _FakeNavigation navigation;
  late int signOuts;

  setUp(() {
    store = InMemoryKeyValueStore();
    preferences = LocalPreferencesRepository(store);
    biometrics = _MockBiometrics();
    navigation = _FakeNavigation();
    signOuts = 0;
    when(
      () => biometrics.availability(),
    ).thenAnswer((_) async => BiometricAvailability.unsupported);
  });

  tearDown(() => preferences.dispose());

  Future<void> pumpPage(
    WidgetTester tester, {
    bool showDeveloperTools = false,
    double textScale = 1,
  }) => tester.pumpApp(
    SettingsPage(
      createCubit: (_) => SettingsCubit(
        preferences: preferences,
        biometrics: biometrics,
        analytics: const NoOpAnalyticsTracker(),
      ),
      navigation: navigation,
      onSignOut: () async => signOuts++,
      appVersion: '1.0.0 (1)',
      showDeveloperTools: showDeveloperTools,
      displayName: 'Alex Morgan',
      email: 'demo@finora.app',
    ),
    localizationsDelegates: SettingsLocalizations.localizationsDelegates,
    textScale: textScale,
  );

  testWidgets('changing the theme persists it', (tester) async {
    await pumpPage(tester);
    await tester.pumpAndSettle();
    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('AM'), findsOneWidget);
    expect(find.text('Version 1.0.0 (1)'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      (await LocalPreferencesRepository(store).load()).theme,
      ThemePreference.dark,
    );
  });

  testWidgets('biometric toggle explains why it cannot turn on', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.pump();
    expect(find.text('Not available on this device.'), findsNWidgets(2));
    expect(
      (await LocalPreferencesRepository(store).load()).biometricUnlockEnabled,
      isFalse,
    );
  });

  testWidgets('developer tools are hidden unless enabled', (tester) async {
    await pumpPage(tester);
    await tester.pumpAndSettle();
    expect(find.text('Feature flags'), findsNothing);

    await pumpPage(tester, showDeveloperTools: true);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Feature flags'), 200);
    await tester.tap(find.text('Feature flags'));
    expect(navigation.openedFlags, 1);
  });

  testWidgets('signing out asks for confirmation first', (tester) async {
    await pumpPage(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(FinoraButton, 'Sign out'),
      200,
    );
    await tester.tap(find.widgetWithText(FinoraButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out of Finora?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(signOuts, 0);

    await tester.tap(find.widgetWithText(FinoraButton, 'Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(signOuts, 1);
  });

  testWidgets('feature flag inspector toggles an override', (tester) async {
    final flags = FeatureFlags(
      registry: FinoraFlags.all,
      overrides: OverrideFeatureFlagSource(InMemoryKeyValueStore()),
    );
    await flags.load();
    addTearDown(flags.dispose);
    await tester.pumpApp(
      FeatureFlagInspectorPage(flags: flags),
      localizationsDelegates: SettingsLocalizations.localizationsDelegates,
    );
    await tester.pumpAndSettle();
    expect(find.text('Reset overrides'), findsNothing);

    final forecast = find.ancestor(
      of: find.text(FinoraFlags.spendingForecast.key),
      matching: find.byType(FinoraCard),
    );
    await tester.tap(
      find.descendant(of: forecast, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();
    expect(flags.isEnabled(FinoraFlags.spendingForecast), isTrue);
    expect(find.text('Override'), findsOneWidget);

    await tester.tap(find.text('Reset overrides'));
    await tester.pumpAndSettle();
    expect(flags.isEnabled(FinoraFlags.spendingForecast), isFalse);
  });
  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('lays out at 300% text without overflowing', (tester) async {
    await pumpPage(tester, showDeveloperTools: true, textScale: 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Alex Morgan'), findsOneWidget);
  });
}
