enum BiometricAvailability {
  /// Hardware present and at least one biometric enrolled.
  available,

  /// Hardware present but nothing enrolled.
  notEnrolled,

  /// No usable hardware, or the platform (web) has no biometric API.
  unsupported,
}

enum BiometricResult { success, failed, cancelled, lockedOut, unavailable }

/// Platform biometric prompt behind an interface so the app lock flow can be
/// tested and so the web gets a graceful "unsupported" instead of a crash.
abstract interface class BiometricAuthenticator {
  Future<BiometricAvailability> availability();

  Future<BiometricResult> authenticate({required String reason});
}

/// Used on platforms without biometrics (web) and in tests.
final class UnsupportedBiometricAuthenticator
    implements BiometricAuthenticator {
  const UnsupportedBiometricAuthenticator();

  @override
  Future<BiometricAvailability> availability() async =>
      BiometricAvailability.unsupported;

  @override
  Future<BiometricResult> authenticate({required String reason}) async =>
      BiometricResult.unavailable;
}
