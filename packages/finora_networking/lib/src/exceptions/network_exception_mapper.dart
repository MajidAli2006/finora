import 'dart:io';

import 'package:dio/dio.dart';
import 'package:finora_networking/src/exceptions/network_exception.dart';

/// Single place where Dio's error taxonomy becomes ours.
abstract final class NetworkExceptionMapper {
  static NetworkException fromDio(DioException error) {
    final path = error.requestOptions.path;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => ConnectionException(
        'Timed out calling $path',
        cause: error,
      ),
      DioExceptionType.connectionError =>
        _isOffline(error.error)
            ? OfflineException(cause: error)
            : ConnectionException('Could not connect to $path', cause: error),
      DioExceptionType.badCertificate => CertificateException(cause: error),
      DioExceptionType.badResponse => HttpStatusException(
        statusCode: error.response?.statusCode ?? 0,
        path: path,
        body: error.response?.data,
        cause: error,
      ),
      DioExceptionType.cancel => RequestCancelledException(cause: error),
      DioExceptionType.unknown => _fromUnknown(error, path),
    };
  }

  static NetworkException _fromUnknown(DioException error, String path) {
    final cause = error.error;
    if (cause is NetworkException) return cause;
    if (_isOffline(cause)) return OfflineException(cause: error);
    if (cause is FormatException) {
      return ResponseParsingException(
        'Malformed response from $path',
        cause: error,
      );
    }
    return UnknownNetworkException(
      error.message ?? 'Request to $path failed',
      cause: error,
    );
  }

  /// A failed DNS lookup or unreachable host without a route is the closest
  /// signal Dio gives for "no network" without consulting connectivity.
  static bool _isOffline(Object? cause) =>
      cause is SocketException &&
      (cause.osError?.errorCode == 8 ||
          cause.osError?.errorCode == 51 ||
          cause.osError?.errorCode == 7 ||
          cause.osError?.errorCode == 101);
}
