import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_security/finora_security.dart';

/// Renews a session against the auth API's refresh endpoint.
///
/// It lives in this feature's data layer because this is the one place
/// that knows the shape of the auth API; the app hands [renew] to the
/// networking layer's token refresher, which decides when to call it.
///
/// A reply without a usable access token and lifetime is reported as "no
/// renewal" rather than thrown, so a malformed reply ends the session the
/// same way a rejected one does. Transport and HTTP failures propagate as
/// the client's typed exceptions.
final class RemoteSessionRenewer {
  const RemoteSessionRenewer({required this._client, required this._clock});

  static const path = '/auth/refresh';

  final ApiClient _client;
  final Clock _clock;

  Future<Session?> renew(Session current) async {
    final refreshToken = current.refreshToken;
    if (refreshToken == null) return null;
    final body = await _client.post(path, body: {'refreshToken': refreshToken});
    final accessToken = body['accessToken'];
    final expiresIn = body['expiresIn'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        expiresIn is! num ||
        expiresIn <= 0) {
      return null;
    }
    final rotated = body['refreshToken'];
    final now = _clock.now();
    return current.copyWith(
      accessToken: accessToken,
      refreshToken: rotated is String && rotated.isNotEmpty
          ? rotated
          : refreshToken,
      issuedAt: now,
      expiresAt: now.add(Duration(seconds: expiresIn.toInt())),
    );
  }
}
