/// Reports whether the device currently has a network path. Repositories use
/// it to choose between refreshing and serving the cache.
abstract interface class ConnectivityMonitor {
  Future<bool> get isOnline;

  /// Emits whenever the online state changes (not on every platform event).
  Stream<bool> get onStatusChanged;
}

/// Always reports online; used for demo mode on web and in tests.
final class AlwaysOnlineConnectivityMonitor implements ConnectivityMonitor {
  const AlwaysOnlineConnectivityMonitor();

  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream.empty();
}
