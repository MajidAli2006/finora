import 'dart:math';

import 'package:dio/dio.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_adapter.dart';

void main() {
  late List<Duration> waits;

  Dio build(
    ScriptedAdapter adapter, {
    RetryPolicy policy = const RetryPolicy(),
  }) {
    final dio = dioWith(adapter);
    dio.interceptors.add(
      RetryInterceptor(
        dio: dio,
        policy: policy,
        random: Random(1),
        wait: (delay) async => waits.add(delay),
      ),
    );
    return dio;
  }

  setUp(() => waits = []);

  test(
    'a GET that fails with 503 then succeeds resolves with the second response',
    () async {
      final adapter = ScriptedAdapter([
        const ScriptedResponse(503),
        const ScriptedResponse(200, {'ok': true}),
      ]);
      final response = await build(adapter).get<Object?>('/accounts');
      expect(response.data, {'ok': true});
      expect(adapter.callCount, 2);
      expect(waits, hasLength(1));
      expect(adapter.requests.last.extra[RetryInterceptor.attemptKey], 2);
    },
  );

  test('gives up after maxAttempts and surfaces the last error', () async {
    final adapter = ScriptedAdapter([
      const ScriptedTransportError(DioExceptionType.connectionTimeout),
      const ScriptedTransportError(DioExceptionType.connectionTimeout),
      const ScriptedTransportError(DioExceptionType.connectionTimeout),
    ]);
    await expectLater(
      build(adapter).get<Object?>('/accounts'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionTimeout,
        ),
      ),
    );
    expect(adapter.callCount, 3);
    expect(waits, hasLength(2));
  });

  test('does not retry a POST', () async {
    final adapter = ScriptedAdapter([const ScriptedResponse(503)]);
    await expectLater(
      build(adapter).post<Object?>('/transfers'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.callCount, 1);
    expect(waits, isEmpty);
  });

  test('does not retry a 404', () async {
    final adapter = ScriptedAdapter([const ScriptedResponse(404)]);
    await expectLater(
      build(adapter).get<Object?>('/missing'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.callCount, 1);
  });

  test('does not retry once the request has been cancelled', () async {
    final token = CancelToken();
    final adapter = ScriptedAdapter([
      const ScriptedResponse(503),
      const ScriptedResponse(200, {}),
    ]);
    final dio = dioWith(adapter);
    dio.interceptors.add(
      RetryInterceptor(dio: dio, wait: (_) async => token.cancel()),
    );
    await expectLater(
      dio.get<Object?>('/x', cancelToken: token),
      throwsA(isA<DioException>()),
    );
    expect(adapter.callCount, 1);
  });
}
