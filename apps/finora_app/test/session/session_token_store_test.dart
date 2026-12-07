import 'package:finora_app/src/session/session_token_store.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_security/finora_security.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SessionManager sessions;
  final clock = FixedClock(DateTime(2026, 6, 15, 12));

  Session session({String? refreshToken, String accessToken = 'access-1'}) =>
      Session(
        userId: 'u',
        accessToken: accessToken,
        refreshToken: refreshToken,
        issuedAt: clock.now(),
        expiresAt: clock.now().add(const Duration(hours: 1)),
      );

  setUp(() {
    sessions = SessionManager(
      store: SecureSessionStore(InMemorySecureStore()),
      clock: clock,
    );
  });

  tearDown(() => sessions.dispose());

  group('SessionTokenStore', () {
    test(
      'exposes the active access token and nothing when signed out',
      () async {
        final store = SessionTokenStore(sessions, (_) async => null);
        expect(await store.readAccessToken(), isNull);
        await sessions.start(session());
        expect(await store.readAccessToken(), 'access-1');
      },
    );

    test('does not attempt a refresh without a refresh token', () async {
      var attempts = 0;
      final store = SessionTokenStore(sessions, (_) async {
        attempts++;
        return null;
      });
      await sessions.start(session());
      expect(await store.refreshAccessToken(), isNull);
      expect(attempts, 0);
    });

    test('a successful refresh renews the session so the next read sees the '
        'new token', () async {
      final store = SessionTokenStore(
        sessions,
        (current) async => session(
          refreshToken: current.refreshToken,
          accessToken: 'access-2',
        ),
      );
      await sessions.start(session(refreshToken: 'refresh'));
      expect(await store.refreshAccessToken(), 'access-2');
      expect(await store.readAccessToken(), 'access-2');
    });

    test('a refused refresh leaves the current session untouched', () async {
      final store = SessionTokenStore(sessions, (_) async => null);
      await sessions.start(session(refreshToken: 'refresh'));
      expect(await store.refreshAccessToken(), isNull);
      expect(await store.readAccessToken(), 'access-1');
    });
  });
}
