import 'package:finora_security/finora_security.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalAuth extends Mock implements LocalAuthentication {}

void main() {
  late _MockLocalAuth localAuth;
  late LocalAuthBiometricAuthenticator authenticator;

  setUp(() {
    localAuth = _MockLocalAuth();
    authenticator = LocalAuthBiometricAuthenticator(localAuth: localAuth);
  });

  group('availability', () {
    test('available when supported and enrolled', () async {
      when(localAuth.isDeviceSupported).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(
        localAuth.getAvailableBiometrics,
      ).thenAnswer((_) async => [BiometricType.face]);
      expect(
        await authenticator.availability(),
        BiometricAvailability.available,
      );
    });

    test('notEnrolled when hardware exists but nothing is enrolled', () async {
      when(localAuth.isDeviceSupported).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(localAuth.getAvailableBiometrics).thenAnswer((_) async => []);
      expect(
        await authenticator.availability(),
        BiometricAvailability.notEnrolled,
      );
    });

    test(
      'unsupported when the device cannot check biometrics or the plugin '
      'throws',
      () async {
        when(localAuth.isDeviceSupported).thenAnswer((_) async => false);
        when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => false);
        expect(
          await authenticator.availability(),
          BiometricAvailability.unsupported,
        );
        when(
          localAuth.isDeviceSupported,
        ).thenThrow(PlatformException(code: 'x'));
        expect(
          await authenticator.availability(),
          BiometricAvailability.unsupported,
        );
      },
    );
  });

  group('authenticate', () {
    Future<void> stubAuth(Object outcome) async {
      final call = when(
        () => localAuth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          biometricOnly: true,
        ),
      );
      if (outcome is bool) {
        call.thenAnswer((_) async => outcome);
      } else {
        call.thenThrow(outcome);
      }
    }

    test('maps success and failure', () async {
      await stubAuth(true);
      expect(
        await authenticator.authenticate(reason: 'r'),
        BiometricResult.success,
      );
      await stubAuth(false);
      expect(
        await authenticator.authenticate(reason: 'r'),
        BiometricResult.failed,
      );
    });

    test('maps plugin exception codes', () async {
      Future<BiometricResult> outcomeOf(LocalAuthExceptionCode code) async {
        await stubAuth(LocalAuthException(code: code));
        return authenticator.authenticate(reason: 'r');
      }

      expect(
        await outcomeOf(LocalAuthExceptionCode.biometricLockout),
        BiometricResult.lockedOut,
      );
      expect(
        await outcomeOf(LocalAuthExceptionCode.noBiometricsEnrolled),
        BiometricResult.unavailable,
      );
      expect(
        await outcomeOf(LocalAuthExceptionCode.userCanceled),
        BiometricResult.cancelled,
      );
      expect(
        await outcomeOf(LocalAuthExceptionCode.deviceError),
        BiometricResult.failed,
      );
      await stubAuth(PlatformException(code: 'x'));
      expect(
        await authenticator.authenticate(reason: 'r'),
        BiometricResult.failed,
      );
    });

    test('requests biometric-only authentication', () async {
      await stubAuth(true);
      await authenticator.authenticate(reason: 'Unlock Finora');
      verify(
        () => localAuth.authenticate(
          localizedReason: 'Unlock Finora',
          biometricOnly: true,
        ),
      ).called(1);
    });
  });

  test(
    'UnsupportedBiometricAuthenticator reports unsupported and unavailable',
    () async {
      const unsupported = UnsupportedBiometricAuthenticator();
      expect(
        await unsupported.availability(),
        BiometricAvailability.unsupported,
      );
      expect(
        await unsupported.authenticate(reason: 'r'),
        BiometricResult.unavailable,
      );
    },
  );
}
