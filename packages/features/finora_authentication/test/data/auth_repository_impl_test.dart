import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_authentication/src/data/models/auth_dtos.dart';
import 'package:finora_authentication/src/data/repositories/auth_repository_impl.dart';
import 'package:finora_authentication/src/data/sources/auth_data_source.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockSource extends Mock implements AuthDataSource {}

void main() {
  late _MockSource source;
  late InMemorySecureStore secureStore;
  late SessionManager sessions;
  late FakeLogger logger;
  late AuthRepositoryImpl repository;

  const response = AuthSessionDto(
    user: AuthUserDto(
      id: 'usr-demo',
      email: 'demo@finora.app',
      displayName: 'Alex Morgan',
    ),
    accessToken: 'access',
    refreshToken: 'refresh',
    expiresInSeconds: 3600,
  );

  setUp(() {
    source = _MockSource();
    secureStore = InMemorySecureStore();
    sessions = SessionManager(
      store: SecureSessionStore(secureStore),
      clock: clock,
    );
    logger = FakeLogger();
    repository = AuthRepositoryImpl(
      source: source,
      sessions: sessions,
      clock: clock,
      logger: logger,
    );
  });

  tearDown(() => sessions.dispose());

  test('signIn starts a session that expires per the response', () async {
    when(
      () => source.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => response);

    final result = await repository.signIn(demoCredentials);

    expect(result, const Result.success(demoUser));
    final session = sessions.currentSession!;
    expect(session.userId, 'usr-demo');
    expect(session.accessToken, 'access');
    expect(session.expiresAt, clock.now().add(const Duration(hours: 1)));
    expect(await secureStore.read('finora.session'), isNotNull);
  });

  test('401 becomes an unauthorised failure and is not logged', () async {
    when(
      () => source.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      const HttpStatusException(statusCode: 401, path: '/auth/sign-in'),
    );
    final result = await repository.signIn(demoCredentials);
    expect(result.failureOrNull, isA<UnauthorizedFailure>());
    expect(sessions.currentSession, isNull);
    expect(logger.entries, isEmpty);
  });

  test(
    'signOut ends the local session even when the server call fails',
    () async {
      when(
        () => source.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => response);
      when(() => source.signOut()).thenThrow(const OfflineException());
      await repository.signIn(demoCredentials);

      expect((await repository.signOut()).isSuccess, isTrue);
      expect(sessions.currentSession, isNull);
      expect(sessions.state, isA<NoSession>());
      expect(logger.messagesAt(LogLevel.warning), hasLength(1));
    },
  );

  group('restore', () {
    test('is null with no stored session', () async {
      expect(await repository.restore(), const Result<AuthUser?>.success(null));
      verifyNever(() => source.currentUser(any()));
    });

    test('loads the user for a stored session', () async {
      await sessions.start(
        Session(
          userId: 'usr-demo',
          accessToken: 'a',
          issuedAt: clock.now(),
          expiresAt: clock.now().add(const Duration(hours: 1)),
        ),
      );
      when(() => source.currentUser('usr-demo')).thenAnswer(
        (_) async => response.user,
      );
      expect(
        await repository.restore(),
        const Result<AuthUser?>.success(demoUser),
      );
    });

    test('ends a session the server no longer accepts', () async {
      await sessions.start(
        Session(
          userId: 'usr-demo',
          accessToken: 'a',
          issuedAt: clock.now(),
          expiresAt: clock.now().add(const Duration(hours: 1)),
        ),
      );
      when(() => source.currentUser('usr-demo')).thenThrow(
        const HttpStatusException(statusCode: 401, path: '/auth/me'),
      );
      expect(await repository.restore(), const Result<AuthUser?>.success(null));
      expect(sessions.currentSession, isNull);
    });
  });
}
