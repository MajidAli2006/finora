import 'package:finora_security/finora_security.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final session = Session(
    userId: 'u1',
    accessToken: 'access',
    refreshToken: 'refresh',
    issuedAt: DateTime.utc(2026, 1, 1, 10),
    expiresAt: DateTime.utc(2026, 1, 1, 11),
  );

  test('round-trips through JSON', () {
    final restored = Session.fromJson(session.toJson());
    expect(restored, session);
    expect(restored.accessToken, 'access');
    expect(restored.refreshToken, 'refresh');
  });

  test('isExpiredAt is inclusive of the expiry instant', () {
    expect(session.isExpiredAt(DateTime.utc(2026, 1, 1, 10, 59)), isFalse);
    expect(session.isExpiredAt(DateTime.utc(2026, 1, 1, 11)), isTrue);
  });

  test('toString never contains token material', () {
    expect(session.toString(), isNot(contains('access')));
    expect(session.toString(), isNot(contains('refresh')));
  });

  test('copyWith replaces tokens but keeps the user', () {
    final renewed = session.copyWith(
      accessToken: 'new',
      expiresAt: DateTime.utc(2026, 1, 2),
    );
    expect(renewed.userId, 'u1');
    expect(renewed.accessToken, 'new');
    expect(renewed.refreshToken, 'refresh');
  });
}
