/// How long a session may live and how long the user may be idle.
final class SessionPolicy {
  const SessionPolicy({
    this.inactivityTimeout = const Duration(minutes: 15),
    this.renewBefore = const Duration(minutes: 2),
  });

  /// Stricter policy for the web, where the secure store is weaker.
  const SessionPolicy.web()
    : inactivityTimeout = const Duration(minutes: 5),
      renewBefore = const Duration(minutes: 2);

  /// Idle time after which the session is ended even if the token is valid.
  final Duration inactivityTimeout;

  /// Window before `expiresAt` in which a refresh should be attempted
  /// proactively instead of waiting for a 401.
  final Duration renewBefore;
}
