import 'dart:async';

import 'package:finora_core/finora_core.dart';
import 'package:finora_security/src/session/session.dart';
import 'package:finora_security/src/session/session_policy.dart';
import 'package:finora_security/src/session/session_store.dart';

/// Reasons a session ended, so the UI can explain itself.
enum SessionEndReason { signedOut, expired, inactivity, refreshFailed }

sealed class SessionState {
  const SessionState();
}

final class NoSession extends SessionState {
  const NoSession({this.endReason});

  final SessionEndReason? endReason;
}

final class ActiveSession extends SessionState {
  const ActiveSession(this.session);

  final Session session;
}

/// Owns the current session: restore on launch, start on login, renew, end
/// on logout/expiry/inactivity. Emits [SessionState] changes for the router
/// and the auth feature; the networking layer reads tokens through it.
final class SessionManager {
  SessionManager({
    required this._store,
    required this._clock,
    this.policy = const SessionPolicy(),
  });

  final SessionStore _store;
  final Clock _clock;
  final SessionPolicy policy;

  final _controller = StreamController<SessionState>.broadcast();
  SessionState _state = const NoSession();
  DateTime? _lastActivity;

  SessionState get state => _state;

  Stream<SessionState> get changes => _controller.stream;

  Session? get currentSession => switch (_state) {
    ActiveSession(:final session) => session,
    NoSession() => null,
  };

  /// Loads a persisted session; an expired one is discarded.
  ///
  /// A no-op while a session is already active: re-reading the store would
  /// re-emit the same session, and listeners that react to an active session
  /// by restoring would otherwise feed back into themselves.
  Future<void> restore() async {
    if (_state is ActiveSession) return;
    final stored = await _store.read();
    if (stored == null) return;
    if (stored.isExpiredAt(_clock.now())) {
      await _store.clear();
      _emit(const NoSession(endReason: SessionEndReason.expired));
      return;
    }
    _lastActivity = _clock.now();
    _emit(ActiveSession(stored));
  }

  Future<void> start(Session session) async {
    await _store.write(session);
    _lastActivity = _clock.now();
    _emit(ActiveSession(session));
  }

  /// Replaces the tokens of the active session after a refresh.
  Future<void> renew(Session session) async {
    if (_state is! ActiveSession) return;
    await _store.write(session);
    _emit(ActiveSession(session));
  }

  Future<void> end({
    SessionEndReason reason = SessionEndReason.signedOut,
  }) async {
    await _store.clear();
    _lastActivity = null;
    _emit(NoSession(endReason: reason));
  }

  /// Call on user interaction. Returns `false` and ends the session when the
  /// inactivity timeout has elapsed since the previous activity.
  Future<bool> recordActivity() async {
    final session = currentSession;
    if (session == null) return false;
    final now = _clock.now();
    final last = _lastActivity;
    if (last != null && now.difference(last) >= policy.inactivityTimeout) {
      await end(reason: SessionEndReason.inactivity);
      return false;
    }
    _lastActivity = now;
    return true;
  }

  /// True when the token expires within the policy's renewal window.
  bool get shouldRenewSoon {
    final session = currentSession;
    if (session == null) return false;
    return session.expiresAt.difference(_clock.now()) <= policy.renewBefore;
  }

  void _emit(SessionState state) {
    _state = state;
    if (!_controller.isClosed) _controller.add(state);
  }

  Future<void> dispose() => _controller.close();
}
