import 'package:finora_security/src/session/session.dart';

/// Persistence of the current [Session] across launches.
abstract interface class SessionStore {
  Future<Session?> read();

  Future<void> write(Session session);

  Future<void> clear();
}
