import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  const failure = NetworkFailure(message: 'boom');

  group('Result', () {
    test('success exposes its value and no failure', () {
      const result = Result<int>.success(3);
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, 3);
      expect(result.failureOrNull, isNull);
    });

    test('failure exposes its failure and no value', () {
      const result = Result<int>.failure(failure);
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, failure);
    });

    test('fold dispatches to the matching branch', () {
      expect(const Success<int>(2).fold((f) => 'f', (v) => 'v$v'), 'v2');
      expect(
        const FailureResult<int>(failure).fold((f) => 'f', (v) => 'v'),
        'f',
      );
    });

    test('map transforms only successes', () {
      expect(const Success<int>(2).map((v) => v * 2), const Success<int>(4));
      expect(
        const FailureResult<int>(failure).map((v) => v * 2),
        const FailureResult<int>(failure),
      );
    });

    test('flatMap chains and short-circuits on failure', () {
      Result<int> half(int v) =>
          v.isEven ? Success(v ~/ 2) : const FailureResult(ValidationFailure());
      expect(const Success<int>(4).flatMap(half), const Success<int>(2));
      expect(const Success<int>(3).flatMap(half), isA<FailureResult<int>>());
      expect(
        const FailureResult<int>(failure).flatMap(half),
        const FailureResult<int>(failure),
      );
    });

    test('flatMapAsync awaits the transform', () async {
      final result = await const Success<int>(1).flatMapAsync(
        (v) async => Success(v + 1),
      );
      expect(result, const Success<int>(2));
    });

    test('getOrElse returns value or fallback', () {
      expect(const Success<int>(1).getOrElse((_) => 0), 1);
      expect(const FailureResult<int>(failure).getOrElse((_) => 0), 0);
    });

    test('guard wraps thrown errors through the mapper', () async {
      final ok = await Result.guard(() async => 1, onError: (_, _) => failure);
      final bad = await Result.guard<int>(
        () async => throw StateError('x'),
        onError: (error, _) => UnexpectedFailure(cause: error),
      );
      expect(ok, const Success<int>(1));
      expect(bad.failureOrNull, isA<UnexpectedFailure>());
      expect(
        (bad.failureOrNull! as UnexpectedFailure).cause,
        isA<StateError>(),
      );
    });

    test('equality is structural for both variants', () {
      expect(const Success<int>(1), const Success<int>(1));
      expect(const Success<int>(1), isNot(const Success<int>(2)));
      expect(
        const FailureResult<int>(failure),
        const FailureResult<int>(NetworkFailure(message: 'boom')),
      );
    });
  });

  group('Failure', () {
    test('equality ignores cause but respects type and message', () {
      expect(
        const NetworkFailure(message: 'a', cause: 1),
        const NetworkFailure(message: 'a', cause: 2),
      );
      expect(
        const NetworkFailure(message: 'a'),
        isNot(const OfflineFailure(message: 'a')),
      );
    });

    test('server failure includes status code in equality', () {
      expect(
        const ServerFailure(statusCode: 500),
        isNot(const ServerFailure(statusCode: 503)),
      );
    });

    test('validation failure carries field codes', () {
      const f = ValidationFailure(errors: {'email': 'invalidEmail'});
      expect(f.errors['email'], 'invalidEmail');
    });
  });
}
