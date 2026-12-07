import 'dart:async';

import 'package:finora_networking/src/auth/auth_token_store.dart';

/// Guarantees that concurrent 401s trigger exactly one refresh call: the
/// first caller starts it, later callers await the same future.
final class TokenRefreshCoordinator {
  TokenRefreshCoordinator({
    required this._refresher,
    this._onSessionExpired,
  });

  final TokenRefresher _refresher;
  final void Function()? _onSessionExpired;
  Future<String?>? _inFlight;

  bool get isRefreshing => _inFlight != null;

  /// Resolves to the new access token, or `null` when the session is over.
  Future<String?> refresh() {
    final existing = _inFlight;
    if (existing != null) return existing;
    final future = _performRefresh();
    _inFlight = future;
    return future;
  }

  Future<String?> _performRefresh() async {
    try {
      final token = await _refresher.refreshAccessToken();
      if (token == null) _onSessionExpired?.call();
      return token;
    } on Object {
      _onSessionExpired?.call();
      return null;
    } finally {
      _inFlight = null;
    }
  }
}
