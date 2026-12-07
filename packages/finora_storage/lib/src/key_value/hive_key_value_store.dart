import 'package:finora_storage/src/key_value/key_value_store.dart';
import 'package:hive_ce/hive.dart';

/// Converts Hive's failure signal into the package's [StorageException].
/// Hive reports corrupt boxes and I/O problems as `HiveError`, which is an
/// `Error` subtype; it is still a recoverable storage fault from the app's
/// point of view, so it is the one `Error` deliberately caught here.
Future<T> guardHive<T>(Future<T> Function() action, String operation) async {
  try {
    return await action();
    // ignore: avoid_catching_errors, see the doc comment above.
  } on HiveError catch (error) {
    throw StorageException('Failed to $operation', error);
  }
}

/// [KeyValueStore] over a Hive CE box. Hive persists `Map`/`List`/primitives
/// natively, so values are stored as the JSON-shaped objects they already are;
/// no generated type adapters.
final class HiveKeyValueStore implements KeyValueStore {
  HiveKeyValueStore(this._box);

  final Box<dynamic> _box;

  @override
  Future<Object?> read(String key) =>
      guardHive(() async => _normalise(_box.get(key)), 'read "$key"');

  @override
  Future<void> write(String key, Object? value) =>
      guardHive(() => _box.put(key, value), 'write "$key"');

  @override
  Future<void> delete(String key) =>
      guardHive(() => _box.delete(key), 'delete "$key"');

  @override
  Future<bool> containsKey(String key) async => _box.containsKey(key);

  @override
  Future<Iterable<String>> keys() async =>
      _box.keys.map((key) => key.toString()).toList(growable: false);

  @override
  Future<void> clear() => guardHive(_box.clear, 'clear box');

  /// Hive returns `Map<dynamic, dynamic>` for stored maps; callers expect
  /// `Map<String, Object?>` so JSON decoders can consume them directly.
  static Object? _normalise(Object? value) {
    if (value is Map) {
      return <String, Object?>{
        for (final entry in value.entries)
          entry.key.toString(): _normalise(entry.value),
      };
    }
    if (value is List) return value.map(_normalise).toList(growable: false);
    return value;
  }
}
