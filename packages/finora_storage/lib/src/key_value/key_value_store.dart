/// Thrown when the underlying storage engine fails; mapped to a
/// `CacheFailure` by repositories.
final class StorageException implements Exception {
  const StorageException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'StorageException: $message';
}

/// Unencrypted key-value persistence for JSON-safe values (`Map`, `List`,
/// `String`, `num`, `bool`, `null`). Anything secret belongs in the security
/// package's `SecureStore`, never here.
abstract interface class KeyValueStore {
  Future<Object?> read(String key);

  Future<void> write(String key, Object? value);

  Future<void> delete(String key);

  Future<bool> containsKey(String key);

  Future<Iterable<String>> keys();

  Future<void> clear();
}
