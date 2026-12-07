import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  group('Failure', () {
    test('every failure carries a human-readable default message', () {
      const failures = <Failure>[
        OfflineFailure(),
        NetworkFailure(),
        ServerFailure(statusCode: 500),
        UnauthorizedFailure(),
        NotFoundFailure(),
        ValidationFailure(),
        CacheFailure(),
        CancelledFailure(),
        UnexpectedFailure(),
      ];
      for (final failure in failures) {
        expect(failure.message, isNotEmpty, reason: '$failure');
        expect(failure.toString(), contains(failure.message));
      }
    });

    test('equality ignores the cause, which exists only for logging', () {
      final withCause = NetworkFailure(cause: Exception('socket closed'));
      const withoutCause = NetworkFailure();
      expect(withCause, withoutCause);
      expect(withCause.cause, isNotNull);
    });

    test('validation failures differ when their field errors differ', () {
      const email = ValidationFailure(errors: {'email': 'invalid'});
      const password = ValidationFailure(errors: {'password': 'short'});
      expect(email, isNot(password));
      expect(email, const ValidationFailure(errors: {'email': 'invalid'}));
    });

    test('a failure never equals one of another kind with the same text', () {
      const a = NotFoundFailure(message: 'gone');
      const b = CacheFailure(message: 'gone');
      expect(a, isNot(b));
    });
  });
}
