import 'package:finora_app/l10n/generated/app_localizations.dart';
import 'package:finora_app/src/app/app_lock_gate.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final class _ScriptedBiometrics implements BiometricAuthenticator {
  _ScriptedBiometrics(this.result);

  BiometricResult result;
  int prompts = 0;

  @override
  Future<BiometricAvailability> availability() async =>
      BiometricAvailability.available;

  @override
  Future<BiometricResult> authenticate({required String reason}) async {
    prompts++;
    return result;
  }
}

void main() {
  late MutableClock clock;
  late AppLockController controller;
  late _ScriptedBiometrics biometrics;

  setUp(() {
    clock = MutableClock(DateTime(2026, 6, 1, 9));
    // The default policy locks after thirty seconds in the background.
    controller = AppLockController(clock: clock);
    biometrics = _ScriptedBiometrics(BiometricResult.success);
  });

  Future<void> pumpGate(WidgetTester tester, {bool enabled = true}) =>
      tester.pumpApp(
        AppLockGate(
          controller: controller,
          biometrics: biometrics,
          enabled: enabled,
          child: const Text('content'),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      );

  Future<void> background(WidgetTester tester, Duration forHowLong) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advance(forHowLong);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  final lockScreen = find.byKey(const ValueKey('lock'));

  group('AppLockGate', () {
    testWidgets('covers the content after a long enough stay in the '
        'background', (tester) async {
      await pumpGate(tester);
      expect(lockScreen, findsNothing);

      await background(tester, const Duration(seconds: 31));
      expect(lockScreen, findsOneWidget);
      expect(find.text('Finora is locked'), findsOneWidget);
    });

    testWidgets('a brief switch away does not lock', (tester) async {
      await pumpGate(tester);
      await background(tester, const Duration(seconds: 5));
      expect(lockScreen, findsNothing);
    });

    testWidgets('never locks while the setting is off', (tester) async {
      await pumpGate(tester, enabled: false);
      await background(tester, const Duration(minutes: 10));
      expect(lockScreen, findsNothing);
    });

    testWidgets('a successful biometric check removes the cover', (
      tester,
    ) async {
      await pumpGate(tester);
      await background(tester, const Duration(minutes: 1));
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(biometrics.prompts, 1);
      expect(lockScreen, findsNothing);
      expect(controller.isLocked, isFalse);
    });

    testWidgets('a failed check keeps the cover and explains why', (
      tester,
    ) async {
      biometrics.result = BiometricResult.failed;
      await pumpGate(tester);
      await background(tester, const Duration(minutes: 1));
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(lockScreen, findsOneWidget);
      expect(
        find.text("We couldn't verify it's you. Try again."),
        findsOneWidget,
      );
      expect(controller.isLocked, isTrue);
    });

    testWidgets('unavailable biometrics fall through so nobody is trapped', (
      tester,
    ) async {
      biometrics.result = BiometricResult.unavailable;
      await pumpGate(tester);
      await background(tester, const Duration(minutes: 1));
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(lockScreen, findsNothing);
    });
  });
}
