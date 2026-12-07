import 'package:finora_authentication/src/data/models/auth_dtos.dart';
import 'package:finora_authentication/src/data/sources/auth_data_source.dart';
import 'package:finora_authentication/src/domain/entities/auth_user.dart';
import 'package:finora_authentication/src/domain/entities/credentials.dart';
import 'package:finora_authentication/src/domain/repositories/auth_repository.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_security/finora_security.dart';

/// Exchanges credentials for a session and hands it to the session manager,
/// which is the single owner of "who is signed in".
final class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._source,
    required this._sessions,
    required this._clock,
    required this._logger,
  });

  static const _tag = 'auth';

  final AuthDataSource _source;
  final SessionManager _sessions;
  final Clock _clock;
  final Logger _logger;

  @override
  Future<Result<AuthUser>> signIn(Credentials credentials) => _authenticate(
    () => _source.signIn(
      email: credentials.email.trim(),
      password: credentials.password,
    ),
  );

  @override
  Future<Result<AuthUser>> register(RegistrationDetails details) =>
      _authenticate(
        () => _source.register(
          displayName: details.displayName.trim(),
          email: details.email.trim(),
          password: details.password,
        ),
      );

  @override
  Future<Result<void>> signOut() async {
    // The local session always ends, even if the server cannot be told:
    // leaving the user signed in on a device they asked to sign out of is
    // the worse failure.
    try {
      await _source.signOut();
    } on Object catch (error, stackTrace) {
      _logger.log(
        LogLevel.warning,
        'Remote sign-out failed; ending local session anyway',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
    }
    await _sessions.end();
    return const Result.success(null);
  }

  @override
  Future<Result<AuthUser?>> restore() async {
    await _sessions.restore();
    final session = _sessions.currentSession;
    if (session == null) return const Result.success(null);
    try {
      final user = await _source.currentUser(session.userId);
      return Result.success(user.toEntity());
    } on Object catch (error, stackTrace) {
      final failure = _toFailure(error, stackTrace);
      if (failure is UnauthorizedFailure) {
        await _sessions.end(reason: SessionEndReason.expired);
        return const Result.success(null);
      }
      return Result.failure(failure);
    }
  }

  Future<Result<AuthUser>> _authenticate(
    Future<AuthSessionDto> Function() exchange,
  ) async {
    try {
      final response = await exchange();
      final now = _clock.now();
      await _sessions.start(
        Session(
          userId: response.user.id,
          accessToken: response.accessToken,
          refreshToken: response.refreshToken,
          issuedAt: now,
          expiresAt: now.add(Duration(seconds: response.expiresInSeconds)),
        ),
      );
      return Result.success(response.user.toEntity());
    } on Object catch (error, stackTrace) {
      return Result.failure(_toFailure(error, stackTrace));
    }
  }

  Failure _toFailure(Object error, StackTrace stackTrace) {
    final failure = switch (error) {
      NetworkException() => error.toFailure(),
      SimulatedFailureException() => error.failure,
      _ => UnexpectedFailure(message: 'Authentication failed', cause: error),
    };
    // Credentials never reach the log; only the failure category does.
    if (failure is! CancelledFailure && failure is! UnauthorizedFailure) {
      _logger.log(
        LogLevel.warning,
        failure.message,
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
    }
    return failure;
  }
}
