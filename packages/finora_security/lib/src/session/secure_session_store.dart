import 'dart:convert';

import 'package:finora_security/src/secure_store/secure_store.dart';
import 'package:finora_security/src/session/session.dart';
import 'package:finora_security/src/session/session_store.dart';

/// Stores the session as one JSON document in the [SecureStore]. A corrupt
/// document is treated as "no session" and removed; forcing a fresh login is
/// safer than guessing.
final class SecureSessionStore implements SessionStore {
  const SecureSessionStore(this._secureStore, {this.key = 'finora.session'});

  final SecureStore _secureStore;
  final String key;

  @override
  Future<Session?> read() async {
    final raw = await _secureStore.read(key);
    if (raw == null) return null;
    try {
      return Session.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      await _secureStore.delete(key);
      return null;
    }
  }

  @override
  Future<void> write(Session session) =>
      _secureStore.write(key, jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _secureStore.delete(key);
}
