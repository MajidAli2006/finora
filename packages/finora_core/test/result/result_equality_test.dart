import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  group('Result equality', () {
    test('successes compare by value and keep their type argument', () {
      const a = Result<int>.success(1);
      const b = Result<int>.success(1);
      const c = Result<int>.success(2);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(const Result<num>.success(1), isNot(a));
      expect(a.toString(), 'Success(1)');
    });

    test('failures compare by the failure they wrap', () {
      const a = Result<int>.failure(OfflineFailure());
      const b = Result<int>.failure(OfflineFailure());
      const c = Result<int>.failure(NetworkFailure());
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a.toString(), contains('OfflineFailure'));
    });

    test('getOrElse unwraps a success and recovers from a failure', () {
      const ok = Result<int>.success(4);
      const bad = Result<int>.failure(ServerFailure(statusCode: 500));
      expect(ok.getOrElse((_) => -1), 4);
      expect(bad.getOrElse((failure) => failure is ServerFailure ? 0 : -1), 0);
    });

    test(
      'flatMapAsync short-circuits on failure without running the step',
      () async {
        var ran = false;
        const bad = Result<int>.failure(CancelledFailure());
        final result = await bad.flatMapAsync((value) async {
          ran = true;
          return Result<String>.success('$value');
        });
        expect(ran, isFalse);
        expect(result, const Result<String>.failure(CancelledFailure()));

        final ok = await const Result<int>.success(2).flatMapAsync(
          (value) async => Result<String>.success('${value * 2}'),
        );
        expect(ok, const Result<String>.success('4'));
      },
    );
  });
}
