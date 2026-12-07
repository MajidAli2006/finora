import 'package:finora_security/src/secure_store/secure_store.dart';

/// Non-persistent [SecureStore] for tests and for demo mode, where no real
/// credential exists and nothing should survive a restart.
final class InMemorySecureStore implements SecureStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<void> deleteAll() async => _values.clear();
}
