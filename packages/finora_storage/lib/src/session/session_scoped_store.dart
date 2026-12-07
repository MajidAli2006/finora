/// A store holding data that belongs to the signed-in person.
///
/// Every such store is cleared together when the session ends, so cached
/// accounts, transactions or anything else keyed only by name can never be
/// served to the next person who signs in on the same device.
abstract interface class SessionScopedStore {
  Future<void> clearSessionData();
}

/// The set of [SessionScopedStore]s the app has created, in one place so the
/// composition root can clear them without knowing what each feature caches.
final class SessionScopedStores {
  final List<SessionScopedStore> _stores = [];

  /// Adds [store] and returns it, so a store can be registered where it is
  /// constructed.
  T register<T extends SessionScopedStore>(T store) {
    _stores.add(store);
    return store;
  }

  int get length => _stores.length;

  Future<void> clearAll() async {
    for (final store in _stores) {
      await store.clearSessionData();
    }
  }
}
