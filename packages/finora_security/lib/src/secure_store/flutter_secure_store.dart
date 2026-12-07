import 'package:finora_security/src/secure_store/secure_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// [SecureStore] over `flutter_secure_storage`.
///
/// `first_unlock_this_device` keeps Keychain items off iCloud backups and
/// unavailable before the first unlock. The Android default already uses a
/// Keystore-wrapped AES key, so it needs no extra options.
final class FlutterSecureStore implements SecureStore {
  FlutterSecureStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) =>
      _guard(() => _storage.read(key: key), 'read "$key"');

  @override
  Future<void> write(String key, String value) =>
      _guard(() => _storage.write(key: key, value: value), 'write "$key"');

  @override
  Future<void> delete(String key) =>
      _guard(() => _storage.delete(key: key), 'delete "$key"');

  @override
  Future<void> deleteAll() => _guard(_storage.deleteAll, 'delete all');

  Future<T> _guard<T>(Future<T> Function() action, String operation) async {
    try {
      return await action();
    } on PlatformException catch (error) {
      throw SecureStorageException('Failed to $operation', error);
    }
  }
}
