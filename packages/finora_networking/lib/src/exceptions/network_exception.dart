import 'package:finora_core/finora_core.dart';

/// Typed errors thrown by `ApiClient` implementations. Data sources let them
/// propagate; repositories convert them with [NetworkExceptionToFailure].
sealed class NetworkException implements Exception {
  const NetworkException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'NetworkException: $message';
}

/// No connectivity was available when the request was attempted.
final class OfflineException extends NetworkException {
  const OfflineException({super.cause}) : super('Device is offline');
}

/// Connection could not be established or timed out.
final class ConnectionException extends NetworkException {
  const ConnectionException(super.message, {super.cause});
}

/// The server replied with a non-2xx status.
final class HttpStatusException extends NetworkException {
  const HttpStatusException({
    required this.statusCode,
    required this.path,
    this.body,
    super.cause,
  }) : super('HTTP $statusCode for $path');

  final int statusCode;
  final String path;
  final Object? body;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode >= 500;
}

/// Response body could not be decoded into the expected shape.
final class ResponseParsingException extends NetworkException {
  const ResponseParsingException(super.message, {super.cause});
}

/// The caller cancelled the request via its `CancellationToken`.
final class RequestCancelledException extends NetworkException {
  const RequestCancelledException({super.cause}) : super('Request cancelled');
}

/// TLS validation failed; never retried, always surfaced.
final class CertificateException extends NetworkException {
  const CertificateException({super.cause})
    : super('Certificate validation failed');
}

final class UnknownNetworkException extends NetworkException {
  const UnknownNetworkException(super.message, {super.cause});
}

extension NetworkExceptionToFailure on NetworkException {
  /// Maps transport-level errors to the domain [Failure] vocabulary.
  Failure toFailure() => switch (this) {
    OfflineException() => OfflineFailure(cause: this),
    ConnectionException(:final message) => NetworkFailure(
      message: message,
      cause: this,
    ),
    HttpStatusException(:final statusCode, :final message) =>
      switch (statusCode) {
        401 => UnauthorizedFailure(cause: this),
        404 => NotFoundFailure(cause: this),
        _ => ServerFailure(
          statusCode: statusCode,
          message: message,
          cause: this,
        ),
      },
    ResponseParsingException(:final message) => UnexpectedFailure(
      message: message,
      cause: this,
    ),
    RequestCancelledException() => CancelledFailure(cause: this),
    CertificateException() => NetworkFailure(
      message: 'Certificate validation failed',
      cause: this,
    ),
    UnknownNetworkException(:final message) => UnexpectedFailure(
      message: message,
      cause: this,
    ),
  };
}
