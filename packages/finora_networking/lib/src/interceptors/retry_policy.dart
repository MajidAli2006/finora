import 'dart:math';

import 'package:dio/dio.dart';

/// Which failures are retried, how often, and how long to wait.
///
/// Only idempotent methods are ever retried: replaying a POST that timed out
/// after the server processed it would double-charge, so the default list
/// excludes it. Backoff is exponential with full jitter to avoid thundering
/// herds when a backend recovers.
final class RetryPolicy {
  const RetryPolicy({
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 400),
    this.maxDelay = const Duration(seconds: 8),
    this.retryableMethods = const {'GET', 'HEAD', 'OPTIONS'},
    this.retryableStatusCodes = const {408, 425, 429, 502, 503, 504},
  }) : assert(maxAttempts >= 1, 'maxAttempts must be at least 1');

  static const none = RetryPolicy(maxAttempts: 1);

  /// Total attempts including the first request.
  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;
  final Set<String> retryableMethods;
  final Set<int> retryableStatusCodes;

  bool shouldRetry(DioException error, {required int attempt}) {
    if (attempt >= maxAttempts) return false;
    if (!retryableMethods.contains(error.requestOptions.method.toUpperCase())) {
      return false;
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => retryableStatusCodes.contains(
        error.response?.statusCode,
      ),
      DioExceptionType.cancel ||
      DioExceptionType.badCertificate ||
      DioExceptionType.unknown => false,
    };
  }

  /// Delay before retry number [attempt] (1-based): exponential growth capped
  /// at [maxDelay], then scaled by a random factor in `[0.5, 1.0]`.
  Duration delayFor(int attempt, {required Random random}) {
    final exponential = baseDelay * pow(2, attempt - 1).toInt();
    final capped = exponential > maxDelay ? maxDelay : exponential;
    final jitter = 0.5 + random.nextDouble() * 0.5;
    return Duration(microseconds: (capped.inMicroseconds * jitter).round());
  }
}
