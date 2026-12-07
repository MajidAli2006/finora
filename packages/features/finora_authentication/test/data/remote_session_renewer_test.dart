import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_security/finora_security.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  final now = DateTime.utc(2026, 12, 7, 10);
  final current = Session(
    userId: 'u1',
    accessToken: 'old-access',
    refreshToken: 'old-refresh',
    issuedAt: now.subtract(const Duration(hours: 1)),
    expiresAt: now.subtract(const Duration(minutes: 1)),
  );
  late _MockApiClient client;
  late RemoteSessionRenewer renewer;

  setUp(() {
    client = _MockApiClient();
    renewer = RemoteSessionRenewer(client: client, clock: FixedClock(now));
  });

  void replyWith(Map<String, Object?> body) => when(
    () => client.post(RemoteSessionRenewer.path, body: any(named: 'body')),
  ).thenAnswer((_) async => body);

  test('renews the session from a well-formed reply', () async {
    replyWith({
      'accessToken': 'new-access',
      'refreshToken': 'new-refresh',
      'expiresIn': 900,
    });

    final renewed = await renewer.renew(current);

    expect(renewed?.userId, current.userId);
    expect(renewed?.accessToken, 'new-access');
    expect(renewed?.refreshToken, 'new-refresh');
    expect(renewed?.issuedAt, now);
    expect(renewed?.expiresAt, now.add(const Duration(seconds: 900)));
    verify(
      () => client.post(
        RemoteSessionRenewer.path,
        body: {'refreshToken': 'old-refresh'},
      ),
    ).called(1);
  });

  test('keeps the refresh token when the reply does not rotate it', () async {
    replyWith({'accessToken': 'new-access', 'expiresIn': 60});
    expect((await renewer.renew(current))?.refreshToken, 'old-refresh');
  });

  test('treats a malformed reply as no renewal', () async {
    for (final body in <Map<String, Object?>>[
      {},
      {'accessToken': '', 'expiresIn': 60},
      {'accessToken': 'a', 'expiresIn': 'soon'},
      {'accessToken': 'a', 'expiresIn': 0},
      {'accessToken': 42, 'expiresIn': 60},
    ]) {
      replyWith(body);
      expect(await renewer.renew(current), isNull, reason: '$body');
    }
  });

  test('does not call the API for a session without a refresh token', () async {
    final renewed = await renewer.renew(
      Session(
        userId: 'u1',
        accessToken: 'old-access',
        issuedAt: now,
        expiresAt: now,
      ),
    );
    expect(renewed, isNull);
    verifyNever(() => client.post(any(), body: any(named: 'body')));
  });
}
