import 'package:equatable/equatable.dart';

/// Domain-facing description of anything that can go wrong.
///
/// Data sources throw typed exceptions; repositories catch them and return a
/// [Failure] inside a `Result`, so nothing above the data layer needs to know
/// about sockets, HTTP status codes or storage engines. The hierarchy is sealed
/// so presentation code can switch exhaustively when choosing a message.
sealed class Failure extends Equatable {
  const Failure({required this.message, this.cause});

  /// Developer-facing description. Never shown to users directly; the
  /// presentation layer maps the failure *type* to a localised string.
  final String message;

  /// Original error, kept for logging only.
  final Object? cause;

  @override
  List<Object?> get props => [message];

  @override
  bool? get stringify => true;
}

/// The device has no network connection.
final class OfflineFailure extends Failure {
  const OfflineFailure({super.message = 'No network connection', super.cause});
}

/// The request reached the network but did not complete (timeouts, DNS,
/// connection reset).
final class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Network request failed', super.cause});
}

/// The server answered with an error status.
final class ServerFailure extends Failure {
  const ServerFailure({
    required this.statusCode,
    super.message = 'Server error',
    super.cause,
  });

  final int statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Credentials were rejected or the session is no longer valid.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message = 'Not authorised', super.cause});
}

/// The requested entity does not exist.
final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Not found', super.cause});
}

/// Input rejected by business rules. [errors] maps a field name to a code
/// the presentation layer can localise.
final class ValidationFailure extends Failure {
  const ValidationFailure({
    this.errors = const {},
    super.message = 'Validation failed',
  });

  final Map<String, String> errors;

  @override
  List<Object?> get props => [message, errors];
}

/// A local cache read or write failed, or nothing was cached.
final class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Cache unavailable', super.cause});
}

/// The caller cancelled the operation; usually not an error to surface.
final class CancelledFailure extends Failure {
  const CancelledFailure({super.message = 'Cancelled', super.cause});
}

/// Anything not covered above. Always logged with its [cause].
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.message = 'Unexpected error', super.cause});
}
