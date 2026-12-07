import 'package:finora_storage/src/key_value/key_value_store.dart';

/// Map-backed store for tests, widget previews and the "reset demo data"
/// action. Values are stored as given; callers must not mutate them after
/// writing, matching the semantics of a serialising store.
final class InMemoryKeyValueStore implements KeyValueStore {
  InMemoryKeyValueStore([Map<String, Object?>? initial])
    : _values = {...?initial};

  final Map<String, Object?> _values;

  @override
  Future<Object?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, Object? value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<bool> containsKey(String key) async => _values.containsKey(key);

  @override
  Future<Iterable<String>> keys() async => _values.keys.toList(growable: false);

  @override
  Future<void> clear() async => _values.clear();
}
