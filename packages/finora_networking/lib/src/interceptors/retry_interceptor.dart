import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:finora_networking/src/interceptors/retry_policy.dart';

/// Retries transient failures according to a [RetryPolicy]. Must sit before
/// the logging interceptor so each attempt is logged, and after the auth
/// interceptor so a refreshed token is used on retry.
final class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this._dio,
    this.policy = const RetryPolicy(),
    Random? random,
    Future<void> Function(Duration delay)? wait,
  }) : _random = random ?? Random(),
       _wait = wait ?? _defaultWait;

  static const attemptKey = 'retryAttempt';

  final Dio _dio;
  final RetryPolicy policy;
  final Random _random;
  final Future<void> Function(Duration delay) _wait;

  static Future<void> _defaultWait(Duration delay) =>
      Future<void>.delayed(delay);

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[attemptKey] as int?) ?? 1;
    if (!policy.shouldRetry(err, attempt: attempt)) return handler.next(err);
    if (options.cancelToken?.isCancelled ?? false) return handler.next(err);

    await _wait(policy.delayFor(attempt, random: _random));
    if (options.cancelToken?.isCancelled ?? false) return handler.next(err);

    options.extra[attemptKey] = attempt + 1;
    try {
      final response = await _dio.fetch<Object?>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
