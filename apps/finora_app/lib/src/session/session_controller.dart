import 'dart:async';

import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_security/finora_security.dart';
import 'package:flutter/foundation.dart';

/// The app's view of "who is signed in": the security package owns the
/// session, the authentication feature knows the user, and this joins the
/// two for the router and the shell.
///
/// When a session ends, `onSessionEnded` clears the last person's cached
/// data and per-session objects. Routing to the public welcome screen does
/// not wait on it, but the next sign-in does, so no one is ever shown data
/// left behind by whoever used the device before them.
final class SessionController extends ChangeNotifier {
  SessionController({
    required this._sessions,
    required this._auth,
    required this._logger,
    this._onSessionEnded,
  }) {
    _subscription = _sessions.changes.listen(_onSessionChanged);
  }

  final SessionManager _sessions;
  final AuthRepository _auth;
  final Logger _logger;
  final Future<void> Function()? _onSessionEnded;
  late final StreamSubscription<SessionState> _subscription;

  AuthUser? _user;
  bool _restored = false;
  SessionEndReason? _lastEndReason;
  Future<Result<AuthUser?>>? _inFlightRestore;
  Future<void>? _cleanup;

  AuthUser? get user => _user;

  bool get isSignedIn => _sessions.currentSession != null;

  /// False until the stored session has been checked, so the router can
  /// hold on a splash rather than flash the welcome screen.
  bool get isRestored => _restored;

  /// Why the last session ended, consumed once by whoever shows the message.
  SessionEndReason? takeEndReason() {
    final reason = _lastEndReason;
    _lastEndReason = null;
    return reason;
  }

  Future<void> restore() async {
    final result = await _restoreUser();
    _user = _sessions.currentSession == null ? null : result.valueOrNull;
    _restored = true;
    notifyListeners();
  }

  /// One restore at a time: a session becoming active while the user is
  /// still being fetched joins the fetch in progress rather than starting
  /// another.
  Future<Result<AuthUser?>> _restoreUser() {
    final inFlight = _inFlightRestore;
    if (inFlight != null) return inFlight;
    final started = _auth.restore();
    _inFlightRestore = started;
    return started.whenComplete(() => _inFlightRestore = null);
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> _onSessionChanged(SessionState state) async {
    switch (state) {
      case ActiveSession(:final session):
        if (_user == null) {
          // Finish clearing the previous person's data before fetching the
          // new user, so their first screen can never read a stale cache.
          await _cleanup;
          final result = await _restoreUser();
          // The session may have ended, or another account signed in,
          // while the user was being fetched; a result for a session that
          // is no longer current is dropped rather than shown to whoever
          // comes next.
          if (_sessions.currentSession?.userId != session.userId) return;
          _user = result.valueOrNull;
        }
      case NoSession(:final endReason):
        _user = null;
        if (endReason != null && endReason != SessionEndReason.signedOut) {
          _lastEndReason = endReason;
          _logger.info('Session ended: ${endReason.name}', tag: 'session');
        }
        // Routing to welcome is immediate; the cleanup runs behind it and
        // the next sign-in waits on it above.
        _cleanup = _onSessionEnded?.call();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
