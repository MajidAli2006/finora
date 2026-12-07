import 'dart:async';

import 'package:finora_app/src/session/session_controller.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements AuthRepository {}

void main() {
  late _MockAuth auth;
  late SessionManager sessions;
  late SessionController controller;
  final clock = FixedClock(DateTime(2026, 6, 15, 12));
  const user = AuthUser(id: 'u', email: 'a@b.co', displayName: 'Alex');

  Session session() => Session(
    userId: 'u',
    accessToken: 't',
    issuedAt: clock.now(),
    expiresAt: clock.now().add(const Duration(hours: 1)),
  );

  setUp(() {
    auth = _MockAuth();
    sessions = SessionManager(
      store: SecureSessionStore(InMemorySecureStore()),
      clock: clock,
    );
    controller = SessionController(
      sessions: sessions,
      auth: auth,
      logger: FakeLogger(),
    );
  });

  tearDown(() async {
    controller.dispose();
    await sessions.dispose();
  });

  test('is not restored until the stored session has been checked', () async {
    when(() => auth.restore()).thenAnswer(
      (_) async => const Result<AuthUser?>.success(null),
    );
    expect(controller.isRestored, isFalse);
    var notified = 0;
    controller.addListener(() => notified++);
    await controller.restore();
    expect(controller.isRestored, isTrue);
    expect(controller.isSignedIn, isFalse);
    expect(notified, 1);
  });

  test('learns the user when a session starts and forgets on end', () async {
    when(() => auth.restore()).thenAnswer(
      (_) async => const Result<AuthUser?>.success(user),
    );
    await sessions.start(session());
    await Future<void>.delayed(Duration.zero);
    expect(controller.user, user);
    expect(controller.isSignedIn, isTrue);

    await sessions.end(reason: SessionEndReason.expired);
    await Future<void>.delayed(Duration.zero);
    expect(controller.user, isNull);
    expect(controller.takeEndReason(), SessionEndReason.expired);
    expect(controller.takeEndReason(), isNull);
  });

  test('a session that becomes active mid-restore joins the restore in '
      'progress', () async {
    // Restoring emits the active session, which would otherwise start a
    // second restore before the first has learnt the user.
    final pending = Completer<Result<AuthUser?>>();
    when(() => auth.restore()).thenAnswer((_) => pending.future);
    final restoring = controller.restore();
    await sessions.start(session());
    await Future<void>.delayed(Duration.zero);
    pending.complete(const Result.success(user));
    await restoring;
    verify(() => auth.restore()).called(1);
    expect(controller.user, user);
  });

  test('an ordinary sign-out leaves no message to show', () async {
    when(() => auth.restore()).thenAnswer(
      (_) async => const Result<AuthUser?>.success(user),
    );
    await sessions.start(session());
    await sessions.end();
    await Future<void>.delayed(Duration.zero);
    expect(controller.takeEndReason(), isNull);
  });

  test('drops a user fetched for a session that has already ended', () async {
    // The fetch is still running when the session ends; its result belongs
    // to nobody current, so it must not become the next person's user.
    final pending = Completer<Result<AuthUser?>>();
    when(() => auth.restore()).thenAnswer((_) => pending.future);

    await sessions.start(session());
    await Future<void>.delayed(Duration.zero);
    await sessions.end(reason: SessionEndReason.expired);
    await Future<void>.delayed(Duration.zero);

    pending.complete(const Result.success(user));
    await Future<void>.delayed(Duration.zero);

    expect(controller.user, isNull);
    expect(controller.isSignedIn, isFalse);
  });

  test('restore ignores a returned user when no session is current', () async {
    when(() => auth.restore()).thenAnswer(
      (_) async => const Result<AuthUser?>.success(user),
    );
    await controller.restore();
    expect(controller.isRestored, isTrue);
    expect(controller.user, isNull);
  });

  test(
    'runs onSessionEnded on end and makes the next sign-in wait for it',
    () async {
      when(() => auth.restore()).thenAnswer(
        (_) async => const Result<AuthUser?>.success(user),
      );
      final cleanup = Completer<void>();
      var cleanups = 0;
      final ended = SessionController(
        sessions: sessions,
        auth: auth,
        logger: FakeLogger(),
        onSessionEnded: () {
          cleanups++;
          return cleanup.future;
        },
      );
      addTearDown(ended.dispose);

      await sessions.start(session());
      await Future<void>.delayed(Duration.zero);
      await sessions.end(reason: SessionEndReason.expired);
      await Future<void>.delayed(Duration.zero);
      expect(cleanups, 1, reason: 'cleanup starts when the session ends');

      // A new session arrives before the cleanup has finished; the user
      // must not be established until it has.
      await sessions.start(session());
      await Future<void>.delayed(Duration.zero);
      expect(ended.user, isNull, reason: 'waits for the pending cleanup');

      cleanup.complete();
      await Future<void>.delayed(Duration.zero);
      expect(ended.user, user, reason: 'the user is set once cleanup is done');
    },
  );
}
