import 'dart:async';

import 'package:finora_feature_flags/src/feature_flag.dart';
import 'package:finora_feature_flags/src/feature_flag_source.dart';
import 'package:finora_storage/finora_storage.dart';

/// Developer/QA overrides persisted on the device. Sits above every other
/// layer so a tester can force a flag without touching a remote console.
final class OverrideFeatureFlagSource implements FeatureFlagSource {
  OverrideFeatureFlagSource(this._store);

  final KeyValueStore _store;
  final Map<String, Object> _cache = {};
  final _changes = StreamController<void>.broadcast();

  @override
  Future<void> load() async {
    _cache.clear();
    for (final key in await _store.keys()) {
      final value = await _store.read(key);
      if (value is bool || value is int || value is String) {
        _cache[key] = value!;
      }
    }
  }

  @override
  T? valueOf<T extends Object>(FeatureFlag<T> flag) {
    final value = _cache[flag.key];
    return value is T ? value : null;
  }

  bool hasOverride(FeatureFlag<Object> flag) => _cache.containsKey(flag.key);

  Future<void> setOverride<T extends Object>(
    FeatureFlag<T> flag,
    T value,
  ) async {
    await _store.write(flag.key, value);
    _cache[flag.key] = value;
    _changes.add(null);
  }

  Future<void> clearOverride(FeatureFlag<Object> flag) async {
    await _store.delete(flag.key);
    _cache.remove(flag.key);
    _changes.add(null);
  }

  Future<void> clearAll() async {
    await _store.clear();
    _cache.clear();
    _changes.add(null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  Future<void> dispose() => _changes.close();
}
