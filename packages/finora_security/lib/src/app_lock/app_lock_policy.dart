/// When the app should demand a biometric unlock after returning from the
/// background.
final class AppLockPolicy {
  const AppLockPolicy({this.lockAfterBackground = const Duration(seconds: 30)});

  /// Background time after which the lock screen appears. Zero means always.
  final Duration lockAfterBackground;
}
