import 'package:finora_core/finora_core.dart';
import 'package:finora_security/finora_security.dart';
import 'package:flutter_test/flutter_test.dart';

final class _MutableClock implements Clock {
  _MutableClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;

  void advance(Duration by) => current = current.add(by);
}

void main() {
  final start = DateTime.utc(2026, 1, 1, 12);
  late _MutableClock clock;
  late SecureSessionStore store;
  late SessionManager manager;

  Session sessionExpiring(Duration after) => Session(
    userId: 'u1',
    accessToken: 'tok',
    issuedAt: clock.current,
    expiresAt: clock.current.add(after),
  );

  setUp(() {
    clock = _MutableClock(start);
    store = SecureSessionStore(InMemorySecureStore());
    manager = SessionManager(
      store: store,
      clock: clock,
      policy: const SessionPolicy(
        inactivityTimeout: Duration(minutes: 10),
        renewBefore: Duration(minutes: 3),
      ),
    );
  });

  tearDown(() => manager.dispose());

  test(
    'starts with no session and restores nothing when the store is empty',
    () async {
      expect(manager.state, isA<NoSession>());
      await manager.restore();
      expect(manager.state, isA<NoSession>());
    },
  );

  test('start persists and emits an active session', () async {
    final emitted = <SessionState>[];
    final sub = manager.changes.listen(emitted.add);
    await manager.start(sessionExpiring(const Duration(hours: 1)));
    await Future<void>.delayed(Duration.zero);
    expect(manager.currentSession?.userId, 'u1');
    expect(emitted.single, isA<ActiveSession>());
    expect(await store.read(), isNotNull);
    await sub.cancel();
  });

  test('restore loads a valid session and discards an expired one', () async {
    await store.write(sessionExpiring(const Duration(hours: 1)));
    await manager.restore();
    expect(manager.state, isA<ActiveSession>());

    final second = SessionManager(store: store, clock: clock);
    clock.advance(const Duration(hours: 2));
    await second.restore();
    expect(
      second.state,
      isA<NoSession>().having(
        (s) => s.endReason,
        'reason',
        SessionEndReason.expired,
      ),
    );
    expect(await store.read(), isNull);
    await second.dispose();
  });

  test('restore is a no-op while a session is already active', () async {
    await manager.start(sessionExpiring(const Duration(hours: 1)));
    final emitted = <SessionState>[];
    final subscription = manager.changes.listen(emitted.add);
    // A newer session in storage must not replace the live one, and nothing
    // is re-emitted for listeners to react to.
    await store.write(sessionExpiring(const Duration(hours: 5)));
    await manager.restore();
    await Future<void>.delayed(Duration.zero);
    expect(emitted, isEmpty);
    expect(
      manager.currentSession?.expiresAt,
      start.add(const Duration(hours: 1)),
    );
    await subscription.cancel();
  });

  test('end clears storage and reports the reason', () async {
    await manager.start(sessionExpiring(const Duration(hours: 1)));
    await manager.end();
    expect(
      manager.state,
      isA<NoSession>().having(
        (s) => s.endReason,
        'reason',
        SessionEndReason.signedOut,
      ),
    );
    expect(await store.read(), isNull);
  });

  test(
    'inactivity beyond the policy ends the session on the next activity',
    () async {
      await manager.start(sessionExpiring(const Duration(hours: 1)));
      clock.advance(const Duration(minutes: 5));
      expect(await manager.recordActivity(), isTrue);
      clock.advance(const Duration(minutes: 10));
      expect(await manager.recordActivity(), isFalse);
      expect(
        manager.state,
        isA<NoSession>().having(
          (s) => s.endReason,
          'reason',
          SessionEndReason.inactivity,
        ),
      );
    },
  );

  test('recordActivity is false without a session', () async {
    expect(await manager.recordActivity(), isFalse);
  });

  test('renew replaces tokens only while a session is active', () async {
    await manager.renew(sessionExpiring(const Duration(hours: 1)));
    expect(manager.state, isA<NoSession>());
    await manager.start(sessionExpiring(const Duration(hours: 1)));
    await manager.renew(
      sessionExpiring(const Duration(hours: 2)).copyWith(accessToken: 'new'),
    );
    expect(manager.currentSession?.accessToken, 'new');
    expect((await store.read())?.accessToken, 'new');
  });

  test('shouldRenewSoon reflects the renewal window', () async {
    await manager.start(sessionExpiring(const Duration(minutes: 5)));
    expect(manager.shouldRenewSoon, isFalse);
    clock.advance(const Duration(minutes: 2, seconds: 30));
    expect(manager.shouldRenewSoon, isTrue);
  });
}
