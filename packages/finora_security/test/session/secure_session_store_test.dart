import 'package:finora_security/finora_security.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemorySecureStore secure;
  late SecureSessionStore store;

  final session = Session(
    userId: 'u1',
    accessToken: 'a',
    issuedAt: DateTime.utc(2026),
    expiresAt: DateTime.utc(2026, 1, 2),
  );

  setUp(() {
    secure = InMemorySecureStore();
    store = SecureSessionStore(secure);
  });

  test('writes and reads a session through the secure store', () async {
    await store.write(session);
    expect(await store.read(), session);
    expect(await secure.read('finora.session'), contains('"userId":"u1"'));
  });

  test('read returns null when nothing is stored', () async {
    expect(await store.read(), isNull);
  });

  test('a corrupt document is discarded and removed', () async {
    await secure.write('finora.session', '{not json');
    expect(await store.read(), isNull);
    expect(await secure.read('finora.session'), isNull);
  });

  test('clear removes the session', () async {
    await store.write(session);
    await store.clear();
    expect(await store.read(), isNull);
  });
}
