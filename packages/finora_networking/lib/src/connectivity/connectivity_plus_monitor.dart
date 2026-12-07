import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:finora_networking/src/connectivity/connectivity_monitor.dart';

/// [ConnectivityMonitor] over `connectivity_plus`. Collapses the plugin's
/// list of interfaces into a single boolean and de-duplicates consecutive
/// identical states.
final class ConnectivityPlusMonitor implements ConnectivityMonitor {
  ConnectivityPlusMonitor(this._connectivity);

  final Connectivity _connectivity;

  @override
  Future<bool> get isOnline async =>
      _hasPath(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get onStatusChanged =>
      _connectivity.onConnectivityChanged.map(_hasPath).distinct();

  static bool _hasPath(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
