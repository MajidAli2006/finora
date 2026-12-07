import 'package:finora_networking/finora_networking.dart';
import 'package:finora_security/finora_security.dart';

/// Lets the networking layer read and refresh tokens without knowing the
/// session manager. Refresh is a placeholder that renews against the stored
/// refresh token through the API; with no refresh token the session simply
/// expires, which the manager reports and the router acts on.
final class SessionTokenStore implements AuthTokenStore, TokenRefresher {
  SessionTokenStore(this._sessions, this._refresh);

  final SessionManager _sessions;
  final Future<Session?> Function(Session current) _refresh;

  @override
  Future<String?> readAccessToken() async =>
      _sessions.currentSession?.accessToken;

  @override
  Future<String?> refreshAccessToken() async {
    final current = _sessions.currentSession;
    if (current == null || current.refreshToken == null) return null;
    final renewed = await _refresh(current);
    if (renewed == null) return null;
    await _sessions.renew(renewed);
    return renewed.accessToken;
  }
}
