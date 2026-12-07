/// Read side of the session the auth interceptor needs. Implemented at the
/// app level over the security package's session manager so that networking
/// never depends on how sessions are stored.
abstract interface class AuthTokenStore {
  Future<String?> readAccessToken();
}

/// Obtains a new access token when the current one is rejected. Returns
/// `null` when the session cannot be renewed; the coordinator then reports an
/// expired session.
abstract interface class TokenRefresher {
  Future<String?> refreshAccessToken();
}
