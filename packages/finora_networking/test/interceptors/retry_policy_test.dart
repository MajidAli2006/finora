import 'dart:math';

import 'package:dio/dio.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DioException error(String method, DioExceptionType type, {int? status}) {
    final options = RequestOptions(path: '/x', method: method);
    return DioException(
      requestOptions: options,
      type: type,
      response: status == null
          ? null
          : Response(requestOptions: options, statusCode: status),
    );
  }

  const policy = RetryPolicy();

  test('retries idempotent methods on transient transport failures', () {
    expect(
      policy.shouldRetry(
        error('GET', DioExceptionType.connectionTimeout),
        attempt: 1,
      ),
      isTrue,
    );
    expect(
      policy.shouldRetry(
        error('HEAD', DioExceptionType.connectionError),
        attempt: 2,
      ),
      isTrue,
    );
  });

  test('never retries non-idempotent methods', () {
    expect(
      policy.shouldRetry(
        error('POST', DioExceptionType.connectionTimeout),
        attempt: 1,
      ),
      isFalse,
    );
    expect(
      policy.shouldRetry(
        error('DELETE', DioExceptionType.badResponse, status: 503),
        attempt: 1,
      ),
      isFalse,
    );
  });

  test('retries only the configured status codes', () {
    expect(
      policy.shouldRetry(
        error('GET', DioExceptionType.badResponse, status: 503),
        attempt: 1,
      ),
      isTrue,
    );
    expect(
      policy.shouldRetry(
        error('GET', DioExceptionType.badResponse, status: 429),
        attempt: 1,
      ),
      isTrue,
    );
    expect(
      policy.shouldRetry(
        error('GET', DioExceptionType.badResponse, status: 500),
        attempt: 1,
      ),
      isFalse,
    );
    expect(
      policy.shouldRetry(
        error('GET', DioExceptionType.badResponse, status: 404),
        attempt: 1,
      ),
      isFalse,
    );
  });

  test('stops once maxAttempts is reached', () {
    expect(
      policy.shouldRetry(
        error('GET', DioExceptionType.connectionTimeout),
        attempt: 3,
      ),
      isFalse,
    );
  });

  test('never retries cancellation or certificate errors', () {
    expect(
      policy.shouldRetry(error('GET', DioExceptionType.cancel), attempt: 1),
      isFalse,
    );
    expect(
      policy.shouldRetry(
        error('GET', DioExceptionType.badCertificate),
        attempt: 1,
      ),
      isFalse,
    );
  });

  test(
    'delay grows exponentially, is capped, and jitters within [0.5, 1.0]',
    () {
      const p = RetryPolicy(
        baseDelay: Duration(milliseconds: 100),
        maxDelay: Duration(milliseconds: 350),
      );
      final noJitter = _FixedRandom(1);
      expect(
        p.delayFor(1, random: noJitter),
        const Duration(milliseconds: 100),
      );
      expect(
        p.delayFor(2, random: noJitter),
        const Duration(milliseconds: 200),
      );
      expect(
        p.delayFor(3, random: noJitter),
        const Duration(milliseconds: 350),
      );
      final halfJitter = _FixedRandom(0);
      expect(
        p.delayFor(2, random: halfJitter),
        const Duration(milliseconds: 100),
      );
    },
  );
}

final class _FixedRandom implements Random {
  _FixedRandom(this._value);
  final double _value;

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  double nextDouble() => _value;

  @override
  int nextInt(int max) => throw UnimplementedError();
}
