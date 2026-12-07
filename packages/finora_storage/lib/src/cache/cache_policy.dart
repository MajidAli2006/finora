import 'package:finora_storage/src/cache/cache_entry.dart';

/// Decides whether a [CacheEntry] may still be served without revalidation.
final class CachePolicy {
  const CachePolicy({required this.timeToLive});

  /// Entries are never considered fresh; always revalidate when online.
  const CachePolicy.alwaysRevalidate() : timeToLive = Duration.zero;

  /// Entries never expire; use for reference data such as categories.
  const CachePolicy.indefinite() : timeToLive = null;

  /// `null` means no expiry.
  final Duration? timeToLive;

  bool isFresh(CacheEntry<Object?> entry, {required DateTime now}) {
    final ttl = timeToLive;
    if (ttl == null) return true;
    if (ttl == Duration.zero) return false;
    return entry.age(now) < ttl;
  }
}
