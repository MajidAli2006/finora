import 'package:finora_storage/src/key_value/key_value_store.dart';

/// Namespaces keys inside a shared store, e.g. per signed-in user, so that
/// `clear()` on logout removes exactly that user's data and nothing else.
final class PrefixedKeyValueStore implements KeyValueStore {
  PrefixedKeyValueStore({
    required this._delegate,
    required String prefix,
  }) : _prefix = '$prefix::';

  final KeyValueStore _delegate;
  final String _prefix;

  String _qualify(String key) => '$_prefix$key';

  @override
  Future<Object?> read(String key) => _delegate.read(_qualify(key));

  @override
  Future<void> write(String key, Object? value) =>
      _delegate.write(_qualify(key), value);

  @override
  Future<void> delete(String key) => _delegate.delete(_qualify(key));

  @override
  Future<bool> containsKey(String key) => _delegate.containsKey(_qualify(key));

  @override
  Future<Iterable<String>> keys() async {
    final all = await _delegate.keys();
    return all
        .where((key) => key.startsWith(_prefix))
        .map((key) => key.substring(_prefix.length))
        .toList(growable: false);
  }

  @override
  Future<void> clear() async {
    final all = await _delegate.keys();
    for (final key in all.where((key) => key.startsWith(_prefix))) {
      await _delegate.delete(key);
    }
  }
}
