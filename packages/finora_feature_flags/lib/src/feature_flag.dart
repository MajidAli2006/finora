import 'package:equatable/equatable.dart';

/// A flag definition: its remote key, type and built-in default. Only
/// `bool`, `int` and `String` are supported, which covers toggles,
/// thresholds and variant names without inviting JSON blobs into flags.
final class FeatureFlag<T extends Object> extends Equatable {
  const FeatureFlag({
    required this.key,
    required this.defaultValue,
    required this.description,
  }) : assert(
         T == bool || T == int || T == String,
         'Feature flags must be bool, int or String',
       );

  /// Key used by every source (remote console, overrides, defaults).
  final String key;

  final T defaultValue;

  /// Shown in the developer inspector so a flag is never a mystery.
  final String description;

  @override
  List<Object?> get props => [key];

  @override
  String toString() => 'FeatureFlag<$T>($key)';
}
