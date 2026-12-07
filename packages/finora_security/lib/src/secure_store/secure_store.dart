/// Thrown when the platform keystore refuses an operation.
final class SecureStorageException implements Exception {
  const SecureStorageException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'SecureStorageException: $message';
}

/// Encrypted-at-rest string storage backed by the platform keystore
/// (Keychain on iOS, EncryptedSharedPreferences/Keystore on Android).
///
/// On the web there is no hardware-backed store; values are encrypted with
/// WebCrypto and kept in local storage, which only protects against casual
/// inspection, not against scripts running on the same origin. Session
/// tokens are therefore kept short-lived on web (see `SessionPolicy`).
abstract interface class SecureStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);

  Future<void> deleteAll();
}
