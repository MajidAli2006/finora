import 'package:finora_core/src/result/failure.dart';
import 'package:meta/meta.dart';

/// Outcome of an operation that can fail with a [Failure].
///
/// A small sealed type instead of a third-party `Either`: Dart 3 pattern
/// matching gives exhaustiveness for free and the vocabulary (success /
/// failure) reads naturally in business code.
///
/// ```dart
/// switch (await repository.load()) {
///   case Success(:final value): emit(Loaded(value));
///   case FailureResult(:final failure): emit(Errored(failure));
/// }
/// ```
@immutable
sealed class Result<T> {
  const Result();

  const factory Result.success(T value) = Success<T>;

  const factory Result.failure(Failure failure) = FailureResult<T>;

  /// Runs [body] and converts a thrown [Failure]-mapped exception into a
  /// failure result using [onError]. Anything [onError] cannot map should be
  /// rethrown by the caller's mapper, never swallowed here.
  static Future<Result<T>> guard<T>(
    Future<T> Function() body, {
    required Failure Function(Object error, StackTrace stackTrace) onError,
  }) async {
    try {
      return Success(await body());
    } on Object catch (error, stackTrace) {
      return FailureResult(onError(error, stackTrace));
    }
  }

  bool get isSuccess => this is Success<T>;

  bool get isFailure => this is FailureResult<T>;

  /// The value when successful, otherwise `null`.
  T? get valueOrNull => switch (this) {
    Success(:final value) => value,
    FailureResult() => null,
  };

  /// The failure when unsuccessful, otherwise `null`.
  Failure? get failureOrNull => switch (this) {
    Success() => null,
    FailureResult(:final failure) => failure,
  };

  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T value) onSuccess,
  ) {
    return switch (this) {
      Success(:final value) => onSuccess(value),
      FailureResult(:final failure) => onFailure(failure),
    };
  }

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Success(:final value) => Success(transform(value)),
    FailureResult(:final failure) => FailureResult(failure),
  };

  Result<R> flatMap<R>(Result<R> Function(T value) transform) => switch (this) {
    Success(:final value) => transform(value),
    FailureResult(:final failure) => FailureResult(failure),
  };

  Future<Result<R>> flatMapAsync<R>(
    Future<Result<R>> Function(T value) transform,
  ) async => switch (this) {
    Success(:final value) => await transform(value),
    FailureResult(:final failure) => FailureResult(failure),
  };

  T getOrElse(T Function(Failure failure) orElse) => switch (this) {
    Success(:final value) => value,
    FailureResult(:final failure) => orElse(failure),
  };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T> &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => 'Success($value)';
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FailureResult<T> &&
          runtimeType == other.runtimeType &&
          failure == other.failure;

  @override
  int get hashCode => Object.hash(runtimeType, failure);

  @override
  String toString() => 'FailureResult($failure)';
}
