import 'package:finora_core/finora_core.dart';
import 'package:finora_storage/src/cache/cache_entry.dart';
import 'package:finora_storage/src/cache/cache_policy.dart';
import 'package:finora_storage/src/cache/json_converter.dart';
import 'package:finora_storage/src/key_value/key_value_store.dart';
import 'package:finora_storage/src/session/session_scoped_store.dart';

/// Typed cache for one kind of value, persisted through a [KeyValueStore]
/// together with the time it was stored.
///
/// Repositories use it for cache-aside reads: serve a fresh entry, otherwise
/// fetch, write and return; when offline, serve whatever is cached regardless
/// of age and let the UI show how old it is.
///
/// A cache holds one person's data, so it is a [SessionScopedStore] and is
/// emptied when the session ends.
final class CacheStore<T> implements SessionScopedStore {
  CacheStore({
    required this._store,
    required this._converter,
    required this._clock,
    this.policy = const CachePolicy.alwaysRevalidate(),
  });

  static const _valueField = 'value';
  static const _storedAtField = 'storedAt';

  final KeyValueStore _store;
  final JsonConverter<T> _converter;
  final Clock _clock;
  final CachePolicy policy;

  /// Reads the entry stored under [key]; `null` when absent or unreadable.
  /// A corrupt entry is removed rather than surfaced, since the only sane
  /// recovery is to refetch.
  Future<CacheEntry<T>?> read(String key) async {
    final raw = await _store.read(key);
    if (raw is! Map<String, Object?>) return null;
    try {
      final storedAt = DateTime.parse(raw[_storedAtField]! as String);
      final value = _converter.fromJson(raw[_valueField]);
      return CacheEntry(value: value, storedAt: storedAt);
    } on Object {
      await _store.delete(key);
      return null;
    }
  }

  /// Reads the entry only if [policy] still considers it fresh.
  Future<CacheEntry<T>?> readFresh(String key) async {
    final entry = await read(key);
    if (entry == null) return null;
    return policy.isFresh(entry, now: _clock.now()) ? entry : null;
  }

  Future<CacheEntry<T>> write(String key, T value) async {
    final entry = CacheEntry(value: value, storedAt: _clock.now());
    await _store.write(key, <String, Object?>{
      _storedAtField: entry.storedAt.toIso8601String(),
      _valueField: _converter.toJson(value),
    });
    return entry;
  }

  Future<void> invalidate(String key) => _store.delete(key);

  Future<void> invalidateAll() => _store.clear();

  @override
  Future<void> clearSessionData() => invalidateAll();
}
