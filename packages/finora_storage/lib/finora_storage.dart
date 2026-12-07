/// Local persistence contracts and implementations.
///
/// Features depend on `KeyValueStore` and `CacheStore`; only the composition
/// root knows that Hive CE sits behind them.
library;

export 'src/cache/cache_entry.dart';
export 'src/cache/cache_policy.dart';
export 'src/cache/cache_store.dart';
export 'src/cache/json_converter.dart';
export 'src/fixtures/fixture_reader.dart';
export 'src/key_value/hive_key_value_store.dart';
export 'src/key_value/hive_storage.dart';
export 'src/key_value/in_memory_key_value_store.dart';
export 'src/key_value/key_value_store.dart';
export 'src/key_value/prefixed_key_value_store.dart';
export 'src/session/session_scoped_store.dart';
