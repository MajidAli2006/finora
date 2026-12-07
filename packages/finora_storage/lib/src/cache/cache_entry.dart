import 'package:equatable/equatable.dart';

/// A cached value and when it was stored, so callers can show "last updated"
/// and policies can decide freshness.
final class CacheEntry<T> extends Equatable {
  const CacheEntry({required this.value, required this.storedAt});

  final T value;
  final DateTime storedAt;

  Duration age(DateTime now) => now.difference(storedAt);

  @override
  List<Object?> get props => [value, storedAt];
}
